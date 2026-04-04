# FHIR Export Notes

ECG-SUAS exports session data as a FHIR R4 `Observation` resource so clinical systems can ingest the data in a standard format.

## LOINC codes

- `11524-6`: ECG Study
- `8867-4`: Heart rate
- `80404-7`: SDNN
- `80406-2`: RMSSD
- `59118-3`: Rhythm

Receiving clinicians can import the JSON into compatible workflows in Epic, Cerner, or Apple Health using their FHIR ingestion tools.
