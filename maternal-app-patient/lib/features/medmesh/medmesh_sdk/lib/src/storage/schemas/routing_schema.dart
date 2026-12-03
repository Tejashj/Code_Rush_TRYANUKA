import 'package:isar/isar.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/domain/models/routing_entry.dart';

part 'routing_schema.g.dart';

/// Isar collection for PRoPHET [RoutingEntry].
@collection
class RoutingSchema {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true)
  late String destinationDeviceId;

  late double deliveryPredictability;
  late DateTime lastUpdated;
  late int encounterCount;

  RoutingEntry toDomain() => RoutingEntry(
        destinationDeviceId: destinationDeviceId,
        deliveryPredictability: deliveryPredictability,
        lastUpdated: lastUpdated,
        encounterCount: encounterCount,
      );

  static RoutingSchema fromDomain(RoutingEntry e) {
    return RoutingSchema()
      ..destinationDeviceId = e.destinationDeviceId
      ..deliveryPredictability = e.deliveryPredictability
      ..lastUpdated = e.lastUpdated
      ..encounterCount = e.encounterCount;
  }
}
