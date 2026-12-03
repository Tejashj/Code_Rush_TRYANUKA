import 'package:chiguru_shared/chiguru_shared.dart';
import '../../features/cohort/models/cohort_patient_summary.dart';
import '../../features/digital_twin_inspector/models/hr_anomaly_alert.dart';
import '../../features/gateway/models/medmesh_gateway_models.dart';
import '../../features/triage/models/triage_alert_item.dart';

/// Deterministic Malnad PHC clinical fallback dataset used when Supabase/Firebase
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
}
