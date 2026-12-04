import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:test/test.dart';

void main() {
  group('care_orchestrator shared contracts', () {
    test('ChiguruSchema exposes additive care orchestrator table constants', () {
      expect(ChiguruSchema.careAppointmentsTable, 'care_appointments');
      expect(ChiguruSchema.labTestBookingsTable, 'lab_test_bookings');
      expect(
        ChiguruSchema.maternalImmunizationsTable,
        'maternal_immunizations',
      );
      expect(ChiguruSchema.specialistAgentLogsTable, 'specialist_agent_logs');
      expect(ChiguruSchema.phcStockoutHeatmapTable, 'phc_stockout_heatmap');
    });

    test('CareAppointment roundtrips JSON', () {
      final appt = CareAppointment(
        id: 'appt_1',
        patientId: 'p1',
        doctorId: 'd1',
        facilityName: 'Thirthahalli PHC',
        scheduledAt: DateTime.utc(2026, 12, 10, 9, 30),
        consultationType: 'teleconsult',
        status: 'confirmed',
        attachedVitalsSummary: 'BP 132/84, Hb 10.4 g/dL',
        doctorNotes: 'Repeat Hb in 2 weeks',
      );
      expect(CareAppointment.fromJson(appt.toJson()), appt);
    });

    test('LabTestBooking roundtrips JSON', () {
      final booking = LabTestBooking(
        id: 'lab_1',
        patientId: 'p1',
        orderedByDoctorId: 'd1',
        testPanelName: '75g OGTT DIPSI',
        collectionMode: 'asha_home_sample',
        scheduledDate: DateTime.utc(2026, 12, 11),
        status: 'result_ready',
        resultSummary: '2h plasma glucose: 148 mg/dL',
        abnormalFlag: true,
      );
      expect(LabTestBooking.fromJson(booking.toJson()), booking);
    });

    test('MaternalImmunizationRecord roundtrips JSON', () {
      final record = MaternalImmunizationRecord(
        id: 'imm_1',
        patientId: 'p1',
        vaccineCode: 'TT_1',
        dueGestationalWeek: 16,
        status: 'administered',
        administeredDate: DateTime.utc(2026, 12, 3),
        administeredByFacility: 'Sagara FRU-CHC',
        batchNumber: 'TT-2026-KA-09',
        smsReminderDrafted: 'TT-1 administered. Next TT-2 due at week 20.',
      );
      expect(MaternalImmunizationRecord.fromJson(record.toJson()), record);
    });

    test('SpecialistAgentMessage roundtrips JSON', () {
      final msg = SpecialistAgentMessage(
        id: 'msg_1',
        patientId: 'p1',
        sessionId: 'sess_1',
        agentPersona: 'nutrition_chiguru',
        language: 'kn',
        userQuery: 'ರಾಗಿ ಮುದ್ದೆ ಮತ್ತು ಕಬ್ಬಿಣಾಂಶ ಆಹಾರದ ಬಗ್ಗೆ ತಿಳಿಸಿ',
        agentResponse: 'ರಾಗಿ ಮುದ್ದೆ, ನುಗ್ಗೆ ಸೊಪ್ಪು ಮತ್ತು ಬೆಲ್ಲ ಸೇವಿಸಿ.',
        safetyGuardrailTriggered: false,
        escalatedToDoctor: false,
        createdAt: DateTime.utc(2026, 12, 3, 12),
      );
      expect(SpecialistAgentMessage.fromJson(msg.toJson()), msg);
    });

    test('PhcStockoutHeatmapEntry roundtrips JSON', () {
      final entry = PhcStockoutHeatmapEntry(
        facilityId: 'phc_thirthahalli',
        facilityName: 'Thirthahalli PHC',
        taluk: 'Thirthahalli',
        latitude: 13.6886,
        longitude: 75.2452,
        activeHighRiskCount: 7,
        ironFolateStockStatus: 'low',
        oxytocinStockStatus: 'adequate',
        mgso4StockStatus: 'stockout',
        bloodUnitsAvailable: 2,
        compositeStressScore: 78.5,
        updatedAt: DateTime.utc(2026, 12, 3, 12),
      );
      expect(PhcStockoutHeatmapEntry.fromJson(entry.toJson()), entry);
    });
  });
}
