// Web stub for sqflite symbols when compiled on non-IO platforms.

class ConflictAlgorithm {
  static const replace = ConflictAlgorithm._();
  const ConflictAlgorithm._();
}

abstract class DatabaseExecutor {
  Future<List<Map<String, dynamic>>> query(
    String table, {
    String? where,
    List<Object?>? whereArgs,
    String? orderBy,
  });

  Future<int> insert(
    String table,
    Map<String, Object?> values, {
    ConflictAlgorithm? conflictAlgorithm,
  });

  Future<int> delete(
    String table, {
    String? where,
    List<Object?>? whereArgs,
  });

  Future<void> execute(String sql);
}

class Database implements DatabaseExecutor {
  @override
  Future<int> delete(String table, {String? where, List<Object?>? whereArgs}) async => 0;

  @override
  Future<void> execute(String sql) async {}

  @override
  Future<int> insert(String table, Map<String, Object?> values,
      {ConflictAlgorithm? conflictAlgorithm}) async => 0;

  @override
  Future<List<Map<String, dynamic>>> query(String table,
          {String? where, List<Object?>? whereArgs, String? orderBy}) async =>
      [];

  Future<T> transaction<T>(Future<T> Function(DatabaseExecutor txn) action) =>
      action(this);

  Future<void> close() async {}
}

Future<String> getDatabasesPath() async => '';

Future<Database> openDatabase(
  String path, {
  int? version,
  Future<void> Function(Database db, int version)? onCreate,
}) async {
  throw UnsupportedError('Sqflite is not supported on Flutter Web.');
}
