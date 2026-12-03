import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/data/demo_clinical_seed.dart';
import '../../../core/providers/service_providers.dart';
import '../../../core/services/desktop_device_identity_service.dart';
import '../../triage/providers/triage_providers.dart';
import '../models/medmesh_gateway_models.dart';

class DeviceIdentityNotifier extends StateNotifier<AsyncValue<DesktopDeviceIdentity>> {
  final DesktopDeviceIdentityService _service;

  DeviceIdentityNotifier(this._service) : super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    try {
      final identity = await _service.loadOrCreate();
      state = AsyncValue.data(identity);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> rotateKeys() async {
    state = const AsyncValue.loading();
    try {
      final identity = await _service.regenerate();
      state = AsyncValue.data(identity);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final gatewayDeviceIdentityProvider =
    StateNotifierProvider<DeviceIdentityNotifier, AsyncValue<DesktopDeviceIdentity>>(
  (ref) => DeviceIdentityNotifier(ref.watch(deviceIdentityServiceProvider)),
);

final gatewaySinkNodesProvider = Provider<List<GatewaySinkNode>>((ref) {
  return DemoClinicalSeed.initialSinkNodes();
});

final gatewayPacketLogsProvider = Provider<List<DelayTolerantPacketLog>>((ref) {
  final alerts = ref.watch(triageAlertsProvider).valueOrNull ?? const [];
  final seeded = DemoClinicalSeed.initialPacketLogs();
  final seededIds = seeded.map((e) => e.packetId).toSet();

  final liveLogs = alerts
      .where((a) => !seededIds.contains(a.alertId))
      .map(
        (a) => DelayTolerantPacketLog(
          packetId: a.alertId,
          sourceDeviceId: a.packet.deviceId,
          patientName: a.patientName,
          priorityTier: a.priorityTier,
          routingProtocol: a.channelLabel,
          hopCount: a.severity.index >= 2 ? 2 : 1,
          ttlHours: a.severity.index == 3 ? 168 : 48,
          syncStatus: a.isAcknowledged ? 'Acknowledged & Synced' : 'Synced to Command Desk',
          receivedAt: a.packet.recordedAt,
        ),
      )
      .toList();

  return [...liveLogs, ...seeded];
});
