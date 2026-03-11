import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'dart:convert';
import 'dart:async';

class EcgMonitorCard extends StatefulWidget {
  const EcgMonitorCard({super.key});

  @override
  State<EcgMonitorCard> createState() => _EcgMonitorCardState();
}

class _EcgMonitorCardState extends State<EcgMonitorCard>
    with SingleTickerProviderStateMixin {
  // ── ECG data ──────────────────────────────────────────────────────────────
  final List<FlSpot> _spots = [];
  final int _maxPoints = 150; // ~6 seconds at 25 Hz
  double _time = 0;

  // ── Vitals ────────────────────────────────────────────────────────────────
  int _bpm = 0;
  bool _leadsOff = false;

  // ── Connection state ──────────────────────────────────────────────────────
  bool _isConnected = false;
  bool _isReconnecting = false;
  WebSocketChannel? _channel;
  StreamSubscription? _subscription;
  Timer? _reconnectTimer;

  // ── Heart pulse animation ─────────────────────────────────────────────────
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  // ✅ FIXED: Flutter connects to /ws/vitals (server fans data from /ws/device)
  static const String _wsUrl = 'ws://172.24.96.218:5000/ws/vitals';

  @override
  void initState() {
    super.initState();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.35).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeOut),
    );

    _connectWebSocket();
  }

  // ── WebSocket connection ───────────────────────────────────────────────────
  void _connectWebSocket() {
    if (!mounted) return;
    setState(() => _isReconnecting = true);

    try {
      final channel = WebSocketChannel.connect(Uri.parse(_wsUrl));
      _channel = channel;

      _subscription?.cancel();
      _subscription = channel.stream.listen(
        (message) {
          if (!mounted) return;
          // Mark connected on first successful message
          if (!_isConnected) {
            setState(() {
              _isConnected = true;
              _isReconnecting = false;
            });
          }
          _handleMessage(message.toString());
        },
        onError: (error) {
          debugPrint('WS error: $error');
          _scheduleReconnect();
        },
        onDone: () {
          debugPrint('WS closed');
          _scheduleReconnect();
        },
        cancelOnError: true,
      );
    } catch (e) {
      debugPrint('WS connect exception: $e');
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    if (!mounted) return;
    setState(() {
      _isConnected = false;
      _isReconnecting = true;
    });
    _subscription?.cancel();
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 3), _connectWebSocket);
  }

  // ── Data handler ───────────────────────────────────────────────────────────
  void _handleMessage(String payload) {
    try {
      final data = jsonDecode(payload) as Map<String, dynamic>;

      // ✅ FIXED: Ignore server keepalive heartbeats silently
      if (data.containsKey('heartbeat')) return;

      final int newBpm       = (data['bpm']       as num?)?.toInt()    ?? _bpm;
      final bool isLeadsOff  = (data['leads_off'] as bool?) ?? false;
      final double rawValue  = (data['raw_value'] as num?)?.toDouble() ?? 0.0;

      // Trigger heart pulse animation on each BPM update when alive
      if (newBpm > 0 && !isLeadsOff && newBpm != _bpm) {
        _pulseCtrl.forward(from: 0).then((_) => _pulseCtrl.reverse());
      }

      setState(() {
        _bpm      = newBpm;
        _leadsOff = isLeadsOff;
        _time    += 1.0;

        _spots.add(FlSpot(_time, rawValue));
        if (_spots.length > _maxPoints) {
          _spots.removeAt(0);
        }
      });
    } catch (e) {
      debugPrint('Parse error: $e  payload: $payload');
    }
  }

  @override
  void dispose() {
    _reconnectTimer?.cancel();
    _subscription?.cancel();
    _channel?.sink.close();
    _pulseCtrl.dispose();
    super.dispose();
  }

  // ── UI ─────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final Color accentColor = _leadsOff
        ? Theme.of(context).colorScheme.error
        : (_isConnected ? const Color(0xFF00FFCC) : Colors.amber);

    final String statusText = _leadsOff
        ? "CRITICAL: LEADS OFF"
        : (_isConnected
            ? "LIVE STREAM ACTIVE"
            : (_isReconnecting ? "RECONNECTING…" : "CONNECTING TO EDGE…"));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header row ─────────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "LIVE ECG MONITOR",
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),
                _StatusBadge(color: accentColor, label: statusText),
              ],
            ),

            const SizedBox(height: 20),

            // ── BPM display with pulse animation ──────────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ScaleTransition(
                  scale: _pulseAnim,
                  child: Icon(
                    Icons.favorite_rounded,
                    color: _leadsOff
                        ? Colors.grey
                        : Theme.of(context).colorScheme.error,
                    size: 36,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  _bpm > 0 ? "$_bpm" : "--",
                  style: GoogleFonts.robotoMono(
                    fontSize: 52,
                    fontWeight: FontWeight.w800,
                    color: _leadsOff ? Colors.grey : Colors.white,
                  ),
                ),
                Text(
                  "  BPM",
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ── ECG waveform chart ─────────────────────────────────────────
            SizedBox(
              height: 200,
              width: double.infinity,
              child: _spots.isEmpty
                  ? Center(
                      child: Text(
                        "Waiting for ECG data…",
                        style: GoogleFonts.robotoMono(
                          color: Colors.white24,
                          fontSize: 12,
                        ),
                      ),
                    )
                  : ClipRect(
                      child: LineChart(
                        duration: Duration.zero,
                        LineChartData(
                          minY: 0,
                          maxY: 4096,
                          minX: _spots.first.x,
                          maxX: _spots.last.x,
                          clipData: FlClipData.all(),
                          gridData: FlGridData(
                            show: true,
                            getDrawingHorizontalLine: (_) => FlLine(
                              color: const Color(0xFF00FFCC).withOpacity(0.05),
                              strokeWidth: 1,
                            ),
                            getDrawingVerticalLine: (_) => FlLine(
                              color: const Color(0xFF00FFCC).withOpacity(0.05),
                              strokeWidth: 1,
                            ),
                          ),
                          titlesData: const FlTitlesData(show: false),
                          borderData: FlBorderData(show: false),
                          lineBarsData: [
                            LineChartBarData(
                              spots: List.from(_spots),
                              isCurved: false,
                              color: _leadsOff
                                  ? Colors.grey.withOpacity(0.3)
                                  : const Color(0xFF00FFCC),
                              barWidth: 1.8,
                              isStrokeCapRound: true,
                              dotData: const FlDotData(show: false),
                              belowBarData: BarAreaData(
                                show: true,
                                gradient: LinearGradient(
                                  colors: [
                                    accentColor.withOpacity(0.25),
                                    accentColor.withOpacity(0.0),
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Reusable status badge widget ───────────────────────────────────────────────
class _StatusBadge extends StatelessWidget {
  final Color color;
  final String label;

  const _StatusBadge({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            margin: const EdgeInsets.only(right: 6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [BoxShadow(color: color, blurRadius: 4)],
            ),
          ),
          Text(
            label,
            style: GoogleFonts.robotoMono(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
