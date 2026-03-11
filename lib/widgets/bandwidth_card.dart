import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import 'dart:math';

class BandwidthCard extends StatefulWidget {
  const BandwidthCard({super.key});

  @override
  State<BandwidthCard> createState() => _BandwidthCardState();
}

class _BandwidthCardState extends State<BandwidthCard> {
  bool _isHighBandwidth = false;
  late Timer _timer;
  double _cpuLoad = 12.0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (mounted) {
        setState(() {
          _isHighBandwidth = !_isHighBandwidth;
          _cpuLoad = _isHighBandwidth 
              ? 68.0 + Random().nextDouble() * 5 
              : 10.0 + Random().nextDouble() * 4;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = _isHighBandwidth ? Theme.of(context).colorScheme.error : Theme.of(context).primaryColor;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.router, color: Colors.white70),
                const SizedBox(width: 8),
                Text(
                  "EDGE BANDWIDTH ADAPTATION",
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Current Mode",
                  style: GoogleFonts.outfit(color: Colors.white54, fontSize: 14),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  child: Container(
                    key: ValueKey(_isHighBandwidth),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: color.withOpacity(0.5)),
                    ),
                    child: Text(
                      _isHighBandwidth ? "Anomaly (100 Hz RAW)" : "Normal (1 Hz)",
                      style: GoogleFonts.robotoMono(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              "Transmission Flow",
              style: GoogleFonts.outfit(color: Colors.white54, fontSize: 14),
            ),
            const SizedBox(height: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              height: 8,
              width: double.infinity,
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(4),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 500),
                        width: _isHighBandwidth ? constraints.maxWidth : constraints.maxWidth * 0.1,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(4),
                          boxShadow: [
                            BoxShadow(color: color.withOpacity(0.5), blurRadius: 8),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "ESP32 Edge CPU Load",
                  style: GoogleFonts.outfit(color: Colors.white54, fontSize: 14),
                ),
                Text(
                  "${_cpuLoad.toStringAsFixed(1)}%",
                  style: GoogleFonts.robotoMono(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
