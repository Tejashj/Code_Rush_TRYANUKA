/// Web-safe schema stubs and plain domain models for Subjective Vitals.
class IsarDatabase {
  static Future<Object?> get instanceOrNull async => null;
  static Future<void> initialize(String directory) async {}
}

enum SyncStatus { pending, synced, error }

class KinestheticRecord {
  int id = -1;
  late int fetalKickCount;
  late bool hiccupRhythm;
  late MovementQuality movementQuality;
  late bool lighteningIndicator;
  late DateTime timestamp;
  late SyncStatus syncStatus;
}

enum MovementQuality { sharpJabs, subtleSwishes }

class SensoryRecord {
  int id = -1;
  late List<String> visualField;
  late HeadacheLocation headacheLocation;
  late int airHungerScore;
  late DateTime timestamp;
  late SyncStatus syncStatus;
}

enum HeadacheLocation { forehead, baseOfNeck, none }

class ExcretoryRecord {
  int id = -1;
  late int hydrationHue;
  late FluidTactile fluidTactile;
  late DateTime timestamp;
  late SyncStatus syncStatus;
}

enum FluidTactile { stickyMucosal, thinWatery }

class PainProfileRecord {
  int id = -1;
  late PainCategory painCategory;
  late int contractionDurationMs;
  late int contractionFrequencyMs;
  late DateTime timestamp;
  late SyncStatus syncStatus;
}

enum PainCategory { zappingLightning, bandLikeSqueezing, none }

class IntuitionRecord {
  int id = -1;
  late int senseOfWrongnessScore;
  late int nestingSurgeScore;
  late DateTime timestamp;
  late SyncStatus syncStatus;
}

enum VisionSymptomType { none, blur, scotoma, photopsia, diplopia }

class VisionBPRecord {
  int id = -1;
  late double blurSeverity;
  late bool hasScotoma;
  late int scotomaCount;
  late double photopsiaIntensity;
  late bool diplopiaPresent;
  late int onsetDurationMinutes;
  late BPRiskCategory estimatedRisk;
  late int estimatedSystolic;
  late int estimatedDiastolic;
  late DateTime timestamp;
  late SyncStatus syncStatus;
}

enum BPRiskCategory { normal, elevated, severe, critical }

class EdemaRecord {
  int id = -1;
  late PittingDepth pittingDepth;
  late DateTime timestamp;
  late SyncStatus syncStatus;
}

enum PittingDepth { none, mild2mm, moderate4mm, severe8mm }
