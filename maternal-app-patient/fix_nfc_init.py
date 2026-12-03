import re

file_path = 'lib/core/services/medmesh_integration_service.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Add import for nfc_mesh_service
import_nfc = "import 'package:chiguru_app_interface/core/services/nfc_mesh_service.dart';"
if import_nfc not in content:
    content = content.replace("import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/background/mesh_background_service.dart';", "import 'package:chiguru_app_interface/features/medmesh/medmesh_sdk/lib/src/background/mesh_background_service.dart';\n" + import_nfc)

# Initialize NFC in initialize()
init_code = '''
      // Initialize NFC Hardware (if available)
      await NfcMeshService.instance.initialize();
      NfcMeshService.instance.startNfcListening((payload) {
        debugPrint('NFC Mesh Payload injected into MedMesh Event Bus: ');
      });
'''
if 'NfcMeshService.instance.initialize()' not in content:
    content = content.replace("      await medmesh_di.configureDependencies();", "      await medmesh_di.configureDependencies();\n" + init_code)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print('Initialized NFC Service in MedMeshIntegrationService')
