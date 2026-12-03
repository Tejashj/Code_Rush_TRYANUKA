import 'dart:convert';
import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'secure_database_service.dart';
import 'package:chiguru_app_interface/features/aura/models/sync_queue.dart';

class SyncQueueService {
  final SecureDatabaseService _db;
  final Connectivity _connectivity = Connectivity();
  bool _isSyncing = false;

  SyncQueueService(this._db);

  void startListening() {
    _connectivity.onConnectivityChanged.listen((List<ConnectivityResult> results) {
      final isOnline = results.any(
        (r) => r == ConnectivityResult.wifi || r == ConnectivityResult.mobile,
      );
      if (isOnline) {
        _processQueue();
      }
    });
  }

  Future<void> forceSync() async {
    final results = await _connectivity.checkConnectivity();
    final isOnline = results.any(
      (r) => r == ConnectivityResult.wifi || r == ConnectivityResult.mobile,
    );
    if (isOnline) {
      await _processQueue();
    }
  }

  Future<void> _processQueue() async {
    if (_isSyncing) return;
    _isSyncing = true;

    try {
      final pending = await _db.getPendingSyncRecords();
      if (pending.isEmpty) {
        _isSyncing = false;
        return;
      }

      for (var record in pending) {
        final success = await _syncRecordToCloud(record);
        if (success) {
          await _db.markSyncRecordProcessed(record.id);
        }
      }
    } catch (e) {
      // Ignored or logged safely
    } finally {
      _isSyncing = false;
    }
  }

  Future<bool> _syncRecordToCloud(SyncQueue record) async {
    try {
      final client = SupabaseService.clientOrNull;
      if (client == null) return false;
      
      final data = jsonDecode(record.payloadJson) as Map<String, dynamic>;
      
      String tableName;
      if (record.collectionName == 'DailyLog') {
        tableName = 'daily_logs';
      } else if (record.collectionName == 'EPDSAssessment') {
        tableName = 'epds_assessments';
      } else if (record.collectionName == 'BiometricData') {
        tableName = 'biometric_data';
      } else {
        return false;
      }

      // Last-Write-Wins (LWW) conflict resolution logic
      final remoteResult = await client
          .from(tableName)
          .select()
          .eq('id', record.recordId)
          .maybeSingle();

      if (remoteResult != null) {
        final remoteUpdatedAtStr = remoteResult['updated_at'] as String?;
        if (remoteUpdatedAtStr != null) {
          final remoteUpdatedAt = DateTime.parse(remoteUpdatedAtStr);
          // If remote version is newer, remote wins. Local does not overwrite.
          if (remoteUpdatedAt.isAfter(record.timestamp)) {
            return true; 
          }
        }
      }

      // Otherwise local is newer, upsert to Supabase
      data['updated_at'] = record.timestamp.toIso8601String();
      await client.from(tableName).upsert(data);
      return true;
    } catch (e) {
      // Return false if Supabase endpoints are unconfigured/mocked, or network fails.
      // In development/offline testing, we return false so records remain in local queue.
      return false;
    }
  }
}
