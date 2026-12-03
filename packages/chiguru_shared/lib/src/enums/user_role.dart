/// Application user roles across the Chiguru ecosystem.
///
/// `maternal-app-patient` supports [patient] (Mother) and [ashaWorker] (`asha_worker`).
/// [doctor] is handled in the separate `doctor-desktop-app`.
enum ChiguruUserRole {
  patient('patient'),
  ashaWorker('asha_worker'),
  doctor('doctor');

  final String dbValue;
  const ChiguruUserRole(this.dbValue);

  static ChiguruUserRole fromDb(String? value) {
    return ChiguruUserRole.values.firstWhere(
      (r) => r.dbValue == value,
      orElse: () => ChiguruUserRole.patient,
    );
  }
}
