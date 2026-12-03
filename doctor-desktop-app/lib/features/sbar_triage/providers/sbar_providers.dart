import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/service_providers.dart';
import '../../digital_twin_inspector/providers/digital_twin_providers.dart';
import '../../inspector/providers/inspector_providers.dart';
import '../models/sbar_triage_brief.dart';
import '../services/sbar_triage_brief_service.dart';

final sbarTriageBriefServiceProvider = Provider<SbarTriageBriefService>((ref) {
  return SbarTriageBriefService();
});

class SbarBriefStateNotifier
    extends StateNotifier<Map<String, AsyncValue<SbarTriageBrief>>> {
  final SbarTriageBriefService _service;
  final Ref _ref;

  SbarBriefStateNotifier({
    required SbarTriageBriefService service,
    required Ref ref,
  })  : _service = service,
        _ref = ref,
        super(const {});

  Future<void> generateOrRefresh({
    required PatientClinicalBundle bundle,
    required DigitalTwinPatientData twinData,
    bool allowRemoteLlm = true,
  }) async {
    final patientId = bundle.summary.profile.id;
    state = {...state, patientId: const AsyncValue.loading()};
    try {
      final brief = await _service.generateBrief(
        bundle: bundle,
        forecast: twinData.forecast,
        hrAnomalies: twinData.hrAnomalies,
        voiceLogs: twinData.voiceLogs,
        allowRemoteLlm: allowRemoteLlm,
      );
      state = {...state, patientId: AsyncValue.data(brief)};
    } catch (e, st) {
      state = {...state, patientId: AsyncValue.error(e, st)};
    }
  }

  Future<bool> acknowledgeAndDispatchToAsha({
    required PatientClinicalBundle bundle,
    required SbarTriageBrief brief,
  }) async {
    final patient = bundle.summary.profile;
    final district = bundle.summary.phcCenter;
    final doctorId = _ref.read(activeDoctorIdProvider);
    final supabase = _ref.read(supabaseDesktopServiceProvider);
    final firebase = _ref.read(firebaseDesktopBridgeProvider);

    final sbarSummary =
        'S: ${brief.situation} | A: ${brief.assessment}';
    final instructions = brief.recommendation;

    await supabase.dispatchDoctorSbarAction(
      patientId: patient.id,
      doctorId: doctorId,
      doctorName: bundle.summary.doctorName,
      sbarSummary: sbarSummary,
      instructions: instructions,
    );

    await firebase.writeDoctorInstructionToRtdb(
      district: district,
      patientId: patient.id,
      payload: {
        'patient_id': patient.id,
        'doctor_id': doctorId,
        'doctor_name': bundle.summary.doctorName,
        'situation': brief.situation,
        'recommendation': instructions,
        'dispatched_at': DateTime.now().toUtc().toIso8601String(),
      },
    );

    await firebase.sendFcmNotification(
      deviceToken: patient.fcmToken,
      topic: 'phc_${district.toLowerCase().replaceAll(' ', '_')}',
      targetLabel: '${patient.fullName} & ${bundle.summary.ashaWorkerName}',
      title: 'Doctor SBAR Action Order',
      body: instructions,
      data: {
        'patient_id': patient.id,
        'type': 'doctor_sbar_instruction',
      },
    );

    state = {
      ...state,
      patient.id: AsyncValue.data(
        brief.copyWith(
          dispatchedToAsha: true,
          dispatchedAt: DateTime.now().toUtc(),
        ),
      ),
    };
    return true;
  }
}

final sbarBriefMapProvider = StateNotifierProvider<SbarBriefStateNotifier,
    Map<String, AsyncValue<SbarTriageBrief>>>((ref) {
  return SbarBriefStateNotifier(
    service: ref.watch(sbarTriageBriefServiceProvider),
    ref: ref,
  );
});
