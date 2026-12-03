import 'package:chiguru_app_interface/core/constants/app_colors.dart';
import 'package:chiguru_app_interface/core/services/firebase_sync_service.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/services/medmesh_integration_service.dart';
import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Feature #12: ASHA Household Visit & Delay-Tolerant Offline Sync Logger.
class AshaFieldVisitScreen extends StatefulWidget {
  const AshaFieldVisitScreen({super.key});

  @override
  State<AshaFieldVisitScreen> createState() => _AshaFieldVisitScreenState();
}

class _AshaFieldVisitScreenState extends State<AshaFieldVisitScreen> {
  static final List<AshaFieldVisitLog> _offlineQueue = [];
  static final List<AshaFieldVisitLog> _visitHistory = [];

  final _notesCtrl = TextEditingController();
  final _villageCtrl = TextEditingController(text: 'Megaravalli');

  final Map<String, bool> _screenings = {
    'BP & SpO2 Vitals': true,
    'Anemia Eye/Nail CV': false,
    'Camera PPG': false,
    'DIPSI GDM Glucose': false,
    'Doppler NST': false,
    'Blood Loss Pad CV': false,
  };

  bool _doctorOrderAcked = false;
  bool _saving = false;

  String get _patientId =>
      LocalAuthService.effectivePatientId ?? 'pat_malnad_001';
  String get _patientName => LocalAuthService.activePatientName;
  String get _district => LocalAuthService.activePatientDistrict;

  AshaSyncTransport _detectTransport() {
    if (SupabaseService.clientOrNull != null) {
      return AshaSyncTransport.supabaseDirect;
    }
    if (MedMeshIntegrationService.instance.isInitialized) {
      return AshaSyncTransport.medmeshBleHop;
    }
    return AshaSyncTransport.offlineQueueReplay;
  }

  Future<void> _saveVisit() async {
    setState(() => _saving = true);
    final transport = _detectTransport();
    final completed = _screenings.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();

    final log = AshaFieldVisitLog(
      id: 'visit_${_patientId}_${DateTime.now().millisecondsSinceEpoch}',
      ashaWorkerId: LocalAuthService.currentUserId ?? 'asha_malnad_01',
      ashaWorkerName: LocalAuthService.currentUserName,
      patientId: _patientId,
      patientName: _patientName,
      village: _villageCtrl.text.trim().isEmpty
          ? 'Malnad Village'
          : _villageCtrl.text.trim(),
      visitedAt: DateTime.now().toUtc(),
      syncTransport: transport,
      completedScreenings: completed,
      doctorInstructionAcked: _doctorOrderAcked,
      notes: _notesCtrl.text.trim(),
    );

    _visitHistory.insert(0, log);

    if (transport == AshaSyncTransport.supabaseDirect) {
      await SupabaseClinicalSyncService.instance.syncAshaFieldVisitLog(log);
    } else {
      _offlineQueue.add(log);
    }

    if (!mounted) return;
    setState(() {
      _saving = false;
      _notesCtrl.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Visit logged via ${transport.displayLabel}'),
        backgroundColor: transport == AshaSyncTransport.supabaseDirect
            ? AppColors.tealAccent
            : Colors.indigo,
      ),
    );
  }

  Future<void> _replayOfflineQueue() async {
    if (_offlineQueue.isEmpty) return;
    final pending = List<AshaFieldVisitLog>.from(_offlineQueue);
    for (final item in pending) {
      final replayed = AshaFieldVisitLog(
        id: item.id,
        ashaWorkerId: item.ashaWorkerId,
        ashaWorkerName: item.ashaWorkerName,
        patientId: item.patientId,
        patientName: item.patientName,
        village: item.village,
        visitedAt: item.visitedAt,
        syncTransport: AshaSyncTransport.offlineQueueReplay,
        completedScreenings: item.completedScreenings,
        doctorInstructionAcked: item.doctorInstructionAcked,
        notes: item.notes,
      );
      await SupabaseClinicalSyncService.instance
          .syncAshaFieldVisitLog(replayed);
    }
    setState(() => _offlineQueue.clear());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Replayed ${pending.length} queued visits to Supabase.'),
        backgroundColor: AppColors.tealAccent,
      ),
    );
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    _villageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeTransport = _detectTransport();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ASHA Field Visit & Sync Queue',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildTransportBanner(activeTransport),
          const SizedBox(height: 14),
          _buildDoctorInstructionCard(),
          const SizedBox(height: 14),
          _buildVisitFormCard(),
          const SizedBox(height: 16),
          if (_visitHistory.isNotEmpty) ...[
            const Text(
              'Logged Household Visits',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 8),
            ..._visitHistory.map(_buildVisitTile),
          ],
        ],
      ),
    );
  }

  Widget _buildTransportBanner(AshaSyncTransport transport) {
    final isDirect = transport == AshaSyncTransport.supabaseDirect;
    final color = isDirect ? AppColors.tealAccent : Colors.indigo;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(
            isDirect
                ? Icons.cloud_done_rounded
                : Icons.bluetooth_searching_rounded,
            color: color,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Active Transport: ${transport.displayLabel}',
                  style: TextStyle(fontWeight: FontWeight.bold, color: color),
                ),
                Text(
                  'Offline Queue: ${_offlineQueue.length} pending replay',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (_offlineQueue.isNotEmpty)
            TextButton(
              onPressed: _replayOfflineQueue,
              child: const Text('Replay'),
            ),
        ],
      ),
    );
  }

  Widget _buildDoctorInstructionCard() {
    return StreamBuilder<Map<String, dynamic>?>(
      stream: FirebaseSyncService.instance.watchDoctorInstruction(
        district: _district,
        patientId: _patientId,
      ),
      builder: (context, snapshot) {
        final data = snapshot.data;
        final instruction = data != null
            ? (data['sbar_note'] ?? data['instruction'] ?? '').toString()
            : 'Iron Sucrose IV check + repeat BP in 4h; watch for PPH warning signs.';

        return Card(
          color: AppColors.accentLight,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.assignment_late_rounded,
                        color: AppColors.accent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Doctor SBAR Order for $_patientName',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(instruction, style: const TextStyle(fontSize: 13)),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _doctorOrderAcked
                        ? null
                        : () => setState(() => _doctorOrderAcked = true),
                    icon: Icon(
                      _doctorOrderAcked
                          ? Icons.check_circle_rounded
                          : Icons.thumb_up_alt_rounded,
                    ),
                    label: Text(
                      _doctorOrderAcked
                          ? 'Doctor Order Acknowledged'
                          : 'Acknowledge Doctor Order',
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildVisitFormCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Household Visit: $_patientName',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _villageCtrl,
              decoration: const InputDecoration(
                labelText: 'Village / Hamlet',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Completed Screenings',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            ..._screenings.entries.map(
              (entry) => CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(entry.key, style: const TextStyle(fontSize: 13)),
                value: entry.value,
                onChanged: (v) =>
                    setState(() => _screenings[entry.key] = v ?? false),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _notesCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'ASHA Field Notes (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _saving ? null : _saveVisit,
                icon: const Icon(Icons.save_rounded),
                label: Text(_saving ? 'Saving...' : 'Save & Sync Visit Log'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVisitTile(AshaFieldVisitLog log) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(
          log.doctorInstructionAcked
              ? Icons.verified_rounded
              : Icons.home_work_rounded,
          color: AppColors.tealAccent,
        ),
        title: Text(
          '${log.patientName} • ${log.village}',
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Text(
          '${log.syncTransport.displayLabel} • '
          '${DateFormat('dd MMM, hh:mm a').format(log.visitedAt.toLocal())}\n'
          'Screenings: ${log.completedScreenings.join(', ')}',
          style: const TextStyle(fontSize: 12),
        ),
        isThreeLine: true,
      ),
    );
  }
}
