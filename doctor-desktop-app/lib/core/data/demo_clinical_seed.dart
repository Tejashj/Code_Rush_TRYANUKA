import 'dart:math' as math;
import 'package:chiguru_shared/chiguru_shared.dart';
import '../../features/cohort/models/cohort_patient_summary.dart';
import '../../features/digital_twin_inspector/models/hr_anomaly_alert.dart';
import '../../features/gateway/models/medmesh_gateway_models.dart';
import '../../features/triage/models/triage_alert_item.dart';

/// Deterministic Chiguru PHC clinical fallback dataset used when Supabase/Firebase
/// are offline or unconfigured, ensuring immediate desktop triage readiness.
abstract final class DemoClinicalSeed {
  static final DateTime _baseNow = DateTime.now().toUtc();

  static final List<MaternalProfile> doctors = [
    MaternalProfile(
      id: 'doc-ananya',
      role: ChiguruUserRole.doctor,
      fullName: 'Dr. Ananya Rao (OB-GYN)',
      phoneNumber: '+919448011220',
      district: 'Thirthahalli PHC',
      createdAt: _baseNow.subtract(const Duration(days: 120)),
    ),
    MaternalProfile(
      id: 'doc-mahesh',
      role: ChiguruUserRole.doctor,
      fullName: 'Dr. Mahesh Kulkarni (MO)',
      phoneNumber: '+919448011330',
      district: 'Sagara CHC',
      createdAt: _baseNow.subtract(const Duration(days: 90)),
    ),
    MaternalProfile(
      id: 'doc-divya',
      role: ChiguruUserRole.doctor,
      fullName: 'Dr. Divya Shenoy (PHC)',
      phoneNumber: '+919448011440',
      district: 'Sringeri PHC',
      createdAt: _baseNow.subtract(const Duration(days: 60)),
    ),
  ];

  static final List<MaternalProfile> ashaWorkers = [
    const MaternalProfile(
      id: 'asha-shobha',
      role: ChiguruUserRole.ashaWorker,
      fullName: 'Shobha Naik (ASHA)',
      phoneNumber: '+919845123001',
      district: 'Thirthahalli PHC',
    ),
    const MaternalProfile(
      id: 'asha-rekha',
      role: ChiguruUserRole.ashaWorker,
      fullName: 'Rekha Gowda (ASHA)',
      phoneNumber: '+919845123002',
      district: 'Sagara CHC',
    ),
    const MaternalProfile(
      id: 'asha-sumathi',
      role: ChiguruUserRole.ashaWorker,
      fullName: 'Sumathi Bhat (ASHA)',
      phoneNumber: '+919845123003',
      district: 'Hosanagara PHC',
    ),
    const MaternalProfile(
      id: 'asha-meena',
      role: ChiguruUserRole.ashaWorker,
      fullName: 'Meena Poojary (ASHA)',
      phoneNumber: '+919845123004',
      district: 'Sringeri PHC',
    ),
  ];

  static final List<MaternalProfile> patients = [
    const MaternalProfile(
      id: 'pat-kavitha',
      role: ChiguruUserRole.patient,
      fullName: 'Kavitha Hegde',
      phoneNumber: '+919900112201',
      district: 'Thirthahalli PHC',
      gestationalWeek: 34,
      weightKg: 64.5,
      ashaWorkerId: 'asha-shobha',
      consultingDoctorId: 'doc-ananya',
      fcmToken: 'demo-token-kavitha',
    ),
    const MaternalProfile(
      id: 'pat-lakshmi',
      role: ChiguruUserRole.patient,
      fullName: 'Lakshmi Devadiga',
      phoneNumber: '+919900112202',
      district: 'Sagara CHC',
      gestationalWeek: 31,
      weightKg: 59.0,
      ashaWorkerId: 'asha-rekha',
      consultingDoctorId: 'doc-mahesh',
      fcmToken: 'demo-token-lakshmi',
    ),
    const MaternalProfile(
      id: 'pat-rashmi',
      role: ChiguruUserRole.patient,
      fullName: 'Rashmi Achari',
      phoneNumber: '+919900112203',
      district: 'Hosanagara PHC',
      gestationalWeek: 28,
      weightKg: 54.2,
      ashaWorkerId: 'asha-sumathi',
      consultingDoctorId: 'doc-ananya',
      fcmToken: 'demo-token-rashmi',
    ),
    const MaternalProfile(
      id: 'pat-deepa',
      role: ChiguruUserRole.patient,
      fullName: 'Deepa Kulal',
      phoneNumber: '+919900112204',
      district: 'Sringeri PHC',
      gestationalWeek: 37,
      weightKg: 68.0,
      ashaWorkerId: 'asha-meena',
      consultingDoctorId: 'doc-divya',
      fcmToken: 'demo-token-deepa',
    ),
    const MaternalProfile(
      id: 'pat-sujata',
      role: ChiguruUserRole.patient,
      fullName: 'Sujata Moolya',
      phoneNumber: '+919900112205',
      district: 'Thirthahalli PHC',
      gestationalWeek: 22,
      weightKg: 52.8,
      ashaWorkerId: 'asha-shobha',
      consultingDoctorId: 'doc-ananya',
      fcmToken: 'demo-token-sujata',
    ),
  ];

  static List<TriageAlertItem> initialTriageAlerts() {
    return [
      TriageAlertItem(
        packet: MedMeshEmergencyPacket(
          alertId: 'mm-p0-001',
          patientId: 'pat-kavitha',
          recordedByUserId: 'asha-shobha',
          district: 'Thirthahalli PHC',
          deviceId: 'esp32-band-041a',
          alertType: 'PREECLAMPSIA_SOS',
          riskScore: 94.0,
          severity: RiskSeverity.critical,
          priorityTier: 'P0',
          systolicBp: 164,
          diastolicBp: 108,
          heartRate: 114,
          spo2: 93.8,
          temperature: 38.0,
          latitude: 13.6889,
          longitude: 75.2458,
          notes:
              'Autoencoder MSE 0.094 + visual scotoma & +2 urine protein reported via MedMesh BLE (3 relay hops). Immediate MgSO4 / PHC stabilization review.',
          acknowledged: false,
          recordedAt: _baseNow.subtract(const Duration(minutes: 2)),
        ),
        patientName: 'Kavitha Hegde',
        ashaWorkerName: 'Shobha Naik (ASHA)',
        channelLabel: 'MedMesh BLE • 3 hops',
        syncState: 'synced',
        assignedDoctorId: 'doc-ananya',
        assignedDoctorName: 'Dr. Ananya Rao (OB-GYN)',
      ),
      TriageAlertItem(
        packet: MedMeshEmergencyPacket(
          alertId: 'mm-p0-002',
          patientId: 'pat-deepa',
          recordedByUserId: 'pat-deepa',
          district: 'Sringeri PHC',
          deviceId: 'aura-epds-019',
          alertType: 'EPDS_SELF_HARM_LOCK',
          riskScore: 88.0,
          severity: RiskSeverity.critical,
          priorityTier: 'P0',
          heartRate: 108,
          spo2: 96.5,
          notes:
              'EPDS screening triggered Emergency Lock (Score 19/30, Q10 > 0). ASHA outreach dispatched; immediate clinician tele-call required.',
          acknowledged: false,
          recordedAt: _baseNow.subtract(const Duration(minutes: 7)),
        ),
        patientName: 'Deepa Kulal',
        ashaWorkerName: 'Meena Poojary (ASHA)',
        channelLabel: 'Firebase /live_alerts SSE',
        syncState: 'live',
      ),
      TriageAlertItem(
        packet: MedMeshEmergencyPacket(
          alertId: 'mm-p1-003',
          patientId: 'pat-lakshmi',
          recordedByUserId: 'asha-rekha',
          district: 'Sagara CHC',
          deviceId: 'esp32-band-087c',
          alertType: 'ESP32_HYPOXIA_TACHY',
          riskScore: 72.5,
          severity: RiskSeverity.high,
          priorityTier: 'P1',
          systolicBp: 146,
          diastolicBp: 94,
          heartRate: 124,
          spo2: 91.6,
          temperature: 37.6,
          notes:
              'ESP32 wearable continuous window shows SpO2 dip to 91.6% with tachycardia (124 BPM) & Hb 9.4 g/dL.',
          acknowledged: false,
          recordedAt: _baseNow.subtract(const Duration(minutes: 16)),
        ),
        patientName: 'Lakshmi Devadiga',
        ashaWorkerName: 'Rekha Gowda (ASHA)',
        channelLabel: 'ESP32 Vitals Anomaly',
        syncState: 'synced',
        assignedDoctorId: 'doc-mahesh',
        assignedDoctorName: 'Dr. Mahesh Kulkarni (MO)',
      ),
      TriageAlertItem(
        packet: MedMeshEmergencyPacket(
          alertId: 'mm-p2-004',
          patientId: 'pat-rashmi',
          recordedByUserId: 'asha-sumathi',
          district: 'Hosanagara PHC',
          deviceId: 'asha-tablet-12',
          alertType: 'ASHA_EDEMA_ESCALATION',
          riskScore: 44.0,
          severity: RiskSeverity.moderate,
          priorityTier: 'P2',
          systolicBp: 136,
          diastolicBp: 86,
          heartRate: 94,
          spo2: 97.2,
          temperature: 37.1,
          notes:
              'ASHA home visit logged mild 2mm pitting edema and Category-D prescription scan flag for clinician reconciliation.',
          acknowledged: false,
          recordedAt: _baseNow.subtract(const Duration(minutes: 42)),
        ),
        patientName: 'Rashmi Achari',
        ashaWorkerName: 'Sumathi Bhat (ASHA)',
        channelLabel: 'ASHA Escalation',
        syncState: 'synced',
      ),
    ];
  }

  static Map<String, List<VitalsReading>> vitalsHistoryByPatient() {
    List<VitalsReading> buildSeries({
      required String patientId,
      required double week,
      required List<double> sys,
      required List<double> dia,
      required List<double> hr,
      required List<double> spo2,
      required double hb,
      required double urineProtein,
      required List<double> risks,
    }) {
      return List.generate(sys.length, (i) {
        final score = risks[i];
        return VitalsReading(
          id: 'vit-$patientId-$i',
          patientId: patientId,
          gestationalWeek: week,
          systolicBp: sys[i],
          diastolicBp: dia[i],
          heartRate: hr[i],
          spO2: spo2[i],
          temperature: 36.8 + (i == sys.length - 1 && score > 80 ? 1.2 : 0.2),
          respiratoryRate: 18 + (score > 70 ? 4 : 0),
          bloodGlucose: 98 + i * 3,
          hemoglobin: hb,
          bodyWeight: 60.0 + i * 0.4,
          fetalHeartRate: 142 - (score > 85 ? 14 : 0),
          urineProtein: urineProtein,
          riskScore: score,
          rawMse: score / 1000.0,
          isAnomaly: score >= 50,
          severity: RiskSeverity.fromScore(score),
          source: i.isEven ? 'esp32_ws' : 'ble_wearable',
          recordedAt: _baseNow.subtract(Duration(hours: (sys.length - 1 - i) * 6)),
        );
      });
    }

    return {
      'pat-kavitha': buildSeries(
        patientId: 'pat-kavitha',
        week: 34,
        sys: [128, 134, 142, 150, 158, 164],
        dia: [82, 86, 92, 96, 102, 108],
        hr: [86, 92, 98, 104, 109, 114],
        spo2: [98.2, 97.6, 96.8, 95.5, 94.6, 93.8],
        hb: 10.6,
        urineProtein: 2.0,
        risks: [24, 38, 56, 74, 86, 94],
      ),
      'pat-lakshmi': buildSeries(
        patientId: 'pat-lakshmi',
        week: 31,
        sys: [122, 126, 132, 138, 142, 146],
        dia: [78, 82, 84, 88, 92, 94],
        hr: [88, 94, 102, 110, 118, 124],
        spo2: [97.4, 96.5, 95.2, 93.8, 92.4, 91.6],
        hb: 9.4,
        urineProtein: 1.0,
        risks: [20, 32, 45, 58, 66, 72.5],
      ),
      'pat-rashmi': buildSeries(
        patientId: 'pat-rashmi',
        week: 28,
        sys: [118, 120, 126, 130, 134, 136],
        dia: [76, 78, 80, 82, 84, 86],
        hr: [80, 84, 86, 89, 92, 94],
        spo2: [98.6, 98.4, 98.0, 97.8, 97.5, 97.2],
        hb: 10.1,
        urineProtein: 1.0,
        risks: [14, 18, 26, 33, 39, 44],
      ),
      'pat-deepa': buildSeries(
        patientId: 'pat-deepa',
        week: 37,
        sys: [120, 122, 124, 126, 128, 130],
        dia: [78, 78, 80, 82, 82, 84],
        hr: [82, 88, 92, 96, 102, 108],
        spo2: [98.0, 97.8, 97.5, 97.1, 96.8, 96.5],
        hb: 11.4,
        urineProtein: 0.0,
        risks: [15, 22, 34, 52, 71, 88],
      ),
      'pat-sujata': buildSeries(
        patientId: 'pat-sujata',
        week: 22,
        sys: [114, 116, 115, 118, 116, 118],
        dia: [72, 74, 74, 76, 74, 76],
        hr: [76, 78, 80, 79, 78, 80],
        spo2: [99.0, 98.8, 98.9, 98.7, 98.9, 98.8],
        hb: 11.9,
        urineProtein: 0.0,
        risks: [10, 12, 11, 14, 13, 15],
      ),
    };
  }

  static Map<String, List<EpdsRecord>> epdsByPatient() {
    return {
      'pat-kavitha': [
        EpdsRecord(
          id: 'epds-kav-1',
          patientId: 'pat-kavitha',
          answers: const [1, 1, 0, 1, 1, 0, 1, 1, 0, 0],
          totalScore: 6,
          isEmergencyLocked: false,
          severity: RiskSeverity.low,
          recordedAt: _baseNow.subtract(const Duration(days: 14)),
        ),
        EpdsRecord(
          id: 'epds-kav-2',
          patientId: 'pat-kavitha',
          answers: const [1, 2, 1, 1, 1, 1, 1, 1, 1, 0],
          totalScore: 10,
          isEmergencyLocked: false,
          severity: RiskSeverity.high,
          recordedAt: _baseNow.subtract(const Duration(days: 2)),
        ),
      ],
      'pat-deepa': [
        EpdsRecord(
          id: 'epds-dep-1',
          patientId: 'pat-deepa',
          answers: const [1, 1, 1, 1, 1, 1, 1, 1, 1, 0],
          totalScore: 9,
          isEmergencyLocked: false,
          severity: RiskSeverity.low,
          recordedAt: _baseNow.subtract(const Duration(days: 21)),
        ),
        EpdsRecord(
          id: 'epds-dep-2',
          patientId: 'pat-deepa',
          answers: const [2, 2, 1, 2, 1, 1, 1, 1, 1, 0],
          totalScore: 12,
          isEmergencyLocked: false,
          severity: RiskSeverity.high,
          recordedAt: _baseNow.subtract(const Duration(days: 7)),
        ),
        EpdsRecord(
          id: 'epds-dep-3',
          patientId: 'pat-deepa',
          answers: const [2, 2, 2, 2, 2, 2, 2, 2, 1, 2],
          totalScore: 19,
          isEmergencyLocked: true,
          severity: RiskSeverity.critical,
          recordedAt: _baseNow.subtract(const Duration(minutes: 10)),
        ),
      ],
      'pat-lakshmi': [
        EpdsRecord(
          id: 'epds-lak-1',
          patientId: 'pat-lakshmi',
          answers: const [1, 1, 1, 1, 1, 1, 1, 0, 0, 0],
          totalScore: 7,
          isEmergencyLocked: false,
          severity: RiskSeverity.low,
          recordedAt: _baseNow.subtract(const Duration(days: 5)),
        ),
      ],
      'pat-rashmi': [
        EpdsRecord(
          id: 'epds-ras-1',
          patientId: 'pat-rashmi',
          answers: const [1, 0, 1, 1, 1, 0, 1, 0, 0, 0],
          totalScore: 5,
          isEmergencyLocked: false,
          severity: RiskSeverity.low,
          recordedAt: _baseNow.subtract(const Duration(days: 4)),
        ),
      ],
      'pat-sujata': [
        EpdsRecord(
          id: 'epds-suj-1',
          patientId: 'pat-sujata',
          answers: const [0, 1, 0, 1, 0, 1, 0, 0, 0, 0],
          totalScore: 3,
          isEmergencyLocked: false,
          severity: RiskSeverity.low,
          recordedAt: _baseNow.subtract(const Duration(days: 3)),
        ),
      ],
    };
  }

  static Map<String, List<SubjectiveCheckin>> subjectiveByPatient() {
    return {
      'pat-kavitha': [
        SubjectiveCheckin(
          id: 'sub-kav-1',
          patientId: 'pat-kavitha',
          recordedByUserId: 'asha-shobha',
          headacheLocation: 'forehead',
          airHungerScore: 6,
          hydrationColorHex: 0xFFD4A017,
          wrongnessScore: 8,
          nestingScore: 3,
          blurSeverity: 0.72,
          hasScotoma: true,
          scotomaCount: 3,
          photopsiaIntensity: 0.65,
          diplopiaPresent: true,
          onsetDurationMinutes: 45,
          estimatedSystolic: 162,
          estimatedDiastolic: 106,
          pittingEdemaDepth: 'severe8mm',
          severity: RiskSeverity.critical,
          recordedAt: _baseNow.subtract(const Duration(minutes: 5)),
        ),
      ],
      'pat-rashmi': [
        SubjectiveCheckin(
          id: 'sub-ras-1',
          patientId: 'pat-rashmi',
          recordedByUserId: 'asha-sumathi',
          headacheLocation: 'baseOfNeck',
          airHungerScore: 4,
          hydrationColorHex: 0xFFE6C229,
          wrongnessScore: 5,
          nestingScore: 4,
          blurSeverity: 0.25,
          hasScotoma: false,
          scotomaCount: 0,
          photopsiaIntensity: 0.1,
          diplopiaPresent: false,
          onsetDurationMinutes: 20,
          estimatedSystolic: 136,
          estimatedDiastolic: 86,
          pittingEdemaDepth: 'mild2mm',
          severity: RiskSeverity.moderate,
          recordedAt: _baseNow.subtract(const Duration(hours: 2)),
        ),
      ],
    };
  }

  static Map<String, List<PrescriptionAlert>> prescriptionsByPatient() {
    return {
      'pat-kavitha': [
        PrescriptionAlert(
          id: 'rx-kav-1',
          patientId: 'pat-kavitha',
          extractedText: 'Tab Labetalol 100mg BD, Tab Iron + Folic Acid OD',
          medications: const [
            MedicationRiskItem(
              name: 'Labetalol 100 mg',
              usage: 'Pregnancy-induced hypertension control',
              pregnancySafety: 'SAFE (First-line antihypertensive in pregnancy)',
            ),
            MedicationRiskItem(
              name: 'Ferrous Ascorbate + Folic Acid',
              usage: 'Maternal anemia prophylaxis',
              pregnancySafety: 'SAFE (Recommended antenatal supplement)',
            ),
          ],
          generalAdvice:
              'Monitor BP every 4 hours. Escalate immediately if BP >= 160/110 or visual aura persists.',
          severity: RiskSeverity.moderate,
          analyzedAt: _baseNow.subtract(const Duration(hours: 8)),
        ),
      ],
      'pat-rashmi': [
        PrescriptionAlert(
          id: 'rx-ras-1',
          patientId: 'pat-rashmi',
          extractedText: 'Tab Ibuprofen 400mg SOS, Tab Calcium 500mg OD',
          medications: const [
            MedicationRiskItem(
              name: 'Ibuprofen 400 mg',
              usage: 'Analgesic / NSAID',
              pregnancySafety:
                  'AVOID IN 3RD TRIMESTER (FDA Category D/Warning — risk of premature ductus arteriosus closure)',
            ),
            MedicationRiskItem(
              name: 'Calcium Carbonate 500 mg',
              usage: 'Bone & preeclampsia prophylaxis',
              pregnancySafety: 'SAFE (Standard antenatal supplementation)',
            ),
          ],
          generalAdvice:
              'Replace NSAID with Paracetamol after obstetric review.',
          severity: RiskSeverity.high,
          analyzedAt: _baseNow.subtract(const Duration(hours: 3)),
        ),
      ],
    };
  }

  static List<CohortPatientSummary> initialCohort() {
    final vitalsMap = vitalsHistoryByPatient();
    final epdsMap = epdsByPatient();
    final ashaById = {for (final a in ashaWorkers) a.id: a.fullName};
    final docById = {for (final d in doctors) d.id: d.fullName};

    return patients.map((p) {
      final readings = vitalsMap[p.id] ?? const [];
      final latest = readings.isNotEmpty ? readings.last : null;
      final epdsList = epdsMap[p.id] ?? const [];
      final latestEpds = epdsList.isNotEmpty ? epdsList.last : null;
      return CohortPatientSummary(
        profile: p,
        ashaWorkerName: ashaById[p.ashaWorkerId] ?? 'Unassigned ASHA',
        doctorName: docById[p.consultingDoctorId] ?? 'Unassigned MO',
        latestVitals: latest,
        latestEpds: latestEpds,
        latestRiskScore: latest?.riskScore ?? 15.0,
        riskSeverity: latest?.severity ?? RiskSeverity.low,
      );
    }).toList();
  }

  static List<GatewaySinkNode> initialSinkNodes() {
    return [
      GatewaySinkNode(
        nodeId: 'sink-thirthahalli-01',
        label: 'Thirthahalli PHC Desk Sink',
        district: 'Thirthahalli PHC',
        transport: 'USB-BLE Bridge + LAN',
        online: true,
        connectedPeers: 7,
        rssiDbm: -52,
        lastHeartbeat: _baseNow.subtract(const Duration(seconds: 12)),
      ),
      GatewaySinkNode(
        nodeId: 'sink-sagara-02',
        label: 'Sagara CHC Relay Gateway',
        district: 'Sagara CHC',
        transport: 'PRoPHET DTN + 4G Backhaul',
        online: true,
        connectedPeers: 4,
        rssiDbm: -64,
        lastHeartbeat: _baseNow.subtract(const Duration(seconds: 28)),
      ),
      GatewaySinkNode(
        nodeId: 'sink-hosanagara-03',
        label: 'Hosanagara Sub-Centre Node',
        district: 'Hosanagara PHC',
        transport: 'MedMesh BLE Store-and-Forward',
        online: true,
        connectedPeers: 3,
        rssiDbm: -71,
        lastHeartbeat: _baseNow.subtract(const Duration(minutes: 2)),
      ),
      GatewaySinkNode(
        nodeId: 'sink-sringeri-04',
        label: 'Sringeri Forest Edge Relay',
        district: 'Sringeri PHC',
        transport: 'Delay-Tolerant BLE Relay',
        online: false,
        connectedPeers: 0,
        rssiDbm: -88,
        lastHeartbeat: _baseNow.subtract(const Duration(minutes: 19)),
      ),
    ];
  }

  static List<DelayTolerantPacketLog> initialPacketLogs() {
    return [
      DelayTolerantPacketLog(
        packetId: 'mm-p0-001',
        sourceDeviceId: 'esp32-band-041a',
        patientName: 'Kavitha Hegde',
        priorityTier: 'P0',
        routingProtocol: 'Epidemic-SOS',
        hopCount: 3,
        ttlHours: 168,
        syncStatus: 'Synced to Supabase + RTDB',
        receivedAt: _baseNow.subtract(const Duration(minutes: 2)),
      ),
      DelayTolerantPacketLog(
        packetId: 'mm-p1-003',
        sourceDeviceId: 'esp32-band-087c',
        patientName: 'Lakshmi Devadiga',
        priorityTier: 'P1',
        routingProtocol: 'PRoPHET-v1',
        hopCount: 2,
        ttlHours: 48,
        syncStatus: 'Delivered & Verified (Ed25519)',
        receivedAt: _baseNow.subtract(const Duration(minutes: 16)),
      ),
      DelayTolerantPacketLog(
        packetId: 'mm-p2-004',
        sourceDeviceId: 'asha-tablet-12',
        patientName: 'Rashmi Achari',
        priorityTier: 'P2',
        routingProtocol: 'SprayAndWait',
        hopCount: 4,
        ttlHours: 24,
        syncStatus: 'Queued for Doctor Review',
        receivedAt: _baseNow.subtract(const Duration(minutes: 42)),
      ),
    ];
  }

  static Map<String, DigitalTwinForecast> digitalTwinForecastsByPatient() {
    return {
      'pat-kavitha': DigitalTwinForecast(
        id: 'dtf-kav-01',
        patientId: 'pat-kavitha',
        computedAt: _baseNow.subtract(const Duration(minutes: 3)),
        preeclampsiaRisk72h: 92.5,
        pretermRisk72h: 48.0,
        personalBpBaselineSystolic: 118.0,
        personalBpBaselineDiastolic: 76.0,
        bpDriftDelta: 46.0,
        activeModalityCount: 6,
        totalModalityCount: 6,
        contributingFactors: const [
          '+46 mmHg systolic drift above 7-day rolling baseline (118/76)',
          'Visual scotoma & diplopia + severe 8mm pitting edema',
          'Urine protein +2 with SpO₂ 93.8%',
        ],
        trajectoryPoints: const [
          DigitalTwinTrajectoryPoint(hoursAhead: 0, preeclampsiaRisk: 78, pretermRisk: 32),
          DigitalTwinTrajectoryPoint(hoursAhead: 12, preeclampsiaRisk: 83, pretermRisk: 36),
          DigitalTwinTrajectoryPoint(hoursAhead: 24, preeclampsiaRisk: 87, pretermRisk: 40),
          DigitalTwinTrajectoryPoint(hoursAhead: 36, preeclampsiaRisk: 89, pretermRisk: 43),
          DigitalTwinTrajectoryPoint(hoursAhead: 48, preeclampsiaRisk: 91, pretermRisk: 45),
          DigitalTwinTrajectoryPoint(hoursAhead: 60, preeclampsiaRisk: 92, pretermRisk: 47),
          DigitalTwinTrajectoryPoint(hoursAhead: 72, preeclampsiaRisk: 92.5, pretermRisk: 48),
        ],
      ),
      'pat-rashmi': DigitalTwinForecast(
        id: 'dtf-ras-01',
        patientId: 'pat-rashmi',
        computedAt: _baseNow.subtract(const Duration(minutes: 25)),
        preeclampsiaRisk72h: 64.0,
        pretermRisk72h: 28.0,
        personalBpBaselineSystolic: 110.0,
        personalBpBaselineDiastolic: 70.0,
        bpDriftDelta: 16.0,
        activeModalityCount: 4,
        totalModalityCount: 6,
        contributingFactors: const [
          '+16 mmHg systolic drift above personal baseline (raw 126/82 vs 110/70)',
          'Mild 2mm pitting edema & occipital headache',
          'NSAID (Ibuprofen) flagged in 3rd-trimester Rx audit',
        ],
        trajectoryPoints: const [
          DigitalTwinTrajectoryPoint(hoursAhead: 0, preeclampsiaRisk: 36, pretermRisk: 18),
          DigitalTwinTrajectoryPoint(hoursAhead: 12, preeclampsiaRisk: 42, pretermRisk: 20),
          DigitalTwinTrajectoryPoint(hoursAhead: 24, preeclampsiaRisk: 48, pretermRisk: 22),
          DigitalTwinTrajectoryPoint(hoursAhead: 36, preeclampsiaRisk: 53, pretermRisk: 24),
          DigitalTwinTrajectoryPoint(hoursAhead: 48, preeclampsiaRisk: 58, pretermRisk: 26),
          DigitalTwinTrajectoryPoint(hoursAhead: 60, preeclampsiaRisk: 61, pretermRisk: 27),
          DigitalTwinTrajectoryPoint(hoursAhead: 72, preeclampsiaRisk: 64, pretermRisk: 28),
        ],
      ),
      'pat-lakshmi': DigitalTwinForecast(
        id: 'dtf-lak-01',
        patientId: 'pat-lakshmi',
        computedAt: _baseNow.subtract(const Duration(minutes: 14)),
        preeclampsiaRisk72h: 71.0,
        pretermRisk72h: 59.0,
        personalBpBaselineSystolic: 116.0,
        personalBpBaselineDiastolic: 74.0,
        bpDriftDelta: 30.0,
        activeModalityCount: 5,
        totalModalityCount: 6,
        contributingFactors: const [
          '+30 mmHg systolic drift with SpO₂ dip (91.6%)',
          'Teammate 1 HR Anomaly Agent: Z=+3.4 sustained tachycardia',
          'Maternal anemia (Hb 9.4 g/dL)',
        ],
        trajectoryPoints: const [
          DigitalTwinTrajectoryPoint(hoursAhead: 0, preeclampsiaRisk: 55, pretermRisk: 44),
          DigitalTwinTrajectoryPoint(hoursAhead: 12, preeclampsiaRisk: 59, pretermRisk: 47),
          DigitalTwinTrajectoryPoint(hoursAhead: 24, preeclampsiaRisk: 62, pretermRisk: 50),
          DigitalTwinTrajectoryPoint(hoursAhead: 36, preeclampsiaRisk: 65, pretermRisk: 53),
          DigitalTwinTrajectoryPoint(hoursAhead: 48, preeclampsiaRisk: 68, pretermRisk: 55),
          DigitalTwinTrajectoryPoint(hoursAhead: 60, preeclampsiaRisk: 70, pretermRisk: 57),
          DigitalTwinTrajectoryPoint(hoursAhead: 72, preeclampsiaRisk: 71, pretermRisk: 59),
        ],
      ),
      'pat-deepa': DigitalTwinForecast(
        id: 'dtf-dep-01',
        patientId: 'pat-deepa',
        computedAt: _baseNow.subtract(const Duration(minutes: 8)),
        preeclampsiaRisk72h: 39.0,
        pretermRisk72h: 79.0,
        personalBpBaselineSystolic: 114.0,
        personalBpBaselineDiastolic: 74.0,
        bpDriftDelta: 16.0,
        activeModalityCount: 5,
        totalModalityCount: 6,
        contributingFactors: const [
          'EPDS Emergency Lock (19/30, Q10 > 0) elevating neuroendocrine stress',
          'Week 37 irregular uterine tightening reported via voice triage',
          '+16 mmHg systolic drift from 114/74 baseline',
        ],
        trajectoryPoints: const [
          DigitalTwinTrajectoryPoint(hoursAhead: 0, preeclampsiaRisk: 28, pretermRisk: 58),
          DigitalTwinTrajectoryPoint(hoursAhead: 12, preeclampsiaRisk: 31, pretermRisk: 63),
          DigitalTwinTrajectoryPoint(hoursAhead: 24, preeclampsiaRisk: 33, pretermRisk: 67),
          DigitalTwinTrajectoryPoint(hoursAhead: 36, preeclampsiaRisk: 35, pretermRisk: 71),
          DigitalTwinTrajectoryPoint(hoursAhead: 48, preeclampsiaRisk: 37, pretermRisk: 74),
          DigitalTwinTrajectoryPoint(hoursAhead: 60, preeclampsiaRisk: 38, pretermRisk: 77),
          DigitalTwinTrajectoryPoint(hoursAhead: 72, preeclampsiaRisk: 39, pretermRisk: 79),
        ],
      ),
      'pat-sujata': DigitalTwinForecast(
        id: 'dtf-suj-01',
        patientId: 'pat-sujata',
        computedAt: _baseNow.subtract(const Duration(hours: 2)),
        preeclampsiaRisk72h: 14.0,
        pretermRisk72h: 11.0,
        personalBpBaselineSystolic: 114.0,
        personalBpBaselineDiastolic: 72.0,
        bpDriftDelta: 4.0,
        activeModalityCount: 4,
        totalModalityCount: 6,
        contributingFactors: const [
          'All vitals within personal 7-day rolling baseline',
        ],
        trajectoryPoints: const [
          DigitalTwinTrajectoryPoint(hoursAhead: 0, preeclampsiaRisk: 11, pretermRisk: 9),
          DigitalTwinTrajectoryPoint(hoursAhead: 24, preeclampsiaRisk: 12, pretermRisk: 10),
          DigitalTwinTrajectoryPoint(hoursAhead: 48, preeclampsiaRisk: 13, pretermRisk: 10),
          DigitalTwinTrajectoryPoint(hoursAhead: 72, preeclampsiaRisk: 14, pretermRisk: 11),
        ],
      ),
    };
  }

  static Map<String, List<VoiceTriageResult>> voiceTriageLogsByPatient() {
    return {
      'pat-kavitha': [
        VoiceTriageResult(
          id: 'vt-kav-1',
          patientId: 'pat-kavitha',
          recordedByUserId: 'pat-kavitha',
          transcript:
              'ತಲೆನೋವು ತುಂಬಾ ಇದೆ, ಕಣ್ಣು ಮಂಜಾಗುತ್ತಿದೆ ಮತ್ತು ಕಾಲು ಊದಿಕೊಂಡಿದೆ.',
          detectedLanguage: 'kn',
          extractedSymptoms: const {
            'headache': 'severe_frontal',
            'visual_disturbance': 'blur_scotoma',
            'edema': 'lower_limb_swelling',
          },
          urgencyLevel: RiskSeverity.critical,
          triggeredSos: true,
          recordedAt: _baseNow.subtract(const Duration(minutes: 6)),
        ),
      ],
      'pat-lakshmi': [
        VoiceTriageResult(
          id: 'vt-lak-1',
          patientId: 'pat-lakshmi',
          recordedByUserId: 'asha-rekha',
          transcript: 'सांस लेने में तकलीफ हो रही है और दिल बहुत तेज धड़क रहा है।',
          detectedLanguage: 'hi',
          extractedSymptoms: const {
            'dyspnea': 'shortness_of_breath',
            'palpitations': 'rapid_heart_rate',
          },
          urgencyLevel: RiskSeverity.high,
          triggeredSos: false,
          recordedAt: _baseNow.subtract(const Duration(minutes: 18)),
        ),
      ],
      'pat-deepa': [
        VoiceTriageResult(
          id: 'vt-dep-1',
          patientId: 'pat-deepa',
          recordedByUserId: 'pat-deepa',
          transcript: 'Feeling very overwhelmed and having tight lower belly cramps since morning.',
          detectedLanguage: 'en',
          extractedSymptoms: const {
            'emotional_distress': 'severe_anxiety',
            'uterine_contractions': 'irregular_tightening',
          },
          urgencyLevel: RiskSeverity.critical,
          triggeredSos: true,
          recordedAt: _baseNow.subtract(const Duration(minutes: 11)),
        ),
      ],
      'pat-rashmi': [
        VoiceTriageResult(
          id: 'vt-ras-1',
          patientId: 'pat-rashmi',
          recordedByUserId: 'asha-sumathi',
          transcript: 'ಕುತ್ತಿಗೆಯ ಹಿಂಭಾಗದಲ್ಲಿ ಸ್ವಲ್ಪ ತಲೆನೋವು ಮತ್ತು ಪಾದಗಳಲ್ಲಿ ಊತ ಇದೆ.',
          detectedLanguage: 'kn',
          extractedSymptoms: const {
            'headache': 'base_of_neck',
            'edema': 'mild_ankle_pitting',
          },
          urgencyLevel: RiskSeverity.moderate,
          triggeredSos: false,
          recordedAt: _baseNow.subtract(const Duration(hours: 2)),
        ),
      ],
    };
  }

  static Map<String, List<HrAnomalyAlert>> hrAnomalyAlertsByPatient() {
    return {
      'pat-kavitha': [
        HrAnomalyAlert(
          id: 'hra-kav-1',
          patientId: 'pat-kavitha',
          heartRateBpm: 114,
          baselineHrBpm: 78,
          zScore: 2.9,
          anomalyType: 'SUSTAINED_TACHYCARDIA',
          severity: RiskSeverity.high,
          summary: 'Teammate-1 HR Agent: 114 BPM (+36 above 78 BPM resting baseline, Z=+2.9)',
          recordedAt: _baseNow.subtract(const Duration(minutes: 4)),
        ),
      ],
      'pat-lakshmi': [
        HrAnomalyAlert(
          id: 'hra-lak-1',
          patientId: 'pat-lakshmi',
          heartRateBpm: 124,
          baselineHrBpm: 80,
          zScore: 3.4,
          anomalyType: 'HR_SPIKE_HYPOXIA_COUPLED',
          severity: RiskSeverity.critical,
          summary: 'Teammate-1 HR Agent: 124 BPM (+44 above 80 BPM baseline, Z=+3.4)',
          recordedAt: _baseNow.subtract(const Duration(minutes: 15)),
        ),
      ],
      'pat-deepa': [
        HrAnomalyAlert(
          id: 'hra-dep-1',
          patientId: 'pat-deepa',
          heartRateBpm: 108,
          baselineHrBpm: 76,
          zScore: 2.3,
          anomalyType: 'AUTONOMIC_STRESS_HR',
          severity: RiskSeverity.moderate,
          summary: 'Teammate-1 HR Agent: 108 BPM (+32 above 76 BPM baseline, Z=+2.3)',
          recordedAt: _baseNow.subtract(const Duration(minutes: 9)),
        ),
      ],
    };
  }

  static List<AnemiaScreeningResult> anemiaScreenings() {
    return [
      AnemiaScreeningResult(
        id: 'anm-lak-01',
        patientId: 'pat-lakshmi',
        recordedByUserId: 'asha-rekha',
        scannedAt: _baseNow.subtract(const Duration(minutes: 12)),
        captureSite: AnemiaCaptureSite.conjunctiva,
        estimatedHbGdl: 6.4,
        anemiaTier: AnemiaTier.severe,
        confidenceScore: 0.93,
        whiteBalanceCalibrated: true,
        needsIronSucroseReferral: true,
      ),
      AnemiaScreeningResult(
        id: 'anm-ras-02',
        patientId: 'pat-rashmi',
        recordedByUserId: 'asha-sumathi',
        scannedAt: _baseNow.subtract(const Duration(minutes: 38)),
        captureSite: AnemiaCaptureSite.nailbed,
        estimatedHbGdl: 8.9,
        anemiaTier: AnemiaTier.moderate,
        confidenceScore: 0.88,
        whiteBalanceCalibrated: true,
        needsIronSucroseReferral: true,
      ),
      AnemiaScreeningResult(
        id: 'anm-dep-03',
        patientId: 'pat-deepa',
        recordedByUserId: 'asha-meena',
        scannedAt: _baseNow.subtract(const Duration(hours: 2)),
        captureSite: AnemiaCaptureSite.conjunctiva,
        estimatedHbGdl: 9.5,
        anemiaTier: AnemiaTier.moderate,
        confidenceScore: 0.84,
        whiteBalanceCalibrated: false,
        needsIronSucroseReferral: false,
      ),
      AnemiaScreeningResult(
        id: 'anm-kav-04',
        patientId: 'pat-kavitha',
        recordedByUserId: 'asha-shobha',
        scannedAt: _baseNow.subtract(const Duration(hours: 4)),
        captureSite: AnemiaCaptureSite.conjunctiva,
        estimatedHbGdl: 10.4,
        anemiaTier: AnemiaTier.mild,
        confidenceScore: 0.91,
        whiteBalanceCalibrated: true,
        needsIronSucroseReferral: false,
      ),
      AnemiaScreeningResult(
        id: 'anm-suj-05',
        patientId: 'pat-sujata',
        recordedByUserId: 'asha-shobha',
        scannedAt: _baseNow.subtract(const Duration(hours: 6)),
        captureSite: AnemiaCaptureSite.nailbed,
        estimatedHbGdl: 11.9,
        anemiaTier: AnemiaTier.normal,
        confidenceScore: 0.90,
        whiteBalanceCalibrated: true,
        needsIronSucroseReferral: false,
      ),
    ];
  }

  /// Generates a realistic 600-sample (20s @ 30Hz) red-channel PPG waveform
  /// with systolic peak + dicrotic notch morphology.
  static List<double> _generatePpgWaveform({
    required double bpm,
    double noiseAmp = 0.03,
    int sampleCount = 600,
  }) {
    final samplesPerBeat = (30.0 * 60.0) / bpm;
    return List<double>.generate(sampleCount, (i) {
      final phase = (i % samplesPerBeat) / samplesPerBeat; // 0..1 within cardiac cycle
      final systolic = math.exp(-math.pow((phase - 0.18) / 0.08, 2));
      final dicrotic = 0.42 * math.exp(-math.pow((phase - 0.44) / 0.09, 2));
      final baselineWave = 0.05 * math.sin(2 * math.pi * i / 120.0);
      final jitter = noiseAmp * math.sin(i * 1.73);
      return 0.15 + systolic + dicrotic + baselineWave + jitter;
    });
  }

  static Map<String, List<CameraPpgReading>> cameraPpgReadingsByPatient() {
    return {
      'pat-kavitha': [
        CameraPpgReading(
          id: 'ppg-kav-01',
          patientId: 'pat-kavitha',
          recordedByUserId: 'pat-kavitha',
          recordedAt: _baseNow.subtract(const Duration(minutes: 5)),
          heartRateBpm: 112.0,
          hrvRmssdMs: 18.4,
          estimatedSpo2: 94.2,
          estimatedSystolicBp: 162.0,
          estimatedDiastolicBp: 104.0,
          signalQualityIndex: 0.91,
          waveformSamples: _generatePpgWaveform(bpm: 112.0, noiseAmp: 0.025),
        ),
      ],
      'pat-lakshmi': [
        CameraPpgReading(
          id: 'ppg-lak-01',
          patientId: 'pat-lakshmi',
          recordedByUserId: 'asha-rekha',
          recordedAt: _baseNow.subtract(const Duration(minutes: 15)),
          heartRateBpm: 122.0,
          hrvRmssdMs: 14.8,
          estimatedSpo2: 91.8,
          estimatedSystolicBp: 145.0,
          estimatedDiastolicBp: 92.0,
          signalQualityIndex: 0.87,
          waveformSamples: _generatePpgWaveform(bpm: 122.0, noiseAmp: 0.03),
        ),
      ],
      'pat-rashmi': [
        CameraPpgReading(
          id: 'ppg-ras-01',
          patientId: 'pat-rashmi',
          recordedByUserId: 'asha-sumathi',
          recordedAt: _baseNow.subtract(const Duration(minutes: 40)),
          heartRateBpm: 92.0,
          hrvRmssdMs: 28.5,
          estimatedSpo2: 97.4,
          estimatedSystolicBp: 126.0,
          estimatedDiastolicBp: 82.0,
          signalQualityIndex: 0.64,
          waveformSamples: _generatePpgWaveform(bpm: 92.0, noiseAmp: 0.08),
        ),
      ],
      'pat-deepa': [
        CameraPpgReading(
          id: 'ppg-dep-01',
          patientId: 'pat-deepa',
          recordedByUserId: 'pat-deepa',
          recordedAt: _baseNow.subtract(const Duration(minutes: 20)),
          heartRateBpm: 106.0,
          hrvRmssdMs: 21.0,
          estimatedSpo2: 96.8,
          estimatedSystolicBp: 130.0,
          estimatedDiastolicBp: 84.0,
          signalQualityIndex: 0.89,
          waveformSamples: _generatePpgWaveform(bpm: 106.0, noiseAmp: 0.025),
        ),
      ],
    };
  }

  static Map<String, List<DopplerNstResult>> dopplerNstStripsByPatient() {
    // 20-minute strip sampled every 30 seconds -> 40 points (0..20 min)
    final lateDecelTrace = List<double>.generate(40, (i) {
      final baseline = 136.0 + 2.0 * math.sin(i * 0.7);
      // Late decelerations around minutes 5, 11, and 16
      final decel1 = -34.0 * math.exp(-math.pow((i - 10) / 1.8, 2));
      final decel2 = -38.0 * math.exp(-math.pow((i - 22) / 1.8, 2));
      final decel3 = -32.0 * math.exp(-math.pow((i - 32) / 1.8, 2));
      return (baseline + decel1 + decel2 + decel3).clamp(80.0, 190.0);
    });

    final reactiveTrace = List<double>.generate(40, (i) {
      final baseline = 142.0 + 5.5 * math.sin(i * 0.9);
      final accel1 = 18.0 * math.exp(-math.pow((i - 8) / 1.6, 2));
      final accel2 = 20.0 * math.exp(-math.pow((i - 19) / 1.6, 2));
      final accel3 = 17.0 * math.exp(-math.pow((i - 31) / 1.6, 2));
      return (baseline + accel1 + accel2 + accel3).clamp(90.0, 190.0);
    });

    final nonReactiveTrace = List<double>.generate(40, (i) {
      final baseline = 156.0 + 2.2 * math.sin(i * 0.8);
      final mildDip = -16.0 * math.exp(-math.pow((i - 26) / 1.5, 2));
      return (baseline + mildDip).clamp(90.0, 190.0);
    });

    return {
      'pat-kavitha': [
        DopplerNstResult(
          id: 'nst-kav-01',
          patientId: 'pat-kavitha',
          recordedByUserId: 'asha-shobha',
          recordedAt: _baseNow.subtract(const Duration(minutes: 4)),
          baselineFhrBpm: 136.0,
          shortTermVariabilityMs: 3.4,
          accelerationsCount: 0,
          decelerationsCount: 3,
          nstClassification: NstClassification.decelerationAlert,
          fhrTraceBpm: lateDecelTrace,
          isSimulatedSource: true,
        ),
      ],
      'pat-deepa': [
        DopplerNstResult(
          id: 'nst-dep-01',
          patientId: 'pat-deepa',
          recordedByUserId: 'asha-meena',
          recordedAt: _baseNow.subtract(const Duration(minutes: 14)),
          baselineFhrBpm: 142.0,
          shortTermVariabilityMs: 11.2,
          accelerationsCount: 3,
          decelerationsCount: 0,
          nstClassification: NstClassification.reactive,
          fhrTraceBpm: reactiveTrace,
          isSimulatedSource: true,
        ),
      ],
      'pat-lakshmi': [
        DopplerNstResult(
          id: 'nst-lak-01',
          patientId: 'pat-lakshmi',
          recordedByUserId: 'asha-rekha',
          recordedAt: _baseNow.subtract(const Duration(minutes: 22)),
          baselineFhrBpm: 156.0,
          shortTermVariabilityMs: 4.5,
          accelerationsCount: 0,
          decelerationsCount: 1,
          nstClassification: NstClassification.nonReactive,
          fhrTraceBpm: nonReactiveTrace,
          isSimulatedSource: false,
        ),
      ],
    };
  }

  static Map<String, List<FetalKickContractionLog>> kickContractionLogsByPatient() {
    return {
      'pat-deepa': [
        FetalKickContractionLog(
          id: 'kcl-dep-01',
          patientId: 'pat-deepa',
          recordedByUserId: 'pat-deepa',
          sessionStart: _baseNow.subtract(const Duration(minutes: 62)),
          durationMinutes: 60,
          fetalKickCount: 8,
          contractionCount: 15,
          avgContractionIntervalSec: 240, // 4-minute intervals
          avgContractionDurationSec: 55,
          laborStageInference: LaborStageInference.activeLabor,
          reducedMovementAlert: false,
        ),
      ],
      'pat-kavitha': [
        FetalKickContractionLog(
          id: 'kcl-kav-01',
          patientId: 'pat-kavitha',
          recordedByUserId: 'asha-shobha',
          sessionStart: _baseNow.subtract(const Duration(minutes: 65)),
          durationMinutes: 60,
          fetalKickCount: 3,
          contractionCount: 4,
          avgContractionIntervalSec: 720,
          avgContractionDurationSec: 38,
          laborStageInference: LaborStageInference.prodromal,
          reducedMovementAlert: true,
        ),
      ],
      'pat-rashmi': [
        FetalKickContractionLog(
          id: 'kcl-ras-01',
          patientId: 'pat-rashmi',
          recordedByUserId: 'pat-rashmi',
          sessionStart: _baseNow.subtract(const Duration(hours: 2)),
          durationMinutes: 60,
          fetalKickCount: 11,
          contractionCount: 2,
          avgContractionIntervalSec: 1500,
          avgContractionDurationSec: 25,
          laborStageInference: LaborStageInference.braxtonHicks,
          reducedMovementAlert: false,
        ),
      ],
    };
  }

  static Map<String, List<PphShockAssessment>> pphShockAssessmentsByPatient() {
    return {
      'pat-deepa': [
        PphShockAssessment(
          id: 'pph-dep-01',
          patientId: 'pat-deepa',
          recordedByUserId: 'asha-meena',
          assessedAt: _baseNow.subtract(const Duration(minutes: 4)),
          heartRateBpm: 128.0,
          systolicBp: 114.0,
          shockIndex: 1.12,
          ppgPerfusionIndex: 0.42,
          dicroticNotchPresent: false,
          compensatoryReserveScore: 28.0,
          riskTier: PphRiskTier.preCrashWarning,
          estimatedMinutesToDecompensation: 30,
        ),
      ],
      'pat-kavitha': [
        PphShockAssessment(
          id: 'pph-kav-01',
          patientId: 'pat-kavitha',
          recordedByUserId: 'asha-shobha',
          assessedAt: _baseNow.subtract(const Duration(minutes: 12)),
          heartRateBpm: 114.0,
          systolicBp: 164.0,
          shockIndex: 0.70,
          ppgPerfusionIndex: 0.88,
          dicroticNotchPresent: true,
          compensatoryReserveScore: 54.0,
          riskTier: PphRiskTier.earlyVasoconstriction,
          estimatedMinutesToDecompensation: 95,
        ),
      ],
      'pat-sujata': [
        PphShockAssessment(
          id: 'pph-suj-01',
          patientId: 'pat-sujata',
          recordedByUserId: 'asha-shobha',
          assessedAt: _baseNow.subtract(const Duration(hours: 1)),
          heartRateBpm: 78.0,
          systolicBp: 118.0,
          shockIndex: 0.66,
          ppgPerfusionIndex: 2.15,
          dicroticNotchPresent: true,
          compensatoryReserveScore: 88.0,
          riskTier: PphRiskTier.stable,
          estimatedMinutesToDecompensation: 240,
        ),
      ],
    };
  }

  static Map<String, List<CufflessPttReading>> cufflessPttLogsByPatient() {
    List<CufflessPttReading> buildPttSeries({
      required String patientId,
      required List<double> pttMs,
      required List<double> sbp,
      required List<double> dbp,
      required List<double> stiffness,
    }) {
      return List.generate(pttMs.length, (i) {
        return CufflessPttReading(
          id: 'ptt-$patientId-$i',
          patientId: patientId,
          recordedAt: _baseNow.subtract(Duration(minutes: (pttMs.length - 1 - i) * 15)),
          pttMilliseconds: pttMs[i],
          pulseWaveVelocityMs: 1200.0 / pttMs[i],
          estimatedSystolicBp: sbp[i],
          estimatedDiastolicBp: dbp[i],
          arterialStiffnessIndex: stiffness[i],
          calibrationSource: i == 0 ? 'oscillometric_cuff' : 'ptt_continuous',
        );
      });
    }

    return {
      'pat-kavitha': buildPttSeries(
        patientId: 'pat-kavitha',
        pttMs: [236, 224, 210, 196, 182, 168, 158, 152],
        sbp: [126, 132, 138, 145, 151, 157, 161, 164],
        dbp: [80, 84, 88, 92, 96, 100, 105, 108],
        stiffness: [1.05, 1.14, 1.24, 1.38, 1.52, 1.65, 1.72, 1.78],
      ),
      'pat-deepa': buildPttSeries(
        patientId: 'pat-deepa',
        pttMs: [228, 226, 222, 218, 212, 206, 200, 194],
        sbp: [120, 121, 122, 124, 126, 128, 129, 130],
        dbp: [76, 77, 78, 79, 80, 81, 82, 84],
        stiffness: [0.98, 1.00, 1.03, 1.06, 1.10, 1.14, 1.18, 1.22],
      ),
      'pat-lakshmi': buildPttSeries(
        patientId: 'pat-lakshmi',
        pttMs: [230, 220, 212, 204, 195, 188, 182, 176],
        sbp: [122, 126, 130, 134, 138, 141, 144, 146],
        dbp: [78, 80, 82, 85, 88, 90, 92, 94],
        stiffness: [1.02, 1.09, 1.16, 1.24, 1.32, 1.39, 1.45, 1.51],
      ),
    };
  }

  static Map<String, List<BloodLossGravimetricLog>> bloodLossLogsByPatient() {
    return {
      'pat-deepa': [
        BloodLossGravimetricLog(
          id: 'bl-dep-1',
          patientId: 'pat-deepa',
          recordedByUserId: 'asha-meena',
          capturedAt: _baseNow.subtract(const Duration(hours: 6)),
          estimatedVolumeMl: 180,
          cumulative24hMl: 180,
          lochiaStage: LochiaStage.rubra,
          referenceCalibrated: true,
          pphAlertTriggered: false,
        ),
        BloodLossGravimetricLog(
          id: 'bl-dep-2',
          patientId: 'pat-deepa',
          recordedByUserId: 'asha-meena',
          capturedAt: _baseNow.subtract(const Duration(hours: 4)),
          estimatedVolumeMl: 160,
          cumulative24hMl: 340,
          lochiaStage: LochiaStage.rubra,
          referenceCalibrated: true,
          pphAlertTriggered: false,
        ),
        BloodLossGravimetricLog(
          id: 'bl-dep-3',
          patientId: 'pat-deepa',
          recordedByUserId: 'asha-meena',
          capturedAt: _baseNow.subtract(const Duration(hours: 2)),
          estimatedVolumeMl: 145,
          cumulative24hMl: 485,
          lochiaStage: LochiaStage.hemorrhagic,
          referenceCalibrated: true,
          pphAlertTriggered: false,
        ),
        BloodLossGravimetricLog(
          id: 'bl-dep-4',
          patientId: 'pat-deepa',
          recordedByUserId: 'asha-meena',
          capturedAt: _baseNow.subtract(const Duration(minutes: 10)),
          estimatedVolumeMl: 135,
          cumulative24hMl: 620,
          lochiaStage: LochiaStage.hemorrhagic,
          referenceCalibrated: true,
          pphAlertTriggered: true,
        ),
      ],
      'pat-kavitha': [
        BloodLossGravimetricLog(
          id: 'bl-kav-1',
          patientId: 'pat-kavitha',
          recordedByUserId: 'asha-shobha',
          capturedAt: _baseNow.subtract(const Duration(hours: 5)),
          estimatedVolumeMl: 150,
          cumulative24hMl: 150,
          lochiaStage: LochiaStage.rubra,
          referenceCalibrated: true,
          pphAlertTriggered: false,
        ),
        BloodLossGravimetricLog(
          id: 'bl-kav-2',
          patientId: 'pat-kavitha',
          recordedByUserId: 'asha-shobha',
          capturedAt: _baseNow.subtract(const Duration(hours: 1)),
          estimatedVolumeMl: 160,
          cumulative24hMl: 310,
          lochiaStage: LochiaStage.rubra,
          referenceCalibrated: true,
          pphAlertTriggered: false,
        ),
      ],
    };
  }

  static Map<String, List<PostnatalVisionScreening>>
      postnatalVisionScreeningsByPatient() {
    return {
      'pat-deepa': [
        PostnatalVisionScreening(
          id: 'pvs-dep-bili',
          patientId: 'pat-deepa',
          recordedByUserId: 'asha-meena',
          scannedAt: _baseNow.subtract(const Duration(minutes: 18)),
          screeningType: PostnatalScreeningType.neonatalJaundice,
          bilirubinMgDl: 16.8,
          jaundiceZone: JaundiceZone.palmsSolesCritical,
          confidenceScore: 0.92,
          urgentReferralRequired: true,
        ),
        PostnatalVisionScreening(
          id: 'pvs-dep-wound',
          patientId: 'pat-deepa',
          recordedByUserId: 'asha-meena',
          scannedAt: _baseNow.subtract(const Duration(minutes: 16)),
          screeningType: PostnatalScreeningType.csectionIncision,
          woundStatus: WoundStatus.mildErythema,
          confidenceScore: 0.89,
          urgentReferralRequired: false,
        ),
      ],
      'pat-kavitha': [
        PostnatalVisionScreening(
          id: 'pvs-kav-bili',
          patientId: 'pat-kavitha',
          recordedByUserId: 'asha-shobha',
          scannedAt: _baseNow.subtract(const Duration(hours: 2)),
          screeningType: PostnatalScreeningType.neonatalJaundice,
          bilirubinMgDl: 9.4,
          jaundiceZone: JaundiceZone.faceChest,
          confidenceScore: 0.90,
          urgentReferralRequired: false,
        ),
        PostnatalVisionScreening(
          id: 'pvs-kav-wound',
          patientId: 'pat-kavitha',
          recordedByUserId: 'asha-shobha',
          scannedAt: _baseNow.subtract(const Duration(hours: 2)),
          screeningType: PostnatalScreeningType.csectionIncision,
          woundStatus: WoundStatus.cleanHealing,
          confidenceScore: 0.94,
          urgentReferralRequired: false,
        ),
      ],
    };
  }

  static List<FacilityReadinessSnapshot> chiguruFacilities() {
    return [
      FacilityReadinessSnapshot(
        facilityId: 'fac-thirthahalli-phc',
        facilityName: 'Thirthahalli PHC',
        taluk: 'Thirthahalli',
        facilityTier: FacilityTier.phc,
        availableDeliveryBeds: 3,
        availableNicuWarmers: 0,
        oNegativeUnits: 0,
        mgso4VialsReady: 6,
        bloodBankActive: false,
        updatedAt: _baseNow.subtract(const Duration(minutes: 5)),
      ),
      FacilityReadinessSnapshot(
        facilityId: 'fac-sagara-fru',
        facilityName: 'Sagara FRU-CHC',
        taluk: 'Sagara',
        facilityTier: FacilityTier.chcFirstReferral,
        availableDeliveryBeds: 6,
        availableNicuWarmers: 2,
        oNegativeUnits: 4,
        mgso4VialsReady: 14,
        bloodBankActive: true,
        updatedAt: _baseNow.subtract(const Duration(minutes: 3)),
      ),
      FacilityReadinessSnapshot(
        facilityId: 'fac-mcgann-tertiary',
        facilityName: 'McGann District Tertiary Hospital & NICU',
        taluk: 'Shivamogga',
        facilityTier: FacilityTier.districtTertiaryNicu,
        availableDeliveryBeds: 14,
        availableNicuWarmers: 8,
        oNegativeUnits: 18,
        mgso4VialsReady: 30,
        bloodBankActive: true,
        updatedAt: _baseNow.subtract(const Duration(minutes: 2)),
      ),
      FacilityReadinessSnapshot(
        facilityId: 'fac-sringeri-phc',
        facilityName: 'Sringeri PHC',
        taluk: 'Sringeri',
        facilityTier: FacilityTier.phc,
        availableDeliveryBeds: 2,
        availableNicuWarmers: 0,
        oNegativeUnits: 0,
        mgso4VialsReady: 4,
        bloodBankActive: false,
        updatedAt: _baseNow.subtract(const Duration(minutes: 8)),
      ),
    ];
  }

  static Map<String, ({MonsoonHazardLevel hazard, int baseEtaMin, String routeNote})>
      chiguruRouteHazards() {
    return {
      'Sringeri PHC': (
        hazard: MonsoonHazardLevel.bridgeSubmerged,
        baseEtaMin: 42,
        routeNote:
            'Tunga river low-level bridge submerged; reroute via Balehonnur-Koppa high bridge (+45m detour).',
      ),
      'Thirthahalli PHC': (
        hazard: MonsoonHazardLevel.heavyRainSlip,
        baseEtaMin: 35,
        routeNote:
            'Agumbe ghat heavy monsoon rain & fog advisory; 108 4WD ALS unit assigned.',
      ),
      'Sagara FRU-CHC': (
        hazard: MonsoonHazardLevel.landslideDetour,
        baseEtaMin: 28,
        routeNote:
            'Jog-Sagara culvert landslide clearance; alternate Anandapura bypass (+30m).',
      ),
      'Hosanagara PHC': (
        hazard: MonsoonHazardLevel.clear,
        baseEtaMin: 24,
        routeNote: 'Sharavathi backwater road clear; direct FRU transfer open.',
      ),
    };
  }

  static Map<String, List<MetabolicGlycemicLog>> metabolicLogsByPatient() {
    return {
      'pat-lakshmi': [
        MetabolicGlycemicLog(
          id: 'met-lak-1',
          patientId: 'pat-lakshmi',
          recordedByUserId: 'asha-rekha',
          recordedAt: _baseNow.subtract(const Duration(days: 9)),
          fastingGlucoseMgDl: 92,
          postprandial1hMgDl: 148,
          postprandial2hMgDl: 128,
          ogtt75gFlag: false,
          tshMiuL: 3.1,
          gdmRiskTier: GdmRiskTier.borderlineDietControl,
          dietaryAdherenceScore: 74,
        ),
        MetabolicGlycemicLog(
          id: 'met-lak-2',
          patientId: 'pat-lakshmi',
          recordedByUserId: 'asha-rekha',
          recordedAt: _baseNow.subtract(const Duration(days: 6)),
          fastingGlucoseMgDl: 97,
          postprandial1hMgDl: 162,
          postprandial2hMgDl: 144,
          ogtt75gFlag: true,
          tshMiuL: 3.4,
          gdmRiskTier: GdmRiskTier.borderlineDietControl,
          dietaryAdherenceScore: 68,
        ),
        MetabolicGlycemicLog(
          id: 'met-lak-3',
          patientId: 'pat-lakshmi',
          recordedByUserId: 'asha-rekha',
          recordedAt: _baseNow.subtract(const Duration(days: 3)),
          fastingGlucoseMgDl: 101,
          postprandial1hMgDl: 176,
          postprandial2hMgDl: 158,
          ogtt75gFlag: true,
          tshMiuL: 3.7,
          gdmRiskTier: GdmRiskTier.gdmInsulinReview,
          dietaryAdherenceScore: 64,
        ),
        MetabolicGlycemicLog(
          id: 'met-lak-4',
          patientId: 'pat-lakshmi',
          recordedByUserId: 'asha-rekha',
          recordedAt: _baseNow.subtract(const Duration(hours: 3)),
          fastingGlucoseMgDl: 104,
          postprandial1hMgDl: 188,
          postprandial2hMgDl: 168,
          ogtt75gFlag: true,
          tshMiuL: 3.9,
          gdmRiskTier: GdmRiskTier.gdmInsulinReview,
          dietaryAdherenceScore: 62,
        ),
      ],
      'pat-kavitha': [
        MetabolicGlycemicLog(
          id: 'met-kav-1',
          patientId: 'pat-kavitha',
          recordedByUserId: 'asha-shobha',
          recordedAt: _baseNow.subtract(const Duration(days: 4)),
          fastingGlucoseMgDl: 91,
          postprandial1hMgDl: 144,
          postprandial2hMgDl: 124,
          ogtt75gFlag: false,
          tshMiuL: 2.6,
          gdmRiskTier: GdmRiskTier.borderlineDietControl,
          dietaryAdherenceScore: 80,
        ),
        MetabolicGlycemicLog(
          id: 'met-kav-2',
          patientId: 'pat-kavitha',
          recordedByUserId: 'asha-shobha',
          recordedAt: _baseNow.subtract(const Duration(hours: 5)),
          fastingGlucoseMgDl: 96,
          postprandial1hMgDl: 152,
          postprandial2hMgDl: 134,
          ogtt75gFlag: false,
          tshMiuL: 2.8,
          gdmRiskTier: GdmRiskTier.borderlineDietControl,
          dietaryAdherenceScore: 78,
        ),
      ],
      'pat-sujata': [
        MetabolicGlycemicLog(
          id: 'met-suj-1',
          patientId: 'pat-sujata',
          recordedByUserId: 'asha-shobha',
          recordedAt: _baseNow.subtract(const Duration(days: 2)),
          fastingGlucoseMgDl: 84,
          postprandial1hMgDl: 126,
          postprandial2hMgDl: 108,
          ogtt75gFlag: false,
          tshMiuL: 1.9,
          gdmRiskTier: GdmRiskTier.normal,
          dietaryAdherenceScore: 92,
        ),
      ],
    };
  }

  static List<AshaFieldVisitLog> ashaFieldVisits() {
    return [
      AshaFieldVisitLog(
        id: 'afv-01',
        ashaWorkerId: 'asha-shobha',
        ashaWorkerName: 'Shobha Naik (ASHA)',
        patientId: 'pat-kavitha',
        patientName: 'Kavitha Hegde',
        village: 'Agumbe Guddekoppa (Thirthahalli)',
        visitedAt: _baseNow.subtract(const Duration(minutes: 9)),
        syncTransport: AshaSyncTransport.medmeshBleHop,
        completedScreenings: const [
          'BP & SpO₂ Check',
          'Visual Aura / Scotoma',
          'Doppler NST Strip',
        ],
        doctorInstructionAcked: true,
        notes: 'Relayed via 3-hop MedMesh BLE during Agumbe monsoon tower outage.',
      ),
      AshaFieldVisitLog(
        id: 'afv-02',
        ashaWorkerId: 'asha-meena',
        ashaWorkerName: 'Meena Poojary (ASHA)',
        patientId: 'pat-deepa',
        patientName: 'Deepa Kulal',
        village: 'Kigga Hamlet (Sringeri)',
        visitedAt: _baseNow.subtract(const Duration(minutes: 22)),
        syncTransport: AshaSyncTransport.offlineQueueReplay,
        completedScreenings: const [
          'Gravimetric Blood Loss (620 mL)',
          'Neonatal Bilirubin Scan',
          'C-Section Wound Check',
        ],
        doctorInstructionAcked: false,
        notes: 'Queued offline in Kigga valley; replayed on reaching Sringeri PHC Wi-Fi.',
      ),
      AshaFieldVisitLog(
        id: 'afv-03',
        ashaWorkerId: 'asha-rekha',
        ashaWorkerName: 'Rekha Gowda (ASHA)',
        patientId: 'pat-lakshmi',
        patientName: 'Lakshmi Devadiga',
        village: 'Anandapura (Sagara)',
        visitedAt: _baseNow.subtract(const Duration(minutes: 45)),
        syncTransport: AshaSyncTransport.supabaseDirect,
        completedScreenings: const [
          '75g DIPSI OGTT & Fasting Glucose',
          'Conjunctiva Anemia (Hb 6.4)',
          'Camera-PPG Waveform',
        ],
        doctorInstructionAcked: true,
        notes: 'Synced directly over 4G; mother counseled on MNT diet & Iron Sucrose.',
      ),
      AshaFieldVisitLog(
        id: 'afv-04',
        ashaWorkerId: 'asha-sumathi',
        ashaWorkerName: 'Sumathi Bhat (ASHA)',
        patientId: 'pat-rashmi',
        patientName: 'Rashmi Achari',
        village: 'Ripponpet (Hosanagara)',
        visitedAt: _baseNow.subtract(const Duration(hours: 2)),
        syncTransport: AshaSyncTransport.medmeshBleHop,
        completedScreenings: const [
          'Edema & Baseline BP',
          'Kannada Voice Triage',
          'Rx OCR Scan',
        ],
        doctorInstructionAcked: true,
        notes: 'Flagged Ibuprofen 3rd-trimester Rx and +16 mmHg stealth BP drift.',
      ),
    ];
  }

  /// Phase 11B: Longitudinal multi-week Fetal & Womb Digital Twin timelines
  /// (including asymmetric IUGR / placental-insufficiency drift for Lakshmi
  /// and macrosomia-watch DIPSI GDM trajectory for Deepa).
  static Map<String, List<FetalWombTwinSnapshot>> fetalWombTwinSnapshotsByPatient() {
    FetalWombTwinSnapshot snap({
      required String id,
      required String patientId,
      required int weeksAgo,
      required int week,
      required double efw,
      required double pct,
      required double bpd,
      required double hc,
      required double ac,
      required double fl,
      required double fhr,
      required double perfusion,
      required double afi,
      FetalPresentation pres = FetalPresentation.cephalic,
      UterineToneState tone = UterineToneState.relaxed,
      double movement = 0.78,
      required String notes,
      bool projected = false,
    }) {
      return FetalWombTwinSnapshot(
        id: id,
        patientId: patientId,
        recordedAt: projected
            ? _baseNow.add(const Duration(hours: 72))
            : _baseNow.subtract(Duration(days: weeksAgo * 7)),
        gestationalWeeks: week,
        estimatedFetalWeightGrams: efw,
        growthPercentile: pct,
        biparietalDiameterMm: bpd,
        headCircumferenceMm: hc,
        abdominalCircumferenceMm: ac,
        femurLengthMm: fl,
        fetalHeartRateBpm: fhr,
        placentalPerfusionScore: perfusion,
        amnioticFluidIndexCm: afi,
        fetalPresentation: pres,
        uterineToneState: tone,
        movementActivityLevel: movement,
        clinicalStageNotes: notes,
        isProjectedForecast: projected,
      );
    }

    return {
      'pat-lakshmi': [
        snap(
          id: 'fwt-lak-12',
          patientId: 'pat-lakshmi',
          weeksAgo: 19,
          week: 12,
          efw: 58,
          pct: 48,
          bpd: 21,
          hc: 78,
          ac: 62,
          fl: 9,
          fhr: 156,
          perfusion: 0.90,
          afi: 11.5,
          pres: FetalPresentation.breech,
          notes: 'NT scan baseline normal; symmetric first-trimester growth.',
        ),
        snap(
          id: 'fwt-lak-20',
          patientId: 'pat-lakshmi',
          weeksAgo: 11,
          week: 20,
          efw: 325,
          pct: 44,
          bpd: 47,
          hc: 174,
          ac: 148,
          fl: 32,
          fhr: 148,
          perfusion: 0.84,
          afi: 12.2,
          pres: FetalPresentation.breech,
          notes: 'Anomaly scan clear; mild uterine artery resistance noted.',
        ),
        snap(
          id: 'fwt-lak-28',
          patientId: 'pat-lakshmi',
          weeksAgo: 3,
          week: 28,
          efw: 1020,
          pct: 22,
          bpd: 70,
          hc: 262,
          ac: 224,
          fl: 52,
          fhr: 142,
          perfusion: 0.66,
          afi: 9.8,
          notes: 'AC lagging HC: early asymmetric IUGR drift + placental resistance.',
        ),
        snap(
          id: 'fwt-lak-31',
          patientId: 'pat-lakshmi',
          weeksAgo: 0,
          week: 31,
          efw: 1320,
          pct: 9.5,
          bpd: 77,
          hc: 288,
          ac: 244,
          fl: 58,
          fhr: 134,
          perfusion: 0.52,
          afi: 7.4,
          tone: UterineToneState.braxtonHicks,
          movement: 0.56,
          notes: 'Asymmetric IUGR (<10th pct) with placental-insufficiency drift; Doppler NST & MgSO4 standby.',
        ),
        snap(
          id: 'fwt-lak-31-72h',
          patientId: 'pat-lakshmi',
          weeksAgo: 0,
          week: 32,
          efw: 1365,
          pct: 7.8,
          bpd: 78,
          hc: 291,
          ac: 247,
          fl: 59,
          fhr: 126,
          perfusion: 0.45,
          afi: 6.8,
          tone: UterineToneState.braxtonHicks,
          movement: 0.48,
          notes: '+72h Digital Twin Forecast: Further perfusion drop if BP not stabilized; NICU transfer advised.',
          projected: true,
        ),
      ],
      'pat-deepa': [
        snap(
          id: 'fwt-dep-12',
          patientId: 'pat-deepa',
          weeksAgo: 25,
          week: 12,
          efw: 62,
          pct: 55,
          bpd: 22,
          hc: 80,
          ac: 65,
          fl: 10,
          fhr: 158,
          perfusion: 0.92,
          afi: 12.0,
          notes: 'Baseline dating scan normal.',
        ),
        snap(
          id: 'fwt-dep-24',
          patientId: 'pat-deepa',
          weeksAgo: 13,
          week: 24,
          efw: 710,
          pct: 72,
          bpd: 61,
          hc: 226,
          ac: 204,
          fl: 44,
          fhr: 146,
          perfusion: 0.89,
          afi: 14.5,
          notes: 'DIPSI GDM borderline; abdominal circumference trending upper quartile.',
        ),
        snap(
          id: 'fwt-dep-32',
          patientId: 'pat-deepa',
          weeksAgo: 5,
          week: 32,
          efw: 2240,
          pct: 88,
          bpd: 83,
          hc: 304,
          ac: 298,
          fl: 63,
          fhr: 144,
          perfusion: 0.86,
          afi: 17.8,
          notes: 'Macrosomia watch (88th pct); mild polyhydramnios + MNT/insulin review.',
        ),
        snap(
          id: 'fwt-dep-37',
          patientId: 'pat-deepa',
          weeksAgo: 0,
          week: 37,
          efw: 3680,
          pct: 93.5,
          bpd: 92,
          hc: 332,
          ac: 352,
          fl: 72,
          fhr: 140,
          perfusion: 0.84,
          afi: 19.2,
          tone: UterineToneState.braxtonHicks,
          movement: 0.82,
          notes: 'Macrosomia-watch DIPSI GDM (>90th pct); plan delivery at CHC/District OBG.',
        ),
        snap(
          id: 'fwt-dep-37-72h',
          patientId: 'pat-deepa',
          weeksAgo: 0,
          week: 38,
          efw: 3810,
          pct: 94.8,
          bpd: 93,
          hc: 335,
          ac: 358,
          fl: 73,
          fhr: 138,
          perfusion: 0.83,
          afi: 19.6,
          tone: UterineToneState.activeContraction,
          movement: 0.80,
          notes: '+72h Forecast: Term macrosomia watch; shoulder dystocia preparedness advised.',
          projected: true,
        ),
      ],
      'pat-kavitha': [
        snap(
          id: 'fwt-kav-12',
          patientId: 'pat-kavitha',
          weeksAgo: 22,
          week: 12,
          efw: 56,
          pct: 50,
          bpd: 21,
          hc: 77,
          ac: 61,
          fl: 9,
          fhr: 154,
          perfusion: 0.91,
          afi: 11.8,
          notes: 'First trimester baseline normal.',
        ),
        snap(
          id: 'fwt-kav-24',
          patientId: 'pat-kavitha',
          weeksAgo: 10,
          week: 24,
          efw: 660,
          pct: 52,
          bpd: 60,
          hc: 222,
          ac: 195,
          fl: 43,
          fhr: 145,
          perfusion: 0.89,
          afi: 13.0,
          notes: 'Normal mid-trimester biometry.',
        ),
        snap(
          id: 'fwt-kav-34',
          patientId: 'pat-kavitha',
          weeksAgo: 0,
          week: 34,
          efw: 2280,
          pct: 48,
          bpd: 85,
          hc: 308,
          ac: 294,
          fl: 66,
          fhr: 142,
          perfusion: 0.83,
          afi: 12.6,
          notes: 'Appropriate for gestational age (48th pct); monitor mild BP drift.',
        ),
        snap(
          id: 'fwt-kav-34-72h',
          patientId: 'pat-kavitha',
          weeksAgo: 0,
          week: 35,
          efw: 2360,
          pct: 47,
          bpd: 86,
          hc: 311,
          ac: 298,
          fl: 67,
          fhr: 140,
          perfusion: 0.80,
          afi: 12.2,
          notes: '+72h Forecast: Stable cephalic growth.',
          projected: true,
        ),
      ],
      'pat-rashmi': [
        snap(
          id: 'fwt-ras-12',
          patientId: 'pat-rashmi',
          weeksAgo: 16,
          week: 12,
          efw: 55,
          pct: 46,
          bpd: 21,
          hc: 76,
          ac: 60,
          fl: 9,
          fhr: 155,
          perfusion: 0.90,
          afi: 11.4,
          notes: 'Normal dating scan.',
        ),
        snap(
          id: 'fwt-ras-22',
          patientId: 'pat-rashmi',
          weeksAgo: 6,
          week: 22,
          efw: 475,
          pct: 45,
          bpd: 54,
          hc: 201,
          ac: 174,
          fl: 38,
          fhr: 147,
          perfusion: 0.86,
          afi: 12.1,
          pres: FetalPresentation.breech,
          notes: 'Normal mid-trimester growth.',
        ),
        snap(
          id: 'fwt-ras-28',
          patientId: 'pat-rashmi',
          weeksAgo: 0,
          week: 28,
          efw: 1140,
          pct: 42,
          bpd: 71,
          hc: 264,
          ac: 238,
          fl: 53,
          fhr: 144,
          perfusion: 0.78,
          afi: 11.2,
          pres: FetalPresentation.transverse,
          notes: 'Transverse lie at 28w; monitor Ibuprofen cessation & stealth BP drift.',
        ),
        snap(
          id: 'fwt-ras-28-72h',
          patientId: 'pat-rashmi',
          weeksAgo: 0,
          week: 29,
          efw: 1215,
          pct: 41,
          bpd: 73,
          hc: 270,
          ac: 244,
          fl: 55,
          fhr: 143,
          perfusion: 0.76,
          afi: 11.0,
          pres: FetalPresentation.transverse,
          notes: '+72h Forecast: Stable interval growth; repeat Doppler in 1 week.',
          projected: true,
        ),
      ],
      'pat-sujata': [
        snap(
          id: 'fwt-suj-12',
          patientId: 'pat-sujata',
          weeksAgo: 10,
          week: 12,
          efw: 58,
          pct: 52,
          bpd: 21,
          hc: 78,
          ac: 62,
          fl: 9,
          fhr: 156,
          perfusion: 0.93,
          afi: 12.0,
          notes: 'Healthy first-trimester baseline.',
        ),
        snap(
          id: 'fwt-suj-22',
          patientId: 'pat-sujata',
          weeksAgo: 0,
          week: 22,
          efw: 495,
          pct: 54,
          bpd: 55,
          hc: 204,
          ac: 179,
          fl: 39,
          fhr: 146,
          perfusion: 0.92,
          afi: 13.1,
          notes: 'Normal 22-week anomaly scan & strong placental perfusion.',
        ),
        snap(
          id: 'fwt-suj-22-72h',
          patientId: 'pat-sujata',
          weeksAgo: 0,
          week: 23,
          efw: 540,
          pct: 54,
          bpd: 57,
          hc: 211,
          ac: 185,
          fl: 41,
          fhr: 145,
          perfusion: 0.92,
          afi: 13.2,
          notes: '+72h Forecast: Normal growth trajectory.',
          projected: true,
        ),
      ],
    };
  }
}
