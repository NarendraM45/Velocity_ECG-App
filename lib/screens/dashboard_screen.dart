import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../widgets/ecg_monitor_card.dart';
import '../widgets/bandwidth_card.dart';
import '../widgets/privacy_card.dart';
import '../widgets/security_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // A responsive approach to adapting columns
    final isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0F19),
        elevation: 0,
        title: Row(
          children: [
            Hero(
              tag: 'dashboard_hero_icon',
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00FFCC), Color(0xFF0088AA)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(context).primaryColor.withOpacity(0.5),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Icon(Icons.monitor_heart, size: 24, color: Colors.white),
              ),
            ),
            const SizedBox(width: 16),
            Text(
              "ECG Edge Intelligence",
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF00FFCC).withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFF00FFCC),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Color(0xFF00FFCC), blurRadius: 4, spreadRadius: 1),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  "SYS. ONLINE",
                  style: GoogleFonts.robotoMono(
                    color: const Color(0xFF00FFCC),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          )
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          // Subtle background texture/gradient
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 2.0,
            colors: [
              Color(0xFF101625),
              Color(0xFF0B0F19),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (isDesktop) {
                  return Column(
                     crossAxisAlignment: CrossAxisAlignment.stretch,
                     children: [
                       const EcgMonitorCard(),
                       const SizedBox(height: 16),
                       Row(
                         crossAxisAlignment: CrossAxisAlignment.start,
                         children: [
                           const Expanded(child: BandwidthCard()),
                           const SizedBox(width: 16),
                           Expanded(
                             child: Column(
                               children: const [
                                 PrivacyCard(),
                                 SizedBox(height: 16),
                                 SecurityCard(),
                               ],
                             ),
                           ),
                         ],
                       )
                     ],
                  );
                } else {
                  // Mobile or smaller tablet
                  return Column(
                    children: const [
                      EcgMonitorCard(),
                      SizedBox(height: 16),
                      BandwidthCard(),
                      SizedBox(height: 16),
                      PrivacyCard(),
                      SizedBox(height: 16),
                      SecurityCard(),
                      SizedBox(height: 32), // bottom padding
                    ],
                  );
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}
