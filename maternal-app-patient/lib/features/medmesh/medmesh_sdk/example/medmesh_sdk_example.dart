import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/medmesh_sdk.dart';

void main() async {
  print('MedMesh SDK Example Initialized.');

  // Access the singleton instance of the MedMeshApi
  final api = MedMeshApi.instance;
  print('API Status: isInitialized = ${api.isInitialized}');
}
