import 'package:equatable/equatable.dart';

enum AshaSyncTransport {
  supabaseDirect('supabase_direct', 'Direct Cloud'),
  medmeshBleHop('medmesh_ble_hop', 'MedMesh Multi-Hop'),
  offlineQueueReplay('offline_queue_replay', 'Offline Queue Replay');

  final String wireValue;
  final String displayLabel;
  const AshaSyncTransport(this.wireValue, this.displayLabel);

  static AshaSyncTransport fromString(String? value) {
    final v = (value ?? '').trim().toLowerCase();
    for (final item in AshaSyncTransport.values) {
      if (item.wireValue == v || item.name.toLowerCase() == v) {
        return item;
      }
    }
    return AshaSyncTransport.supabaseDirect;
  }
}

/// ASHA household field visit & delay-tolerant sync provenance log.
class AshaFieldVisitLog extends Equatable {
  final String id;
  final String ashaWorkerId;
  final String ashaWorkerName;
  final String patientId;
  final String patientName;
  final String village;
  final DateTime visitedAt;
  final AshaSyncTransport syncTransport;
  final List<String> completedScreenings;
  final bool doctorInstructionAcked;
  final String notes;

  const AshaFieldVisitLog({
    this.id = '',
    required this.ashaWorkerId,
    required this.ashaWorkerName,
    required this.patientId,
    required this.patientName,
    required this.village,
    required this.visitedAt,
    required this.syncTransport,
    required this.completedScreenings,
    required this.doctorInstructionAcked,
    this.notes = '',
  });

  factory AshaFieldVisitLog.fromJson(Map<String, dynamic> json) {
    final rawScreenings =
        json['completed_screenings'] ?? json['completedScreenings'];
    final screenings = rawScreenings is List
        ? rawScreenings.map((e) => e.toString()).toList()
        : const <String>[];

    return AshaFieldVisitLog(
      id: (json['id'] ?? '').toString(),
      ashaWorkerId:
          (json['asha_worker_id'] ?? json['ashaWorkerId'] ?? '').toString(),
      ashaWorkerName:
          (json['asha_worker_name'] ?? json['ashaWorkerName'] ?? 'ASHA Worker')
              .toString(),
      patientId: (json['patient_id'] ?? json['patientId'] ?? '').toString(),
      patientName:
          (json['patient_name'] ?? json['patientName'] ?? 'Mother').toString(),
      village: (json['village'] ?? 'Chiguru Hamlet').toString(),
      visitedAt: DateTime.tryParse(
            (json['visited_at'] ?? json['visitedAt'] ?? '').toString(),
          ) ??
          DateTime.now().toUtc(),
      syncTransport: AshaSyncTransport.fromString(
        (json['sync_transport'] ?? json['syncTransport']) as String?,
      ),
      completedScreenings: screenings,
      doctorInstructionAcked: json['doctor_instruction_acked'] == true ||
          json['doctorInstructionAcked'] == true,
      notes: (json['notes'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        if (id.isNotEmpty) 'id': id,
        'asha_worker_id': ashaWorkerId,
        'asha_worker_name': ashaWorkerName,
        'patient_id': patientId,
        'patient_name': patientName,
        'village': village,
        'visited_at': visitedAt.toIso8601String(),
        'sync_transport': syncTransport.wireValue,
        'completed_screenings': completedScreenings,
        'doctor_instruction_acked': doctorInstructionAcked,
        'notes': notes,
      };

  @override
  List<Object?> get props => [
        id,
        ashaWorkerId,
        ashaWorkerName,
        patientId,
        patientName,
        village,
        visitedAt,
        syncTransport,
        completedScreenings,
        doctorInstructionAcked,
        notes,
      ];
}
