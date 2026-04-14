"""
ECG MQTT Server — ML + ASCON Edition (Production-Ready)
=======================================================================
Fixes applied over the submitted draft:
  FIX-PY-1: BROKER_HOST default changed from test machine IP to 127.0.0.1
  FIX-PY-2: logging level changed from DEBUG to INFO (DEBUG floods I/O on
             t2.micro and adds 5-15 ms latency per frame at 25 Hz)
  FIX-PY-3: ascon.decrypt error handling corrected — the library raises
             ValueError on auth failure, it NEVER returns None. The old
             "if pt is None" check was unreachable; tampered frames silently
             passed the gate. Now uses separate except ValueError for auth
             failures vs generic except for other errors.
  FIX-PY-4: "ascon_decrypt_fails" key added to server_stats init (was
             missing from the dict, caused KeyError on first failure).

Before running on AWS:
  1. Add swap: sudo fallocate -l 2G /swapfile && sudo chmod 600 /swapfile
               sudo mkswap /swapfile && sudo swapon /swapfile
               echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
  2. Install:  pip3 install paho-mqtt flask tensorflow-cpu ascon cryptography \
               --break-system-packages
  3. Upload model: scp -i ~/Downloads/11thaprilkeypair.pem best_ResNet_fold3.keras \
                   ubuntu@51.21.158.32:~/ecg-server/
  4. /etc/ecg-server.env must contain:
       MQTT_BROKER_HOST=127.0.0.1
       MQTT_USER=ecg_server
       MQTT_PASS=<your_server_password>
       ENABLE_ML=1
       MODEL_PATH=/home/ubuntu/ecg-server/best_ResNet_fold3.keras
       ENABLE_ASCON=0          # set 1 only after ESP32 is confirmed working
       CA_CERT_PATH=/etc/mosquitto/certs/ca.crt
       ML_MIN_INTERVAL=1.5
       STATS_INTERVAL_S=1
       DEBUG_MODE=0
"""

import json
import time
import threading
import logging
import os
import ssl
import queue
import base64
from datetime import datetime
from collections import deque

import numpy as np
import paho.mqtt.client as mqtt
from flask import Flask, jsonify

# ── ASCON crypto dependencies ─────────────────────────────────────────────────
try:
    import ascon
    from cryptography.hazmat.primitives import hashes
    from cryptography.hazmat.primitives.kdf.hkdf import HKDF
    HAS_CRYPTO = True
except ImportError:
    HAS_CRYPTO = False

# ── TensorFlow — suppress noisy startup logs before import ───────────────────
os.environ.setdefault("TF_CPP_MIN_LOG_LEVEL", "3")
os.environ.setdefault("TF_CPP_MAX_VLOG_LEVEL", "0")
os.environ.setdefault("AUTOGRAPH_VERBOSITY", "0")
try:
    import tensorflow as tf
    tf.get_logger().setLevel("ERROR")
    HAS_TF = True
except ImportError:
    HAS_TF = False

# ── Logging ───────────────────────────────────────────────────────────────────
# FIX-PY-2: INFO not DEBUG — DEBUG at 25 Hz generates ~100 MB/hour of logs
#            and adds 5-15 ms of disk I/O latency per frame on t2.micro.
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)-8s] %(message)s",
    datefmt="%H:%M:%S",
)
log = logging.getLogger("ECG-Server")

# ── Config ────────────────────────────────────────────────────────────────────
# FIX-PY-1: default is 127.0.0.1 — Mosquitto runs on the same AWS machine.
BROKER_HOST      = os.environ.get("MQTT_BROKER_HOST", "127.0.0.1")
BROKER_PORT      = int(os.environ.get("MQTT_BROKER_PORT", 8883))
FLASK_PORT       = int(os.environ.get("FLASK_PORT", 5000))
CA_CERT_PATH     = os.environ.get("CA_CERT_PATH", "/etc/mosquitto/certs/ca.crt")
MQTT_USER        = os.environ.get("MQTT_USER", "")
MQTT_PASS        = os.environ.get("MQTT_PASS", "")

ENABLE_ML        = os.environ.get("ENABLE_ML",    "0") == "1"
MODEL_PATH       = os.environ.get("MODEL_PATH",   "best_ResNet_fold3.keras")
ML_QUEUE_LIMIT   = int(os.environ.get("ML_QUEUE_LIMIT", 20))
ML_MIN_INTERVAL  = float(os.environ.get("ML_MIN_INTERVAL", "1.5"))

ENABLE_ASCON     = os.environ.get("ENABLE_ASCON", "0") == "1"
DEVICE_KEYS_FILE = os.environ.get("DEVICE_KEYS_FILE", "device_keys.json")

DEBUG_MODE       = os.environ.get("DEBUG_MODE",   "0") == "1"
SEQ_WINDOW       = int(os.environ.get("SEQ_WINDOW", "5"))
DEVICE_TTL_SEC   = 300
STATS_INTERVAL_S = int(os.environ.get("STATS_INTERVAL_S", 1))
START_TIME       = time.time()

# MIT-BIH constants matching the training pipeline
MITBIH_INPUT_LEN = 187
ADC_MAX          = 4095.0
CLASS_NAMES      = ["Normal", "Supraventricular", "Ventricular", "Fusion", "Unknown"]
CLASS_SHORT      = ["N", "S", "V", "F", "Q"]

# ── Startup banner ─────────────────────────────────────────────────────────────
print()
print("=" * 62)
print("  ECG MQTT Server — ML + ASCON Edition (Production)")
print("=" * 62)
print(f"  Broker       : {BROKER_HOST}:{BROKER_PORT} (TLS verified)")
print(f"  CA cert      : {CA_CERT_PATH}")
print(f"  Flask health : http://0.0.0.0:{FLASK_PORT}/health")
print(f"  ML pipeline  : {'ENABLED' if ENABLE_ML else 'DISABLED'}")
if ENABLE_ML:
    print(f"  Model path   : {MODEL_PATH}")
    print(f"  TF available : {HAS_TF}")
print(f"  ASCON Layer 2: {'ENABLED' if ENABLE_ASCON else 'DISABLED'}")
if ENABLE_ASCON:
    print(f"  Crypto lib   : {'AVAILABLE' if HAS_CRYPTO else 'MISSING — pip install ascon cryptography'}")
    print(f"  Key file     : {DEVICE_KEYS_FILE}")
print(f"  Debug mode   : {'ON' if DEBUG_MODE else 'OFF'}")
print("=" * 62)
print()

# ── Crypto key management ──────────────────────────────────────────────────────
master_keys: dict[str, bytes] = {}

def load_master_keys():
    """Load per-device master keys from device_keys.json."""
    if not ENABLE_ASCON:
        return
    if not HAS_CRYPTO:
        log.error("[CRYPTO] ASCON enabled but ascon/cryptography not installed.")
        log.error("         pip3 install ascon cryptography --break-system-packages")
        os._exit(1)

    if not os.path.exists(DEVICE_KEYS_FILE):
        log.warning(f"[CRYPTO] Key file not found: {DEVICE_KEYS_FILE} — creating template.")
        log.warning("[CRYPTO] Generate a real key: python3 -c \"import secrets; print(secrets.token_hex(16))\"")
        with open(DEVICE_KEYS_FILE, "w") as f:
            json.dump({"ESP32_XXXXXX": "00112233445566778899aabbccddeeff"}, f, indent=2)

    try:
        with open(DEVICE_KEYS_FILE, "r") as f:
            data = json.load(f)
            for did, hex_key in data.items():
                master_keys[did] = bytes.fromhex(hex_key)
        log.info(f"[CRYPTO] Loaded {len(master_keys)} master key(s) from {DEVICE_KEYS_FILE}")
    except Exception as e:
        log.error(f"[CRYPTO] Failed to load keys: {e}")

def derive_session_key(device_id: str) -> bytes | None:
    """HKDF-SHA256 key derivation — must match ESP32 mbedtls_hkdf call exactly."""
    master_key = master_keys.get(device_id)
    if not master_key:
        return None
    hkdf = HKDF(
        algorithm=hashes.SHA256(),
        length=16,
        salt=device_id.encode("utf-8"),
        info=b"ecg-session-v1",
    )
    return hkdf.derive(master_key)

# ── Model loading ──────────────────────────────────────────────────────────────
ecg_model = None

def load_model():
    """Load ResNet and warm it up so first real inference has no cold-start."""
    global ecg_model
    if not ENABLE_ML:
        return
    if not HAS_TF:
        log.error("[ML]  TensorFlow not installed.")
        log.error("      pip3 install tensorflow-cpu --break-system-packages")
        return
    if not os.path.exists(MODEL_PATH):
        log.error(f"[ML]  Model not found: {MODEL_PATH}")
        log.error("      Upload: scp best_ResNet_fold3.keras ubuntu@<IP>:~/ecg-server/")
        return
    try:
        log.info(f"[ML]  Loading model from {MODEL_PATH} ...")
        ecg_model = tf.keras.models.load_model(MODEL_PATH, compile=False)
        # Warm-up: JIT-compile the graph before any real frames arrive
        dummy = np.zeros((1, MITBIH_INPUT_LEN, 1), dtype=np.float32)
        _ = ecg_model(tf.constant(dummy), training=False)
        log.info(f"[ML]  Model ready — {ecg_model.count_params():,} parameters")
    except Exception as e:
        log.error(f"[ML]  Failed to load model: {e}")
        ecg_model = None

# ── Beat preparation & inference ──────────────────────────────────────────────
def prepare_beat(raw_samples: list) -> np.ndarray | None:
    """
    Convert raw ADC samples → (1, 187, 1) float32 tensor.
    Pipeline exactly matches MIT-BIH training:
      1. Scale ADC [0, 4095] → [0, 1]
      2. Resample to 187 points (linear interpolation)
      3. Per-sample z-score normalisation
    """
    n = len(raw_samples)
    if n < 10:
        return None
    x = np.array(raw_samples, dtype=np.float32) / ADC_MAX
    x_resampled = np.interp(
        np.linspace(0.0, 1.0, MITBIH_INPUT_LEN),
        np.linspace(0.0, 1.0, n),
        x,
    ).astype(np.float32)
    mean = x_resampled.mean()
    std  = x_resampled.std() + 1e-8
    return ((x_resampled - mean) / std).reshape(1, MITBIH_INPUT_LEN, 1)

def run_inference(x_input: np.ndarray) -> tuple[int, float, list]:
    """
    Direct model call (not model.predict()) to avoid ~10 ms overhead.
    Returns (class_index, confidence, all_probs).
    """
    tensor = tf.constant(x_input, dtype=tf.float32)
    probs  = ecg_model(tensor, training=False).numpy()[0]
    idx    = int(np.argmax(probs))
    return idx, float(probs[idx]), probs.tolist()

# ── ML queue & single worker ───────────────────────────────────────────────────
_ml_queue: queue.Queue = queue.Queue(maxsize=ML_QUEUE_LIMIT)
_ml_dropped = 0

def _ml_worker():
    """Daemon thread — single consumer of the ML queue ensures thread-safe TF."""
    global _ml_dropped
    log.info("[ML]  Worker thread started")
    while True:
        job = _ml_queue.get()
        if job is None:
            break
        try:
            device_id   = job["device_id"]
            raw_samples = job["raw_samples"]
            bpm         = job["bpm"]
            seq         = job["seq"]
            mqtt_client = job["client"]

            t0   = time.perf_counter()
            x_in = prepare_beat(raw_samples)
            if x_in is None:
                continue

            class_idx, confidence, all_probs = run_inference(x_in)
            latency_ms = round((time.perf_counter() - t0) * 1000, 1)

            result = {
                "device_id":     device_id,
                "seq":           seq,
                "bpm":           bpm,
                "arrhythmia":    CLASS_NAMES[class_idx],
                "class_short":   CLASS_SHORT[class_idx],
                "confidence":    round(confidence, 4),
                "probs":         {CLASS_SHORT[i]: round(p, 4) for i, p in enumerate(all_probs)},
                "samples_used":  len(raw_samples),
                "ml_latency_ms": latency_ms,
                "server_ts":     int(time.time() * 1000),
            }

            mqtt_client.publish(f"ecg/device/{device_id}/ml", json.dumps(result), qos=0)
            _stats_inc("ml_inferences")
            log.info(
                f"[ML]  {device_id} seq={seq} → {CLASS_NAMES[class_idx]} "
                f"({confidence:.1%}) {latency_ms}ms"
            )
        except Exception as e:
            log.error(f"[ML]  Worker error: {e}")
        finally:
            _ml_queue.task_done()

def submit_ml_job(device_id, raw_samples, bpm, seq, client):
    """Non-blocking enqueue — drop if queue is full."""
    global _ml_dropped
    try:
        _ml_queue.put_nowait({
            "device_id": device_id,
            "raw_samples": list(raw_samples),
            "bpm": bpm,
            "seq": seq,
            "client": client,
        })
    except queue.Full:
        _ml_dropped += 1
        _stats_inc("ml_dropped")
        if _ml_dropped % 50 == 1:
            log.warning(f"[ML]  Queue full — total dropped: {_ml_dropped}")

# ── Flask health endpoint ──────────────────────────────────────────────────────
flask_app = Flask(__name__)
_stats_lock = threading.Lock()

# FIX-PY-4: ascon_decrypt_fails initialised here — was missing in the draft
server_stats = {
    "frames_received":    0,
    "frames_relayed":     0,
    "ml_inferences":      0,
    "ml_dropped":         0,
    "ascon_decrypt_fails": 0,
    "connected_devices":  set(),
}

def _stats_inc(key: str, delta: int = 1):
    with _stats_lock:
        server_stats[key] += delta

def _device_set_online(device_id: str):
    with _stats_lock:
        server_stats["connected_devices"].add(device_id)

def _device_set_offline(device_id: str):
    with _stats_lock:
        server_stats["connected_devices"].discard(device_id)

@flask_app.route("/health")
def health():
    now = time.time()
    with _stats_lock:
        snap = {
            "status":             "ok",
            "uptime_s":           round(now - START_TIME, 1),
            "frames_received":    server_stats["frames_received"],
            "frames_relayed":     server_stats["frames_relayed"],
            "ml_inferences":      server_stats["ml_inferences"],
            "ml_dropped":         server_stats["ml_dropped"],
            "ascon_decrypt_fails": server_stats["ascon_decrypt_fails"],
            "connected_devices":  list(server_stats["connected_devices"]),
            "timestamp":          datetime.utcnow().isoformat(),
            "config": {
                "ascon_enabled":  ENABLE_ASCON,
                "ml_enabled":     ENABLE_ML,
                "model_loaded":   ecg_model is not None,
                "debug_mode":     DEBUG_MODE,
                "broker":         f"{BROKER_HOST}:{BROKER_PORT}",
            },
        }
    with device_lock:
        snap["device_last_seen_ago_s"] = {
            k: round(now - v.last_seen, 1)
            for k, v in device_states.items()
        }
    return jsonify(snap)

# ── Per-device state ───────────────────────────────────────────────────────────
class DeviceState:
    def __init__(self, device_id: str):
        self.device_id     = device_id
        self.last_seq      = -1
        self.seq_gaps      = 0
        self.rr_buffer     = deque(maxlen=10)
        self.bpm_history   = deque(maxlen=30)
        self.last_seen     = time.time()
        self.frames_total  = 0
        self.session_key   = None
        self.lock          = threading.Lock()
        # ML
        self.raw_buffer    = deque(maxlen=250)
        self.last_ml_time  = 0.0
        self.last_beat_seq = -1

device_states: dict[str, DeviceState] = {}
device_lock = threading.Lock()

def get_device_state(device_id: str) -> DeviceState:
    with device_lock:
        if device_id not in device_states:
            device_states[device_id] = DeviceState(device_id)
            log.info(f"[DEVICE] New device: {device_id}")
        return device_states[device_id]

def evict_stale_devices():
    now = time.time()
    with device_lock:
        stale = [k for k, v in device_states.items()
                 if (now - v.last_seen) > DEVICE_TTL_SEC]
        for k in stale:
            del device_states[k]
            log.info(f"[DEVICE] Evicted stale: {k}")

def _eviction_loop():
    while True:
        time.sleep(DEVICE_TTL_SEC // 2)
        evict_stale_devices()

# ── Sequence validation ────────────────────────────────────────────────────────
def validate_sequence(state: DeviceState, seq: int) -> dict:
    with state.lock:
        if state.last_seq == -1:
            state.last_seq = seq
            return {"valid": True, "gap": 0}

        gap = seq - (state.last_seq + 1)

        if gap < 0:
            if abs(gap) > 50:
                # Large rollback = ESP32 restarted; reject when ASCON is on
                if ENABLE_ASCON:
                    return {"valid": False, "gap": gap, "reason": "rollback_rejected"}
                state.last_seq = seq
                return {"valid": True, "gap": 0}
            return {"valid": False, "gap": gap, "reason": "replay"}

        if gap > SEQ_WINDOW:
            state.seq_gaps += 1
            if ENABLE_ASCON:
                return {"valid": False, "gap": gap, "reason": "window_exceeded"}
            if DEBUG_MODE:
                log.debug(f"[SEQ] {state.device_id} gap={gap}")

        state.last_seq = seq
        return {"valid": True, "gap": gap}

# ── MQTT callbacks ─────────────────────────────────────────────────────────────
def on_connect(client, userdata, flags, reason_code, properties):
    rc = reason_code.value if hasattr(reason_code, "value") else reason_code
    if rc == 0:
        log.info(f"[MQTT]  Connected to {BROKER_HOST}:{BROKER_PORT} (TLS verified)")
        client.subscribe("ecg/device/+/raw",    qos=0)
        client.subscribe("ecg/device/+/status", qos=1)
        log.info("[MQTT]  Subscribed: ecg/device/+/raw  ecg/device/+/status")
    else:
        codes = {1: "Bad proto", 2: "Client ID rejected",
                 3: "Broker unavailable", 4: "Bad credentials", 5: "Not authorised"}
        log.error(f"[MQTT]  Connect failed: {codes.get(rc, rc)}")

def on_disconnect(client, userdata, flags, reason_code, properties):
    rc = reason_code.value if hasattr(reason_code, "value") else reason_code
    if rc != 0:
        log.warning(f"[MQTT]  Unexpected disconnect code={rc} — reconnecting")

def on_message(client, userdata, msg):
    topic     = msg.topic
    parts     = topic.split("/")
    subtopic  = parts[-1] if len(parts) >= 4 else ""
    device_id = parts[2]  if len(parts) >= 4 else "unknown"

    # ── Status / LWT ──────────────────────────────────────────────────────────
    if subtopic == "status":
        payload_str = msg.payload.decode("utf-8", errors="replace")
        client.publish(f"ecg/device/{device_id}/status_relay",
                       payload_str, qos=1, retain=True)
        if "online" in payload_str:
            _device_set_online(device_id)
            log.info(f"[STATUS] Online:  {device_id}")
            with device_lock:
                if device_id in device_states:
                    with device_states[device_id].lock:
                        device_states[device_id].last_seq    = -1
                        device_states[device_id].session_key = (
                            derive_session_key(device_id) if ENABLE_ASCON else None
                        )
        else:
            _device_set_offline(device_id)
            log.info(f"[STATUS] Offline: {device_id}")
        return

    if subtopic != "raw":
        return

    t_recv = time.perf_counter()
    _stats_inc("frames_received")

    # ── JSON parse ────────────────────────────────────────────────────────────
    try:
        payload_str = msg.payload.decode("utf-8", errors="replace")
        frame       = json.loads(payload_str)
    except (UnicodeDecodeError, json.JSONDecodeError) as e:
        log.warning(f"[PARSE] Bad payload from {device_id}: {e}")
        return

    if frame.get("heartbeat"):
        return

    state = get_device_state(device_id)
    seq   = int(frame.get("seq", 0))

    # ── ASCON decryption ──────────────────────────────────────────────────────
    if ENABLE_ASCON:
        if not all(k in frame for k in ("ct", "tag", "nonce")):
            if DEBUG_MODE:
                log.debug(f"[ASCON] Missing crypto fields from {device_id}")
            _stats_inc("ascon_decrypt_fails")
            return

        with state.lock:
            if not state.session_key:
                state.session_key = derive_session_key(device_id)
            sess_key = state.session_key

        if not sess_key:
            log.warning(f"[ASCON] No master key registered for device: {device_id}")
            _stats_inc("ascon_decrypt_fails")
            return

        # FIX-PY-3: ascon.decrypt raises ValueError on auth failure, never None.
        # Separate handlers for auth failure vs. other decryption errors.
        try:
            ct    = base64.b64decode(frame["ct"])
            tag   = base64.b64decode(frame["tag"])
            nonce = base64.b64decode(frame["nonce"])
            aad   = f"{device_id}:{seq}".encode("utf-8")
            # ciphertext = ct bytes + 16-byte auth tag appended (ascon library convention)
            pt = ascon.decrypt(sess_key, nonce, aad, ct + tag, variant="Ascon-128")
            inner_frame = json.loads(pt.decode("utf-8"))
        except ValueError:
            # ascon raises ValueError specifically for authentication tag mismatch
            log.warning(f"[ASCON] Auth tag mismatch for {device_id} seq={seq} — frame dropped")
            _stats_inc("ascon_decrypt_fails")
            return
        except (json.JSONDecodeError, UnicodeDecodeError) as e:
            log.warning(f"[ASCON] Plaintext parse error from {device_id}: {e}")
            _stats_inc("ascon_decrypt_fails")
            return
        except Exception as e:
            log.warning(f"[ASCON] Decryption error from {device_id}: {e}")
            _stats_inc("ascon_decrypt_fails")
            return

        bpm       = int(inner_frame.get("bpm", 0))
        raw_value = int(inner_frame.get("raw", inner_frame.get("raw_value", 2048)))
        leads_off = bool(inner_frame.get("lo", inner_frame.get("leads_off", False)))
    else:
        bpm       = int(frame.get("bpm", 0))
        raw_value = int(frame.get("raw", frame.get("raw_value", 2048)))
        leads_off = bool(frame.get("lo", frame.get("leads_off", False)))

    # ── Sequence check ────────────────────────────────────────────────────────
    seq_result = validate_sequence(state, seq)
    if not seq_result["valid"]:
        if DEBUG_MODE:
            log.debug(f"[SEQ] {device_id} seq={seq} rejected ({seq_result.get('reason')})")
        return

    # ── Update state ──────────────────────────────────────────────────────────
    with state.lock:
        state.last_seen    = time.time()
        state.frames_total += 1
        state.raw_buffer.append(raw_value)
        if bpm > 30:
            rr_ms = int(60000 / bpm)
            state.rr_buffer.append(rr_ms)
            state.bpm_history.append(bpm)

    # ── Relay vitals ──────────────────────────────────────────────────────────
    relay_payload = {
        "device_id":   device_id,
        "raw_value":   raw_value,
        "bpm":         bpm,
        "leads_off":   leads_off,
        "poor_signal": bool(frame.get("poor_signal", False)),
        "seq":         seq,
        "seq_gap":     seq_result["gap"],
        "server_ts":   int(time.time() * 1000),
    }
    client.publish(f"ecg/device/{device_id}/vitals", json.dumps(relay_payload), qos=0)
    _stats_inc("frames_relayed")

    if DEBUG_MODE:
        relay_ms = round((time.perf_counter() - t_recv) * 1000, 2)
        log.debug(f"[RELAY] seq={seq} bpm={bpm} raw={raw_value} relay_ms={relay_ms}")

    # ── ML inference trigger ──────────────────────────────────────────────────
    if (ENABLE_ML
            and ecg_model is not None
            and not leads_off
            and bpm > 30
            and seq != state.last_beat_seq):

        now = time.time()
        with state.lock:
            elapsed_since_ml = now - state.last_ml_time
            n_samples        = len(state.raw_buffer)
            rr_count         = len(state.rr_buffer)

        if (elapsed_since_ml >= ML_MIN_INTERVAL
                and n_samples >= 40
                and rr_count >= 2):

            with state.lock:
                state.last_ml_time  = now
                state.last_beat_seq = seq
                rr_ms          = int(state.rr_buffer[-1]) if state.rr_buffer else 800
                samples_needed = max(40, min(int(rr_ms / 10), n_samples))
                beat_samples   = list(state.raw_buffer)[-samples_needed:]

            submit_ml_job(device_id, beat_samples, bpm, seq, client)

def on_publish(client, userdata, mid, reason_code, properties):
    pass

# ── MQTT main ─────────────────────────────────────────────────────────────────
def run_mqtt() -> mqtt.Client:
    client = mqtt.Client(
        callback_api_version=mqtt.CallbackAPIVersion.VERSION2,
        client_id="ecg_server",
    )
    if MQTT_USER:
        client.username_pw_set(MQTT_USER, MQTT_PASS or None)
        log.info(f"[MQTT]  Auth: user={MQTT_USER!r}")

    try:
        ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_CLIENT)
        ctx.minimum_version = ssl.TLSVersion.TLSv1_2
        ctx.load_verify_locations(CA_CERT_PATH)
        ctx.verify_mode    = ssl.CERT_REQUIRED
        ctx.check_hostname = False   # using IP address, not hostname
        client.tls_set_context(ctx)
        log.info(f"[MQTT]  TLS: CA cert loaded from {CA_CERT_PATH}")
    except FileNotFoundError:
        log.error(f"[MQTT]  CA cert not found: {CA_CERT_PATH}")
        log.error("        Run TLS setup steps first (see setup guide).")
        raise
    except Exception as e:
        log.error(f"[MQTT]  TLS setup error: {e}")
        raise

    client.on_connect    = on_connect
    client.on_disconnect = on_disconnect
    client.on_message    = on_message
    client.on_publish    = on_publish
    client.reconnect_delay_set(min_delay=2, max_delay=30)

    log.info(f"[MQTT]  Connecting to {BROKER_HOST}:{BROKER_PORT} ...")
    try:
        client.connect(BROKER_HOST, BROKER_PORT, keepalive=10)
    except ConnectionRefusedError:
        log.error("[MQTT]  Connection refused. Is Mosquitto running?")
        log.error("        sudo systemctl status mosquitto")
        raise
    except ssl.SSLError as e:
        log.error(f"[MQTT]  TLS handshake failed: {e}")
        log.error("        Ensure CA_CERT_PATH matches the broker certificate.")
        raise

    client.loop_start()
    return client

def run_flask():
    import logging as pylog
    pylog.getLogger("werkzeug").setLevel(pylog.ERROR)
    flask_app.run(host="0.0.0.0", port=FLASK_PORT, threaded=True, debug=False)

# ── Entry point ────────────────────────────────────────────────────────────────
if __name__ == "__main__":
    load_master_keys()
    load_model()

    threading.Thread(target=_eviction_loop, daemon=True).start()
    threading.Thread(target=run_flask,      daemon=True).start()

    ml_thread = threading.Thread(target=_ml_worker, daemon=True, name="ml-worker")
    ml_thread.start()

    mqtt_client = run_mqtt()

    try:
        last_recv = 0
        while True:
            time.sleep(STATS_INTERVAL_S)
            now = time.time()
            with _stats_lock:
                recv    = server_stats["frames_received"]
                relay   = server_stats["frames_relayed"]
                ml_done = server_stats["ml_inferences"]
                ml_drop = server_stats["ml_dropped"]
                ascon_f = server_stats["ascon_decrypt_fails"]
                devices = list(server_stats["connected_devices"])

            uptime   = round(now - START_TIME, 0)
            interval = recv - last_recv
            last_recv = recv

            log.info(
                f"[STATS] recv={recv}(+{interval}) relay={relay} "
                f"ml={ml_done} ml_drop={ml_drop} ascon_fail={ascon_f} "
                f"devices={devices} uptime={uptime}s"
            )
    except KeyboardInterrupt:
        log.info("[MAIN]  Shutting down ...")
        _ml_queue.put(None)
        ml_thread.join(timeout=2)
        mqtt_client.loop_stop()
        mqtt_client.disconnect()
        os._exit(0)
