"""
ECG MQTT Server — Debug Edition
=================================
Changes from prior version:
  [DEBUG] DEBUG_MODE env var — set to 1 for verbose per-frame logging
  [DEBUG] ENABLE_ML env var — set to 0 to fully skip ML pipeline (default: 0)
  [DEBUG] Startup banner prints all config so you can see what is loaded
  [DEBUG] on_connect prints exact reason code and broker address
  [DEBUG] on_disconnect prints reason string, not just code
  [DEBUG] on_message prints raw topic + payload on every frame in DEBUG_MODE
  [DEBUG] validate_sequence emits [SEQ] tag on every decision
  [DEBUG] ml_pipeline prints [ML] tag on entry, skip, and completion
  [DEBUG] relay_payload logs [RELAY] tag with latency
  [DEBUG] Flask /health extended with per-device last_seen ages
  [DEBUG] Periodic stats log includes drop count from BoundedExecutor
  [FIX]   ENABLE_ML=0 skips executor.submit entirely — no wasted threads

RUN (ML disabled, debug on):
  MQTT_USER=ecg_server MQTT_PASS=serverpass123 \
  MQTT_BROKER_HOST=127.0.0.1 \
  DEBUG_MODE=1 ENABLE_ML=0 \
  python3 server.py

RUN (ML enabled, quiet):
  MQTT_USER=ecg_server MQTT_PASS=serverpass123 \
  MQTT_BROKER_HOST=127.0.0.1 \
  DEBUG_MODE=0 ENABLE_ML=1 \
  python3 server.py
"""

import json
import time
import threading
import logging
import os
from datetime import datetime
from concurrent.futures import ThreadPoolExecutor
from collections import defaultdict, deque

import paho.mqtt.client as mqtt
from flask import Flask, jsonify

# ── Logging ───────────────────────────────────────────────────────────────────
logging.basicConfig(
    level=logging.DEBUG,
    format="%(asctime)s [%(levelname)-8s] %(message)s",
    datefmt="%H:%M:%S"
)
log = logging.getLogger("ECG-Server")

# ── Config ────────────────────────────────────────────────────────────────────
BROKER_HOST    = os.environ.get("MQTT_BROKER_HOST", "localhost")
BROKER_PORT    = int(os.environ.get("MQTT_BROKER_PORT", 1883))
FLASK_PORT     = int(os.environ.get("FLASK_PORT", 5000))
ML_WORKERS     = int(os.environ.get("ML_WORKERS", 2))
ML_QUEUE_LIMIT = int(os.environ.get("ML_QUEUE_LIMIT", 50))
SEQ_WINDOW     = 10
START_TIME     = time.time()
DEVICE_TTL_SEC = 300

MQTT_USER  = os.environ.get("MQTT_USER", "")
MQTT_PASS  = os.environ.get("MQTT_PASS", "")

# [DEBUG] Two new flags you can flip at runtime via env vars
DEBUG_MODE = os.environ.get("DEBUG_MODE", "1") == "1"   # verbose per-frame logs
ENABLE_ML  = os.environ.get("ENABLE_ML",  "0") == "1"   # skip ML entirely when 0

# ── Startup banner ─────────────────────────────────────────────────────────────
# [DEBUG] Print every config value so you can confirm what is loaded
print()
print("=" * 60)
print("  ECG MQTT Server — Debug Edition")
print("=" * 60)
print(f"  Broker        : {BROKER_HOST}:{BROKER_PORT}")
print(f"  Flask health  : http://0.0.0.0:{FLASK_PORT}/health")
print(f"  MQTT user     : {MQTT_USER if MQTT_USER else '(none — anonymous)'}")
print(f"  ML pipeline   : {'ENABLED' if ENABLE_ML else 'DISABLED (ENABLE_ML=0)'}")
print(f"  Debug mode    : {'ON' if DEBUG_MODE else 'OFF'}")
print(f"  ML workers    : {ML_WORKERS}  queue limit: {ML_QUEUE_LIMIT}")
print(f"  Device TTL    : {DEVICE_TTL_SEC}s")
print("=" * 60)
print()

# ── Flask health endpoint ──────────────────────────────────────────────────────
flask_app = Flask(__name__)

_stats_lock = threading.Lock()

server_stats = {
    "frames_received":   0,
    "frames_relayed":    0,
    "ml_inferences":     0,
    "ml_dropped":        0,       # [DEBUG] track how many ML tasks were dropped
    "connected_devices": set(),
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
            "status":            "ok",
            "uptime_s":          round(now - START_TIME, 1),
            "frames_received":   server_stats["frames_received"],
            "frames_relayed":    server_stats["frames_relayed"],
            "ml_inferences":     server_stats["ml_inferences"],
            "ml_dropped":        server_stats["ml_dropped"],
            "connected_devices": list(server_stats["connected_devices"]),
            "timestamp":         datetime.utcnow().isoformat(),
            "config": {
                "debug_mode": DEBUG_MODE,
                "ml_enabled": ENABLE_ML,
                "broker":     f"{BROKER_HOST}:{BROKER_PORT}",
            }
        }

    # [DEBUG] Append per-device last_seen age
    with device_lock:
        device_ages = {
            k: round(now - v.last_seen, 1)
            for k, v in device_states.items()
        }
    snap["device_last_seen_ago_s"] = device_ages

    return jsonify(snap)

# ── Per-device state ───────────────────────────────────────────────────────────
class DeviceState:
    def __init__(self, device_id: str):
        self.device_id    = device_id
        self.last_seq     = -1
        self.seq_gaps     = 0
        self.rr_buffer    = deque(maxlen=10)
        self.bpm_history  = deque(maxlen=30)
        self.last_seen    = time.time()
        self.frames_total = 0     # [DEBUG]
        self.lock         = threading.Lock()

device_states: dict = {}
device_lock = threading.Lock()

def get_device_state(device_id: str) -> DeviceState:
    with device_lock:
        if device_id not in device_states:
            device_states[device_id] = DeviceState(device_id)
            log.info(f"[DEVICE] 🆕  New device registered: {device_id}")
        return device_states[device_id]

def evict_stale_devices():
    now = time.time()
    with device_lock:
        stale = [k for k, v in device_states.items()
                 if (now - v.last_seen) > DEVICE_TTL_SEC]
        for k in stale:
            del device_states[k]
            log.info(f"[DEVICE] 🗑  Evicted stale device: {k}")

def _eviction_loop():
    while True:
        time.sleep(DEVICE_TTL_SEC)
        evict_stale_devices()

# ── Sequence validation ────────────────────────────────────────────────────────
def validate_sequence(state: DeviceState, seq: int) -> dict:
    with state.lock:
        if state.last_seq == -1:
            state.last_seq = seq
            if DEBUG_MODE:
                log.debug(f"[SEQ]  {state.device_id}: first frame seq={seq} — accepted")
            return {"valid": True, "gap": 0}

        expected = state.last_seq + 1
        gap = seq - expected

        if gap < 0:
            if abs(gap) > 50:
                log.info(f"[SEQ]  {state.device_id}: large rollback gap={gap} "
                         f"(expected {expected}, got {seq}) — assuming ESP32 restart, resetting")
                state.last_seq = seq
                return {"valid": True, "gap": 0}
            log.warning(f"[SEQ]  {state.device_id}: replay/reorder rejected "
                        f"seq={seq} expected={expected} gap={gap}")
            return {"valid": False, "gap": gap, "reason": "replay_or_reorder"}

        if gap > SEQ_WINDOW:
            state.seq_gaps += 1
            log.warning(f"[SEQ]  {state.device_id}: large gap={gap} "
                        f"(expected {expected}, got {seq}) cumulative_gaps={state.seq_gaps}")
        elif gap > 0 and DEBUG_MODE:
            log.debug(f"[SEQ]  {state.device_id}: minor gap={gap} seq={seq}")

        state.last_seq = seq
        return {"valid": True, "gap": gap}

# ── Bounded ThreadPoolExecutor ─────────────────────────────────────────────────
class BoundedExecutor:
    def __init__(self, max_workers: int, max_queue: int):
        self._executor  = ThreadPoolExecutor(
            max_workers=max_workers,
            thread_name_prefix="ml"
        )
        self._semaphore = threading.BoundedSemaphore(max_queue)
        self._dropped   = 0

    def submit(self, fn, *args, **kwargs):
        if not self._semaphore.acquire(blocking=False):
            self._dropped += 1
            _stats_inc("ml_dropped")
            if self._dropped % 100 == 1:
                log.warning(f"[ML]   Queue full — total dropped: {self._dropped}")
            return None

        def wrapper():
            try:
                fn(*args, **kwargs)
            finally:
                self._semaphore.release()

        return self._executor.submit(wrapper)

    def shutdown(self, wait=True):
        self._executor.shutdown(wait=wait)

# ── ML Pipeline stubs ──────────────────────────────────────────────────────────
# These are STUBS — replace with real models when ready.
# Set ENABLE_ML=0 to skip entirely (default).

def run_noise_gate(raw_value: int, rr_buffer: list) -> bool:
    if raw_value < 100 or raw_value > 3900:
        return False
    return True

def run_arrhythmia_classifier(rr_buffer: list, bpm: int) -> dict:
    if len(rr_buffer) < 3:
        return {"class": "Unknown", "confidence": 0.0}
    rr_mean = sum(rr_buffer) / len(rr_buffer)
    rr_std  = (sum((x - rr_mean)**2 for x in rr_buffer) / len(rr_buffer)) ** 0.5
    if bpm < 40 or bpm > 150:
        return {"class": "Other",  "confidence": 0.71}
    if rr_std > 200:
        return {"class": "AFib",   "confidence": 0.83}
    if bpm > 100:
        return {"class": "PVC",    "confidence": 0.68}
    return     {"class": "Normal", "confidence": 0.96}

def run_hrv_stress_classifier(rr_buffer: list) -> dict:
    if len(rr_buffer) < 4:
        return {"stress_index": 0.0, "sdnn": 0.0, "rmssd": 0.0}
    rr_mean = sum(rr_buffer) / len(rr_buffer)
    sdnn    = (sum((x - rr_mean)**2 for x in rr_buffer) / len(rr_buffer)) ** 0.5
    diffs   = [abs(rr_buffer[i] - rr_buffer[i-1]) for i in range(1, len(rr_buffer))]
    rmssd   = (sum(d**2 for d in diffs) / len(diffs)) ** 0.5 if diffs else 0
    stress  = max(0.0, min(1.0, 1.0 - (sdnn / 100.0)))
    return {
        "stress_index": round(stress, 3),
        "sdnn":         round(sdnn, 2),
        "rmssd":        round(rmssd, 2)
    }

def ml_pipeline(frame: dict, state: DeviceState, mqtt_client) -> None:
    # [DEBUG] ML is only called when ENABLE_ML=1
    if frame.get("leads_off", False):
        if DEBUG_MODE:
            log.debug("[ML]   Skipping — leads_off=True")
        return

    t0        = time.perf_counter()
    bpm       = frame.get("bpm", 0)
    raw_value = frame.get("raw_value", 2048)
    device_id = frame.get("device_id", "unknown")

    if bpm == 0:
        if DEBUG_MODE:
            log.debug("[ML]   Skipping — bpm=0")
        return

    log.debug(f"[ML]   Running on {device_id} seq={frame.get('seq')} bpm={bpm}")

    with state.lock:
        rr_snapshot = list(state.rr_buffer)

    is_clean   = run_noise_gate(raw_value, rr_snapshot)
    arrhythmia = run_arrhythmia_classifier(rr_snapshot, bpm) if is_clean else {"class": "Unknown", "confidence": 0.0}
    hrv        = run_hrv_stress_classifier(rr_snapshot) if is_clean else {"stress_index": 0.0, "sdnn": 0.0, "rmssd": 0.0}

    result = {
        "device_id":     device_id,
        "seq":           frame.get("seq", 0),
        "noise_flag":    not is_clean,
        "arrhythmia":    arrhythmia["class"],
        "confidence":    arrhythmia["confidence"],
        **hrv,
        "ml_latency_ms": round((time.perf_counter() - t0) * 1000, 2)
    }

    ml_topic = f"ecg/device/{device_id}/ml"
    mqtt_client.publish(ml_topic, json.dumps(result), qos=0)
    _stats_inc("ml_inferences")

    log.debug(f"[ML]   Done {result['ml_latency_ms']}ms | "
              f"{result['arrhythmia']} conf={result['confidence']} "
              f"stress={result.get('stress_index', 0)}")

# ── MQTT callbacks ─────────────────────────────────────────────────────────────

def on_connect(client, userdata, flags, reason_code, properties):
    # [DEBUG] Print exact reason code and what it means
    if reason_code == 0:
        log.info(f"[MQTT]  ✅ Connected to {BROKER_HOST}:{BROKER_PORT}")
        client.subscribe("ecg/device/+/raw",    qos=0)
        client.subscribe("ecg/device/+/status", qos=1)
        log.info("[MQTT]  📡 Subscribed to ecg/device/+/raw and ecg/device/+/status")
    else:
        reason_strings = {
            1: "Unacceptable protocol version",
            2: "Client ID rejected",
            3: "Server unavailable",
            4: "Bad credentials",   # ← most common auth failure
            5: "Not authorised",
        }
        reason_str = reason_strings.get(reason_code, f"Unknown ({reason_code})")
        log.error(f"[MQTT]  ❌ Connect failed: {reason_str} (code {reason_code})")
        log.error(f"[MQTT]  Check: MQTT_USER={MQTT_USER!r} and MQTT_PASS is set correctly")

def on_disconnect(client, userdata, flags, reason_code, properties):
    rc = reason_code if reason_code is not None else 0
    if rc != 0:
        log.warning(f"[MQTT]  ⚠️  Unexpected disconnect code={rc} — will auto-reconnect")
    else:
        log.info("[MQTT]  ℹ️  Clean disconnect")

def on_message(client, userdata, msg):
    topic     = msg.topic
    parts     = topic.split("/")
    subtopic  = parts[-1] if len(parts) >= 4 else ""
    device_id = parts[2]  if len(parts) >= 4 else "unknown"

    # [DEBUG] Log every raw message arrival when debug mode is on
    if DEBUG_MODE:
        raw_preview = msg.payload[:120].decode(errors="replace")
        log.debug(f"[MSG]   topic={topic!r}  payload={raw_preview!r}")

    # ── Status / LWT ──────────────────────────────────────────────────────────
    if subtopic == "status":
        payload = msg.payload.decode()
        relay_topic = f"ecg/device/{device_id}/status_relay"
        client.publish(relay_topic, payload, qos=1, retain=True)

        if b"online" in msg.payload:
            _device_set_online(device_id)
            log.info(f"[STATUS] 🟢 Device online: {device_id}")
            with device_lock:
                if device_id in device_states:
                    device_states[device_id].last_seq = -1
                    log.info(f"[STATUS] 🔄 Seq counter reset for {device_id}")
        else:
            _device_set_offline(device_id)
            log.info(f"[STATUS] 🔴 Device offline (LWT): {device_id}")
        return

    if subtopic != "raw":
        log.debug(f"[MSG]   Ignoring unknown subtopic: {subtopic!r}")
        return

    t_recv = time.perf_counter()
    _stats_inc("frames_received")

    # ── Parse JSON ────────────────────────────────────────────────────────────
    try:
        frame = json.loads(msg.payload.decode())
    except json.JSONDecodeError as e:
        log.error(f"[PARSE] ❌ JSON decode error from {device_id}: {e}")
        log.error(f"[PARSE]    Raw bytes: {msg.payload[:80]!r}")
        return

    if frame.get("heartbeat"):
        log.debug(f"[MSG]   Heartbeat from {device_id} — skipping")
        return

    # ── Sequence check ────────────────────────────────────────────────────────
    state      = get_device_state(device_id)
    seq        = frame.get("seq", 0)
    seq_result = validate_sequence(state, seq)

    if not seq_result["valid"]:
        log.warning(f"[SEQ]  🔒 Replay rejected from {device_id} seq={seq}")
        return

    state.last_seen = time.time()
    with state.lock:
        state.frames_total += 1

    # ── Update RR buffer ──────────────────────────────────────────────────────
    bpm = frame.get("bpm", 0)
    if bpm > 30:
        rr_ms = int(60000 / bpm)
        with state.lock:
            state.rr_buffer.append(rr_ms)
            state.bpm_history.append(bpm)

    # ── Relay immediately ─────────────────────────────────────────────────────
    relay_payload = {
        "device_id": device_id,
        "raw_value": frame.get("raw_value", 2048),
        "bpm":       bpm,
        "leads_off": frame.get("leads_off", False),
        "seq":       seq,
        "seq_gap":   seq_result["gap"],
        "server_ts": int(time.time() * 1000),
    }

    vitals_topic = f"ecg/device/{device_id}/vitals"
    ok = client.publish(vitals_topic, json.dumps(relay_payload), qos=0)
    _stats_inc("frames_relayed")

    relay_ms = round((time.perf_counter() - t_recv) * 1000, 3)

    # [DEBUG] Log relay confirmation
    if DEBUG_MODE:
        log.debug(f"[RELAY] ⚡ seq={seq} bpm={bpm} "
                  f"raw={frame.get('raw_value')} "
                  f"leads_off={frame.get('leads_off')} "
                  f"relay_ms={relay_ms} "
                  f"pub_rc={ok.rc}")

    # ── ML pipeline (only when ENABLE_ML=1) ───────────────────────────────────
    # [DEBUG] Skip ML entirely when ENABLE_ML=0 — saves CPU, cleaner logs
    if ENABLE_ML and not frame.get("leads_off", False):
        userdata["executor"].submit(ml_pipeline, frame, state, client)
    elif DEBUG_MODE and not ENABLE_ML:
        pass  # Don't spam "ML disabled" on every frame

def on_publish(client, userdata, mid, reason_code, properties):
    if DEBUG_MODE:
        log.debug(f"[PUB]   mid={mid} rc={reason_code}")

# ── Main ───────────────────────────────────────────────────────────────────────
def run_mqtt():
    executor = BoundedExecutor(max_workers=ML_WORKERS, max_queue=ML_QUEUE_LIMIT)

    client = mqtt.Client(
        mqtt.CallbackAPIVersion.VERSION2,
        client_id="ecg_server",
        userdata={"executor": executor}
    )

    if MQTT_USER:
        client.username_pw_set(MQTT_USER, MQTT_PASS if MQTT_PASS else None)
        log.info(f"[MQTT]  🔑 Auth: user={MQTT_USER!r}")
    else:
        log.warning("[MQTT]  ⚠️  No credentials — running unauthenticated (dev/test only)")

    client.on_connect    = on_connect
    client.on_disconnect = on_disconnect
    client.on_message    = on_message
    client.on_publish    = on_publish

    client.reconnect_delay_set(min_delay=1, max_delay=60)

    log.info(f"[MQTT]  Connecting to {BROKER_HOST}:{BROKER_PORT} ...")
    try:
        client.connect(BROKER_HOST, BROKER_PORT, keepalive=20)
    except ConnectionRefusedError:
        log.error(f"[MQTT]  ❌ Connection refused at {BROKER_HOST}:{BROKER_PORT}")
        log.error("[MQTT]     Is Mosquitto running?  sudo systemctl status mosquitto")
        log.error("[MQTT]     Is firewall open?       sudo ufw status")
        raise

    client.loop_start()
    return client, executor

def run_flask():
    import logging as pylog
    pylog.getLogger("werkzeug").setLevel(pylog.ERROR)
    flask_app.run(host="0.0.0.0", port=FLASK_PORT, threaded=True, debug=False)

if __name__ == "__main__":
    eviction_thread = threading.Thread(target=_eviction_loop, daemon=True)
    eviction_thread.start()

    flask_thread = threading.Thread(target=run_flask, daemon=True)
    flask_thread.start()

    mqtt_client, executor = run_mqtt()

    last_stats_time = time.time()
    try:
        while True:
            time.sleep(5)
            now = time.time()
            with _stats_lock:
                devices   = list(server_stats["connected_devices"])
                recv      = server_stats["frames_received"]
                relay     = server_stats["frames_relayed"]
                ml        = server_stats["ml_inferences"]
                dropped   = server_stats["ml_dropped"]

            uptime = round(now - START_TIME, 0)
            rate   = round(recv / max(uptime, 1), 1)

            log.info(
                f"[STATS] recv={recv} relay={relay} "
                f"ml={ml} ml_dropped={dropped} "
                f"rate≈{rate}fps devices={devices} "
                f"uptime={uptime}s"
            )
    except KeyboardInterrupt:
        log.info("[MAIN]  🛑 Shutting down...")
        executor.shutdown(wait=False)
        mqtt_client.loop_stop()
        mqtt_client.disconnect()
