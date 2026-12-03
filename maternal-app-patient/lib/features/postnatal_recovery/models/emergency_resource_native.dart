import 'package:isar/isar.dart';

part 'emergency_resource.g.dart';

@collection
class EmergencyResource {
  Id id = Isar.autoIncrement;

  late String title;

  late String category; // 'crisis', 'breathing', 'cbt', 'guide'

  late String content;

  late String instructions;
}
