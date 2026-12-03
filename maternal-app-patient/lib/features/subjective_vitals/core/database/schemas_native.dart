import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

part 'schemas.g.dart';

/// Central database singleton for Subjective Vitals App.
/// Lazily initializes the Isar instance on first access.
class IsarDatabase {
  static Isar? _instance;

  static Future<Isar?> get instanceOrNull async {
    if (_instance != null) return _instance!;
    final existing = Isar.getInstance('subjective_vitals');
    if (existing != null) {
      _instance = existing;
      return _instance!;
    }
    final dir = await getApplicationDocumentsDirectory();
    await initialize(dir.path);
    return _instance!;
  }

  static Future<Isar> get instance async {
    final db = await instanceOrNull;
    if (db == null) {
      throw Exception('Failed to initialize subjective_vitals Isar database');
    }
    return db;
  }

  static Future<void> initialize(String directory) async {
    if (_instance != null) return;
    _instance = await Isar.open(
      [
        KinestheticRecordSchema,
        SensoryRecordSchema,
        ExcretoryRecordSchema,
        PainProfileRecordSchema,
        IntuitionRecordSchema,
        VisionBPRecordSchema,
        EdemaRecordSchema,
      ],
      name: 'subjective_vitals',
      directory: directory,
      inspector: true,
    );
  }
}

enum SyncStatus { pending, synced, error }

/// Kinesthetic Vitals (Fetal Movement)
@collection
class KinestheticRecord {
  Id id = Isar.autoIncrement;

  late int fetalKickCount;
  late bool hiccupRhythm;

  @enumerated
  late MovementQuality movementQuality;

  late bool lighteningIndicator;
  late DateTime timestamp;

  @Enumerated(EnumType.ordinal)
  late SyncStatus syncStatus;
}

enum MovementQuality { sharpJabs, subtleSwishes }

/// Sensory & Neurological Perception
@collection
class SensoryRecord {
  Id id = Isar.autoIncrement;

  late List<String> visualField;

  @enumerated
  late HeadacheLocation headacheLocation;

  late int airHungerScore;
  late DateTime timestamp;

  @Enumerated(EnumType.ordinal)
  late SyncStatus syncStatus;
}

enum HeadacheLocation { forehead, baseOfNeck, none }

/// Excretory & Secretory Vitals
@collection
class ExcretoryRecord {
  Id id = Isar.autoIncrement;

  late int hydrationHue; // Store Hex integer

  @enumerated
  late FluidTactile fluidTactile;

  late DateTime timestamp;

  @Enumerated(EnumType.ordinal)
  late SyncStatus syncStatus;
}

enum FluidTactile { stickyMucosal, thinWatery }

/// Musculoskeletal "Pain Profiles"
@collection
class PainProfileRecord {
  Id id = Isar.autoIncrement;

  @enumerated
  late PainCategory painCategory;

  late int contractionDurationMs;
  late int contractionFrequencyMs;

  late DateTime timestamp;

  @Enumerated(EnumType.ordinal)
  late SyncStatus syncStatus;
}

enum PainCategory { zappingLightning, bandLikeSqueezing, none }

/// The Intuition Index (Psychological Vital)
@collection
class IntuitionRecord {
  Id id = Isar.autoIncrement;

  late int senseOfWrongnessScore;
  late int nestingSurgeScore;

  late DateTime timestamp;

  @Enumerated(EnumType.ordinal)
  late SyncStatus syncStatus;
}

/// Vision symptom type classification
enum VisionSymptomType { none, blur, scotoma, photopsia, diplopia }

/// Vision-Based Blood Pressure Estimation
@collection
class VisionBPRecord {
  Id id = Isar.autoIncrement;

  late double blurSeverity; // 0.0 to 1.0
  late bool hasScotoma; // Dark spots
  late int scotomaCount; // Number of dark spots (0-5+)
  late double photopsiaIntensity; // 0.0 to 1.0 — flashing lights
  late bool diplopiaPresent; // Double vision
  late int onsetDurationMinutes; // How long symptoms have lasted

  @enumerated
  late BPRiskCategory estimatedRisk;

  late int estimatedSystolic; // Algorithmic BP estimate
  late int estimatedDiastolic; // Algorithmic BP estimate

  late DateTime timestamp;

  @Enumerated(EnumType.ordinal)
  late SyncStatus syncStatus;
}

enum BPRiskCategory { normal, elevated, severe, critical }

/// Pitting Edema (Swelling) Tracker
@collection
class EdemaRecord {
  Id id = Isar.autoIncrement;

  @enumerated
  late PittingDepth pittingDepth;

  late DateTime timestamp;

  @Enumerated(EnumType.ordinal)
  late SyncStatus syncStatus;
}

enum PittingDepth { none, mild2mm, moderate4mm, severe8mm }
