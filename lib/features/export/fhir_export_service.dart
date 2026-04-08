// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/models/ecg_session.dart';
import '../../core/providers/auth_provider.dart';

class FhirExportService {
  FhirExportService(this.ref);

  final Ref ref;

  String generateFhirObservation(EcgSession session) {
    final patientName = ref.read(authProvider).user?.name ?? 'Unknown Patient';
    final payload = <String, dynamic>{
      'resourceType': 'Observation',
      'status': 'final',
      'category': [
        {
          'coding': [
            {
              'system':
                  'http://terminology.hl7.org/CodeSystem/observation-category',
              'code': 'vital-signs',
            },
          ],
        },
      ],
      'code': {
        'coding': [
          {
            'system': 'http://loinc.org',
            'code': '11524-6',
            'display': 'ECG Study',
          },
        ],
      },
      'subject': {'display': patientName},
      'effectiveDateTime': session.startTime.toUtc().toIso8601String(),
      'component': [
        {
          'code': {
            'coding': [
              {'code': '8867-4', 'display': 'Heart rate'},
            ],
          },
          'valueQuantity': {
            'value': session.avgBpm,
            'unit': 'beats/min',
          },
        },
        {
          'code': {
            'coding': [
              {'code': '80404-7', 'display': 'SDNN'},
            ],
          },
          'valueQuantity': {
            'value': session.avgSdnn,
            'unit': 'ms',
          },
        },
        {
          'code': {
            'coding': [
              {'code': '80406-2', 'display': 'RMSSD'},
            ],
          },
          'valueQuantity': {
            'value': session.avgRmssd,
            'unit': 'ms',
          },
        },
        {
          'code': {
            'coding': [
              {'code': '59118-3', 'display': 'Rhythm'},
            ],
          },
          'valueString': session.dominantArrhythmia,
        },
      ],
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  Future<void> shareObservation(EcgSession session) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/ecg_session_${session.id}_fhir.json');
    await file.writeAsString(generateFhirObservation(session));
    await Share.shareXFiles(
      [XFile(file.path)],
      subject: 'ECG-SUAS FHIR R4 Observation',
    );
  }
}

final fhirExportServiceProvider = Provider<FhirExportService>((ref) {
  return FhirExportService(ref);
});
