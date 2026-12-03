import '../models/maternal_profile.dart';

/// Contract for fetching and caching the cohort of mothers assigned to an ASHA
/// / Middle Health Worker.
abstract interface class IAshaCohortRepository {
  Future<List<MaternalProfile>> fetchAssignedMothers(String ashaWorkerId);
  Future<List<MaternalProfile>> getCachedAssignedMothers(String ashaWorkerId);
  Future<void> cacheAssignedMothers(String ashaWorkerId, List<MaternalProfile> mothers);
}
