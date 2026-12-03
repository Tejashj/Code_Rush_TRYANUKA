import 'dart:io';
import 'package:chiguru_app_interface/features/food_nutrition/core/constants/app_constants.dart';
import 'package:chiguru_app_interface/features/food_nutrition/domain/models/macro_info.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class SqliteDbDatasource {
  Database? _db;

  Future<void> init() async {
    if (_db != null) return;

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'food_nutrition.db');

    try {
      await Directory(dirname(path)).create(recursive: true);
    } catch (_) {}

    debugPrint("Copying SQLite database from assets...");
    final ByteData data = await rootBundle.load(AppConstants.databaseAssetPath);
    final List<int> bytes =
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    await File(path).writeAsBytes(bytes, flush: true);

    _db = await openDatabase(path, version: 1);
    debugPrint("SQLite Database opened at $path");
  }

  bool get isInitialized => _db != null;

  void dispose() {
    _db?.close();
    _db = null;
  }

  Future<MacroInfo?> fetchMacrosForClass(String foodClass) async {
    if (_db == null) return null;

    final List<Map<String, dynamic>> maps = await _db!.query(
      'macros',
      where: 'food_class = ?',
      whereArgs: [foodClass],
    );

    if (maps.isNotEmpty) {
      return MacroInfo.fromMap(maps.first);
    }

    if (foodClass != 'Generic_Food') {
      return fetchMacrosForClass('Generic_Food');
    }

    return null;
  }
}
