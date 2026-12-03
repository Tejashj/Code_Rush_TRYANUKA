import 'package:chiguru_app_interface/features/monitoring/models/sensor_data_model.dart';
import 'package:chiguru_app_interface/features/monitoring/services/esp32_supabase_sync_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

SensorDataModel _makePacket({
  int bpm = 82,
  bool bpmValid = true,
  bool leadOff = false,
  int fsrRaw = 1420,
  int fsrLevel = 42,
  bool fsrPressed = false,
}) {
  return SensorDataModel(
    uptimeMs: 12000,
    bpm: bpm,
    bpmValid: bpmValid,
    leadOff: leadOff,
    loPlus: leadOff ? 1 : 0,
    loMinus: 0,
    ecgRaw: 512,
    ecgSignal: 12,
    fsrRaw: fsrRaw,
    fsrBaseline: 900,
    fsrLevel: fsrLevel,
    fsrPressed: fsrPressed,
    receivedAt: DateTime.utc(2026, 12, 4, 1, 0, 0),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('rejects stale, leadOff, invalid BPM, and zero FSR packets', () {
    final service = Esp32SupabaseSyncService(uploader: (_) async {});

    expect(
      service.ingest(_makePacket(), isStale: true, patientId: 'p1'),
      isFalse,
    );
    expect(
      service.ingest(
        _makePacket(bpmValid: false, leadOff: true, fsrRaw: 0),
        isStale: false,
        patientId: 'p1',
      ),
      isFalse,
    );
    expect(service.queuedCount, 0);
  });

  test('stores valid FSR even when HR leadOff is true (nulling invalid HR)', () {
    final service = Esp32SupabaseSyncService(uploader: (_) async {});

    final enqueued = service.ingest(
      _makePacket(bpm: 0, bpmValid: false, leadOff: true, fsrRaw: 1600, fsrLevel: 55),
      isStale: false,
      patientId: 'p1',
    );
    expect(enqueued, isTrue);
    expect(service.queuedCount, 1);

    final row = service.pendingRows.first;
    expect(row['bpm'], isNull);
    expect(row['bpm_valid'], isFalse);
    expect(row['fsr_raw'], 1600);
    expect(row['fsr_level'], 55);
  });

  test('throttles 250ms packets to 5s but captures fsrPressed rising edge', () {
    var now = DateTime.utc(2026, 12, 4, 1, 0, 0);
    final service = Esp32SupabaseSyncService(
      uploader: (_) async {},
      clock: () => now,
    );

    expect(
      service.ingest(_makePacket(fsrPressed: false), isStale: false, patientId: 'p1'),
      isTrue,
    );

    now = now.add(const Duration(milliseconds: 250));
    expect(
      service.ingest(_makePacket(fsrPressed: false), isStale: false, patientId: 'p1'),
      isFalse,
    );

    // Rising edge fsrPressed false -> true bypasses throttle
    now = now.add(const Duration(milliseconds: 250));
    expect(
      service.ingest(_makePacket(fsrPressed: true), isStale: false, patientId: 'p1'),
      isTrue,
    );
    expect(service.queuedCount, 2);

    // After 5s interval, next valid packet is accepted
    now = now.add(const Duration(seconds: 5));
    expect(
      service.ingest(_makePacket(fsrPressed: true), isStale: false, patientId: 'p1'),
      isTrue,
    );
    expect(service.queuedCount, 3);
  });

  test('retains queue on offline failure and flushes when Supabase succeeds', () async {
    bool online = false;
    final uploaded = <Map<String, dynamic>>[];

    final service = Esp32SupabaseSyncService(
      uploader: (rows) async {
        if (!online) throw Exception('No internet on FSR-Monitor AP');
        uploaded.addAll(rows);
      },
    );

    service.ingest(_makePacket(), isStale: false, patientId: 'p1');
    expect(service.queuedCount, 1);

    final offlineFlushed = await service.flushQueue();
    expect(offlineFlushed, 0);
    expect(service.queuedCount, 1);
    expect(service.lastSyncError, isNotNull);

    online = true;
    final onlineFlushed = await service.flushQueue();
    expect(onlineFlushed, 1);
    expect(service.queuedCount, 0);
    expect(service.syncedCount, 1);
    expect(uploaded.length, 1);
    expect(uploaded.first['bpm'], 82);
    expect(uploaded.first['fsr_raw'], 1420);
  });
}
