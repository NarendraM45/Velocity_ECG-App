import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';

class PrivacyCard extends StatefulWidget {
  const PrivacyCard({super.key});

  @override
  State<PrivacyCard> createState() => _PrivacyCardState();
}

class _PrivacyCardState extends State<PrivacyCard> {
  final List<String> _logs = [];
  final ScrollController _scrollController = ScrollController();
  late Timer _timer;
  
  final List<String> _mockLogMessages = [
    "[Edge] Extracting QRS Complex...",
    "[Edge] R-Peaks detected at interval 0.8s",
    "[Security] Applying AES-256 Encryption...",
    "[Cloud] Transmitting Encrypted Features Only.",
    "[Cloud] Payload received, mapping to Trust ID.",
    "[System] Local memory buffer cleared.",
  ];
  
  int _logIndex = 0;

  @override
  void initState() {
    super.initState();
    // Add initial log
    _logs.add("[Init] Starting Privacy-Preserving Analytics Engine...");
    
    _timer = Timer.periodic(const Duration(milliseconds: 1200), (timer) {
      if (mounted) {
        setState(() {
          _logs.add(_mockLogMessages[_logIndex]);
          _logIndex = (_logIndex + 1) % _mockLogMessages.length;
          
          if (_logs.length > 50) {
            _logs.removeAt(0);
          }
        });
        
        // Auto-scroll Down
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.fingerprint, color: Color(0xFF00FFCC)),
                const SizedBox(width: 8),
                Text(
                  "PRIVACY-PRESERVING ANALYTICS",
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              height: 160,
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF030508), // deep black terminal
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white10),
              ),
              child: ListView.builder(
                controller: _scrollController,
                itemCount: _logs.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2.0),
                    child: Text(
                      "> ${_logs[index]}",
                      style: GoogleFonts.robotoMono(
                        color: const Color(0xFF00E676),
                        fontSize: 12,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
