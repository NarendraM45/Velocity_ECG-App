// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/ecg_session.dart';

class PdfExportService {
  static Future<void> generateAndPrintSession(EcgSession session) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'ESG-SUAS Clinical Telemetry Report',
                    style: pw.TextStyle(
                      fontSize: 20,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue900,
                    ),
                  ),
                  pw.Text(
                    'SECURITY: CONFIDENTIAL',
                    style: const pw.TextStyle(
                      fontSize: 10,
                      color: PdfColors.red800,
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Divider(),

              // Session Information
              pw.Text('Session Details', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              _buildMetricRow('Recording ID', session.id.toString()),
              _buildMetricRow('Bound Device (IoT)', session.deviceId),
              _buildMetricRow('Start Timestamp', session.startTime.toIso8601String()),
              _buildMetricRow(
                'End Timestamp',
                session.endTime != null ? session.endTime!.toIso8601String() : 'ONGOING',
              ),
              pw.SizedBox(height: 10),
              pw.Divider(),

              // Clinical Aggregates
              pw.SizedBox(height: 10),
              pw.Text('Aggregated Analytics', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              _buildMetricRow('Average BPM', '${session.avgBpm.toStringAsFixed(1)} bpm'),
              _buildMetricRow('Max BPM', '${session.maxBpm.toStringAsFixed(1)} bpm'),
              _buildMetricRow('Min BPM', '${session.minBpm.toStringAsFixed(1)} bpm'),
              _buildMetricRow('Dominant Arrhythmia', session.dominantArrhythmia),
              _buildMetricRow('Average ML Stress Index', session.avgStressIndex.toStringAsFixed(2)),
              
              // Security Envelope Info
              pw.SizedBox(height: 10),
              pw.Divider(),
              pw.SizedBox(height: 10),
              pw.Text('Integrity Envelope', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              _buildMetricRow('Packets Evaluated', session.framesProcessed.toString()),
              _buildMetricRow('Network Drop Anomalies', session.totalAnomalies.toString()),
              _buildMetricRow('Security Compromised', session.securityCompromised ? 'YES' : 'NO'),

              // Footer notes
              pw.Spacer(),
              pw.Divider(),
              pw.Text(
                'Generated via ESG-SUAS Embedded Edge ML Platform. Ensure validity of signatures before clinical ingestion.',
                style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey),
              ),
            ],
          );
        },
      ),
    );

    // Prompt user print/share UI natively via platform channels
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'ESG_Session_${session.id}.pdf',
    );
  }

  static pw.Row _buildMetricRow(String label, String value) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label, style: const pw.TextStyle(fontSize: 12)),
        pw.Text(value, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
      ],
    );
  }
}
