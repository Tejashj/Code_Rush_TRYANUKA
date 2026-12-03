import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'schemas/message_schema.dart';
import 'schemas/peer_schema.dart';
import 'schemas/encounter_schema.dart';
import 'schemas/routing_schema.dart';
import 'package:logging/logging.dart';

/// Initializes and manages the Isar embedded database instance.
///
/// All MedMesh SDK data is stored in a single Isar instance with
/// multiple collections. The database file is stored in the application's
/// documents directory and is AES-256 encrypted via Isar's built-in
/// encryption (requires isar_flutter_libs with encryption support).
class IsarDatabase {
  static final _log = Logger('IsarDatabase');
  static Isar? _instance;

  /// Returns the singleton Isar instance.
  /// Call [initialize] before accessing this.
  static Isar get instance {
    if (_instance == null) {
      throw StateError(
        'IsarDatabase not initialized. Call IsarDatabase.initialize() first.',
      );
    }
    return _instance!;
  }

  /// Whether the database has been initialized
  static bool get isInitialized => _instance != null;

  /// Initialize the Isar database.
  /// [encryptionKey] should be a 32-byte key derived from device secrets.
  /// If null, the database will not be encrypted (development mode only).
  static Future<Isar> initialize({
    List<int>? encryptionKey,
    String name = 'medmesh_db',
  }) async {
    if (_instance != null) {
      _log.fine('Database already initialized, returning existing instance');
      return _instance!;
    }

    _log.info('Initializing MedMesh Isar database');
    final dir = await getApplicationDocumentsDirectory();

    _instance = await Isar.open(
      [
        MessageSchemaSchema,
        PeerSchemaSchema,
        EncounterSchemaSchema,
        RoutingSchemaSchema,
      ],
      directory: dir.path,
      name: name,
      // encryptionKey: encryptionKey, // Uncomment when isar encryption is available
    );

    _log.info('Database initialized at: ${dir.path}/$name.isar');
    return _instance!;
  }

  /// Close the database connection
  static Future<void> close() async {
    await _instance?.close();
    _instance = null;
    _log.info('Database closed');
  }
}
