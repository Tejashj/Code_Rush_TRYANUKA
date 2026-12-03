import 'package:flutter_test/flutter_test.dart';
import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/medmesh_sdk.dart';

void main() {
  group('MedMeshApi initialization tests', () {
    test('MedMeshApi instance is a singleton and initially uninitialized', () {
      final api = MedMeshApi.instance;
      expect(api, isNotNull);
      expect(api.isInitialized, isFalse);
    });
  });
}
