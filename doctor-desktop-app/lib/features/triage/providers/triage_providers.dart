import 'dart:async';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/data/demo_clinical_seed.dart';
import '../../../core/providers/service_providers.dart';
import '../../../core/services/alarm_chime_service.dart';
import '../../../core/services/firebase_desktop_bridge.dart';
import '../../../core/services/supabase_desktop_service.dart';
import '../models/triage_alert_item.dart';

class TriageStats {
  final int totalActive;
  final int p0Count;
  final int p1Count;
  final int p2Count;
  final int acknowledgedCount;
  final int unassignedCount;

  const TriageStats({
    required this.totalActive,
    required this.p0Count,
    required this.p1Count,
    required this.p2Count,
    required this.acknowledgedCount,
    required this.unassignedCount,
  });
}

class TriageAlertsNotifier extends StateNotifier<AsyncValue<List<TriageAlertItem>>> {
  final SupabaseDesktopService _supabase;
  final FirebaseDesktopBridge _firebase;
  final AlarmChimeService _alarm;
  final Ref _ref;

  StreamSubscription<MedMeshEmergencyPacket>? _supabaseSub;
  StreamSubscription<List<MedMeshEmergencyPacket>>? _firebaseSub;
  final Map<String, MaternalProfile> _profileIndex = {};

  TriageAlertsNotifier({
    required SupabaseDesktopService supabase,
    required FirebaseDesktopBridge firebase,
    required AlarmChimeService alarm,
    required Ref ref,
  })  : _supabase = supabase,
        _firebase = firebase,
        _alarm = alarm,
        _ref = ref,
        super(const AsyncValue.loading()) {
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await refresh();
    _supabaseSub = _supabase.liveMedmeshAlertsStream.listen((packet) {
      _upsertPacket(packet, channelLabel: 'Supabase Realtime');
    });
    _firebaseSub = _firebase.liveAlertsStream.listen((packets) {
      for (final packet in packets) {
        _upsertPacket(packet, channelLabel: 'Firebase /live_alerts SSE');
      }
    });
  }

  Future<void> refresh() async {
    try {
      final profiles = await _supabase.fetchProfiles();
      for (final p in profiles) {
        _profileIndex[p.id] = p;
      }
      for (final p in DemoClinicalSeed.patients) {
        _profileIndex.putIfAbsent(p.id, () => p);
      }
      for (final a in DemoClinicalSeed.ashaWorkers) {
        _profileIndex.putIfAbsent(a.id, () => a);
      }
      for (final d in DemoClinicalSeed.doctors) {
        _profileIndex.putIfAbsent(d.id, () => d);
      }

      final remoteAlerts = await _supabase.fetchMedmeshAlerts();
      final items = remoteAlerts.isNotEmpty
          ? remoteAlerts.map((p) => _enrichPacket(p, channelLabel: 'Supabase Live')).toList()
          : DemoClinicalSeed.initialTriageAlerts();

      items.sort(_compareTriage);
      state = AsyncValue.data(items);
      _syncAlarmState(items);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  TriageAlertItem _enrichPacket(
    MedMeshEmergencyPacket packet, {
    required String channelLabel,
  }) {
    final patient = _profileIndex[packet.patientId];
    final asha = patient?.ashaWorkerId != null
        ? _profileIndex[patient!.ashaWorkerId!]
        : null;
    final doc = patient?.consultingDoctorId != null
        ? _profileIndex[patient!.consultingDoctorId!]
        : null;

    return TriageAlertItem(
      packet: packet,
      patientName: patient?.fullName ?? 'Mother (${packet.patientId})',
      ashaWorkerName: asha?.fullName,
      channelLabel: _deriveChannelLabel(packet, channelLabel),
      syncState: packet.acknowledged ? 'acknowledged' : 'synced',
      assignedDoctorId: doc?.id,
      assignedDoctorName: doc?.fullName,
    );
  }

  String _deriveChannelLabel(MedMeshEmergencyPacket packet, String fallback) {
    final type = packet.alertType.toUpperCase();
    if (type.contains('MEDMESH') || type.contains('BLE')) return 'MedMesh BLE';
    if (type.contains('ESP32') || type.contains('VITALS')) return 'ESP32 Vitals Anomaly';
    if (type.contains('ASHA')) return 'ASHA Escalation';
    if (type.contains('EPDS')) return 'Aura EPDS Lock';
    return fallback;
  }

  void _upsertPacket(MedMeshEmergencyPacket packet, {required String channelLabel}) {
    final current = List<TriageAlertItem>.from(state.valueOrNull ?? const []);
    final existingIdx = current.indexWhere((a) => a.alertId == packet.alertId);
    final enriched = _enrichPacket(packet, channelLabel: channelLabel);
    if (existingIdx >= 0) {
      current[existingIdx] = enriched.copyWith(
        assignedDoctorId: current[existingIdx].assignedDoctorId ?? enriched.assignedDoctorId,
        assignedDoctorName:
            current[existingIdx].assignedDoctorName ?? enriched.assignedDoctorName,
        fcmNotified: current[existingIdx].fcmNotified,
      );
    } else {
      current.insert(0, enriched);
    }
    current.sort(_compareTriage);
    state = AsyncValue.data(current);
    _syncAlarmState(current);
  }

  Future<void> acknowledge(String alertId) async {
    final current = List<TriageAlertItem>.from(state.valueOrNull ?? const []);
    final idx = current.indexWhere((a) => a.alertId == alertId);
    if (idx < 0) return;

    final doctorId = _ref.read(activeDoctorIdProvider);
    final updated = current[idx].markAcknowledged();
    current[idx] = updated;
    current.sort(_compareTriage);
    state = AsyncValue.data(current);
    _syncAlarmState(current);

    await _supabase.acknowledgeMedmeshAlert(
      alertId: alertId,
      doctorId: doctorId,
    );
  }

  Future<void> assignDoctor({
    required String alertId,
    required MaternalProfile doctor,
  }) async {
    final current = List<TriageAlertItem>.from(state.valueOrNull ?? const []);
    final idx = current.indexWhere((a) => a.alertId == alertId);
    if (idx < 0) return;

    final item = current[idx];
    current[idx] = item.copyWith(
      assignedDoctorId: doctor.id,
      assignedDoctorName: doctor.fullName,
    );
    state = AsyncValue.data(current);

    await _supabase.assignDoctorToAlert(
      patientId: item.patientId,
      doctorId: doctor.id,
    );
  }

  Future<FcmDispatchResult> notifyMotherAndAsha(TriageAlertItem item) async {
    final patient = _profileIndex[item.patientId];
    final result = await _firebase.sendFcmNotification(
      deviceToken: patient?.fcmToken,
      topic: 'phc_${(item.packet.district ?? 'chiguru').toLowerCase().replaceAll(' ', '_')}',
      targetLabel: '${item.patientName} & ${item.ashaWorkerName ?? 'ASHA Worker'}',
      title: 'PHC Doctor Response (${item.priorityTier})',
      body:
          '${item.assignedDoctorName ?? 'PHC Medical Officer'} is reviewing ${item.packet.alertType}. Keep Mother stabilized & stay reachable.',
      data: {
        'alert_id': item.alertId,
        'patient_id': item.patientId,
        'priority_tier': item.priorityTier,
      },
    );

    final current = List<TriageAlertItem>.from(state.valueOrNull ?? const []);
    final idx = current.indexWhere((a) => a.alertId == item.alertId);
    if (idx >= 0) {
      current[idx] = current[idx].copyWith(fcmNotified: result.success);
      state = AsyncValue.data(current);
    }
    return result;
  }

  void simulateIncomingP0Alert() {
    final now = DateTime.now().toUtc();
    final packet = MedMeshEmergencyPacket(
      alertId: 'sim-p0-${now.millisecondsSinceEpoch}',
      patientId: 'pat-lakshmi',
      recordedByUserId: 'asha-rekha',
      district: 'Sagara CHC',
      deviceId: 'esp32-band-087c',
      alertType: 'ECLAMPSIA_CONVULSION_SOS',
      riskScore: 97.0,
      severity: RiskSeverity.critical,
      priorityTier: 'P0',
      systolicBp: 172,
      diastolicBp: 114,
      heartRate: 132,
      spo2: 90.4,
      temperature: 38.3,
      notes:
          'Simulated P0 SOS packet via MedMesh relay (2 hops). Severe hypertension + SpO2 desaturation.',
      acknowledged: false,
      recordedAt: now,
    );
    _upsertPacket(packet, channelLabel: 'MedMesh BLE • 2 hops');
  }

  void _syncAlarmState(List<TriageAlertItem> items) {
    final hasActiveP0 = items.any((item) => item.isUnacknowledgedP0);
    if (hasActiveP0 && !_ref.read(alarmMutedProvider)) {
      unawaited(_alarm.triggerP0Chime(repeat: true));
    } else {
      _alarm.stopAlarm();
    }
  }

  static int _compareTriage(TriageAlertItem a, TriageAlertItem b) {
    if (a.isAcknowledged != b.isAcknowledged) {
      return a.isAcknowledged ? 1 : -1;
    }
    final sevCmp = b.severity.index.compareTo(a.severity.index);
    if (sevCmp != 0) return sevCmp;
    return b.packet.recordedAt.compareTo(a.packet.recordedAt);
  }

  @override
  void dispose() {
    _supabaseSub?.cancel();
    _firebaseSub?.cancel();
    super.dispose();
  }
}

final triageAlertsProvider =
    StateNotifierProvider<TriageAlertsNotifier, AsyncValue<List<TriageAlertItem>>>(
  (ref) {
    return TriageAlertsNotifier(
      supabase: ref.watch(supabaseDesktopServiceProvider),
      firebase: ref.watch(firebaseDesktopBridgeProvider),
      alarm: ref.watch(alarmChimeServiceProvider),
      ref: ref,
    );
  },
);

/// Null means show all tiers; otherwise filters to P0 (critical), P1 (high), P2 (moderate).
final triageSeverityFilterProvider = StateProvider<RiskSeverity?>((ref) => null);
final triageShowAcknowledgedProvider = StateProvider<bool>((ref) => true);

final filteredTriageAlertsProvider = Provider<AsyncValue<List<TriageAlertItem>>>((ref) {
  final alertsAsync = ref.watch(triageAlertsProvider);
  final severityFilter = ref.watch(triageSeverityFilterProvider);
  final showAcknowledged = ref.watch(triageShowAcknowledgedProvider);

  return alertsAsync.whenData((items) {
    return items.where((item) {
      if (!showAcknowledged && item.isAcknowledged) return false;
      if (severityFilter != null && item.severity != severityFilter) return false;
      return true;
    }).toList();
  });
});

final triageStatsProvider = Provider<TriageStats>((ref) {
  final items = ref.watch(triageAlertsProvider).valueOrNull ?? const [];
  final active = items.where((a) => !a.isAcknowledged).toList();
  return TriageStats(
    totalActive: active.length,
    p0Count: active.where((a) => a.severity == RiskSeverity.critical).length,
    p1Count: active.where((a) => a.severity == RiskSeverity.high).length,
    p2Count: active.where((a) => a.severity == RiskSeverity.moderate).length,
    acknowledgedCount: items.where((a) => a.isAcknowledged).length,
    unassignedCount: active.where((a) => a.assignedDoctorId == null).length,
  );
});

final doctorsRosterProvider = FutureProvider<List<MaternalProfile>>((ref) async {
  final supabase = ref.watch(supabaseDesktopServiceProvider);
  final remote = await supabase.fetchProfiles(role: ChiguruUserRole.doctor);
  return remote.isNotEmpty ? remote : DemoClinicalSeed.doctors;
});
