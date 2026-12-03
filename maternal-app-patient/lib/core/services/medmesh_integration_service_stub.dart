import 'dart:async';
import 'package:chiguru_app_interface/core/services/firebase_sync_service.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';

/// Web fallback for MedMeshIntegrationService: skips native BLE/Isar/Background
/// services while still dispatching live alerts to Firebase RTDB + Supabase.
class MedMeshIntegrationService {
  static final MedMeshIntegrationService _instance =
      MedMeshIntegrationService._internal();
  static MedMeshIntegrationService get instance => _instance;

  MedMeshIntegrationService._internal();

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  final _peerCountController = StreamController<int>.broadcast();
  Stream<int> get activePeerCountStream => _peerCountController.stream;

  final _meshStatusController = StreamController<String>.broadcast();
  Stream<String> get meshStatusStream => _meshStatusController.stream;

  Future<void> initialize() async {
    _isInitialized = true;
    _meshStatusController.add('Web Cloud Relay Active');
    _peerCountController.add(0);
  }

  Future<bool> sendOfflineSosAlert({
    required String alertType,
    required String message,
    double? latitude,
    double? longitude,
  }) async {
    final packet = MedMeshEmergencyPacket(
      alertId: 'sos_${DateTime.now().millisecondsSinceEpoch}',
      patientId: LocalAuthService.effectivePatientId ?? deviceId,
      recordedByUserId: LocalAuthService.currentUserId,
      district: LocalAuthService.activePatientDistrict,
      deviceId: deviceId,
      alertType: alertType,
      riskScore: 99.0,
      severity: RiskSeverity.critical,
      priorityTier: RiskSeverity.critical.priorityTier,
      latitude: latitude,
      longitude: longitude,
      notes: message,
      recordedAt: DateTime.now().toUtc(),
    );
    await FirebaseSyncService.instance.broadcastLiveAlert(packet);
    _meshStatusController.add('Live SOS Broadcasted: ${packet.alertId}');
    return true;
  }

  Future<bool> sendVitalsSpikeAlert({
    required String spikeType,
    required double systolicBp,
    required double diastolicBp,
    required double heartRate,
    required double riskScore,
    required String riskCategory,
  }) async {
    final normalizedScore = riskScore.clamp(0.0, 100.0);
    final severity = RiskSeverity.fromScore(normalizedScore);
    final packet = MedMeshEmergencyPacket(
      alertId: 'spike_${DateTime.now().millisecondsSinceEpoch}',
      patientId: LocalAuthService.effectivePatientId ?? deviceId,
      recordedByUserId: LocalAuthService.currentUserId,
      district: LocalAuthService.activePatientDistrict,
      deviceId: deviceId,
      alertType: spikeType,
      riskScore: normalizedScore,
      severity: severity,
      priorityTier: severity.priorityTier,
      systolicBp: systolicBp,
      diastolicBp: diastolicBp,
      heartRate: heartRate,
      notes:
          'AUTOMATED SPIKE ALERT ($riskCategory) - BP: ${systolicBp.toInt()}/${diastolicBp.toInt()} mmHg, HR: ${heartRate.toInt()} bpm',
      recordedAt: DateTime.now().toUtc(),
    );
    await FirebaseSyncService.instance.broadcastLiveAlert(packet);
    _meshStatusController.add('Spike Alert Broadcasted ($spikeType)');
    return true;
  }

  String get deviceId => 'web_maternal_node';
}
