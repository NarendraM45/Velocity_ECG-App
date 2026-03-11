import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SecurityCard extends StatefulWidget {
  const SecurityCard({super.key});

  @override
  State<SecurityCard> createState() => _SecurityCardState();
}

class _SecurityCardState extends State<SecurityCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
       vsync: this,
       duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    _glowAnimation = Tween<double>(begin: 2.0, end: 15.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildMetricRow(String label, String value, Color statusColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.check_circle, color: statusColor, size: 16),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.outfit(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
          Text(
             value,
             style: GoogleFonts.robotoMono(
               color: statusColor,
               fontWeight: FontWeight.bold,
               fontSize: 13,
             ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
             Row(
               children: [
                 const Icon(Icons.security, color: Color(0xFF00FFCC)),
                 const SizedBox(width: 8),
                 Text(
                   "TRUST-AWARE NETWORK",
                   style: GoogleFonts.outfit(
                     fontSize: 16,
                     fontWeight: FontWeight.bold,
                     color: Colors.white,
                   ),
                 ),
               ],
             ),
             const SizedBox(height: 24),
             Center(
               child: AnimatedBuilder(
                 animation: _glowAnimation,
                 builder: (context, child) {
                   return Container(
                     padding: const EdgeInsets.all(16),
                     decoration: BoxDecoration(
                       shape: BoxShape.circle,
                       color: const Color(0xFF00E676).withOpacity(0.05),
                       boxShadow: [
                         BoxShadow(
                           color: const Color(0xFF00E676).withOpacity(0.3),
                           blurRadius: _glowAnimation.value,
                           spreadRadius: _glowAnimation.value / 2,
                         )
                       ],
                     ),
                     child: const Icon(
                       Icons.shield_outlined,
                       color: Color(0xFF00E676),
                       size: 48,
                     ),
                   );
                 },
               ),
             ),
             const SizedBox(height: 24),
             const Divider(color: Colors.white10),
             const SizedBox(height: 8),
             _buildMetricRow("Replay Attack Detection", "Active", const Color(0xFF00E676)),
             _buildMetricRow("Packet Entropy", "Normal", const Color(0xFF00FFCC)),
             _buildMetricRow("Spoofing Attempts", "0", const Color(0xFF00E676)),
          ],
        ),
      ),
    );
  }
}
