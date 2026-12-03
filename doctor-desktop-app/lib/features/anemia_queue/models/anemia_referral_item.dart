import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:equatable/equatable.dart';

class AnemiaReferralItem extends Equatable {
  final AnemiaScreeningResult screening;
  final String patientName;
  final String phcCenter;
  final String ashaWorkerName;
  final int gestationalWeek;
  final String? fcmToken;
  final bool ironSucroseApproved;
  final bool ashaFollowUpDispatched;

  const AnemiaReferralItem({
    required this.screening,
    required this.patientName,
    required this.phcCenter,
    required this.ashaWorkerName,
    required this.gestationalWeek,
    this.fcmToken,
    this.ironSucroseApproved = false,
    this.ashaFollowUpDispatched = false,
  });

  AnemiaReferralItem copyWith({
    bool? ironSucroseApproved,
    bool? ashaFollowUpDispatched,
  }) {
    return AnemiaReferralItem(
      screening: screening,
      patientName: patientName,
      phcCenter: phcCenter,
      ashaWorkerName: ashaWorkerName,
      gestationalWeek: gestationalWeek,
      fcmToken: fcmToken,
      ironSucroseApproved: ironSucroseApproved ?? this.ironSucroseApproved,
      ashaFollowUpDispatched: ashaFollowUpDispatched ?? this.ashaFollowUpDispatched,
    );
  }

  @override
  List<Object?> get props => [
        screening,
        patientName,
        phcCenter,
        ashaWorkerName,
        gestationalWeek,
        ironSucroseApproved,
        ashaFollowUpDispatched,
      ];
}
