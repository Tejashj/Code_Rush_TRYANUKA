import re

file_path = 'lib/features/medmesh/patient_app/presentation/screens/home_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Add import for nfc_mesh_service
import_nfc = "import 'package:chiguru_app_interface/core/services/nfc_mesh_service.dart';"
if import_nfc not in content:
    content = content.replace("import 'package:flutter/material.dart';", "import 'package:flutter/material.dart';\n" + import_nfc)

# Add NFC UI section
nfc_section = '''
  Widget _buildNfcSection(BuildContext context, ColorScheme cs) {
    return InkWell(
      onTap: () {
        NfcMeshService.instance.startNfcBeam(
          'MEDMESH_SOS: URGENT_VITALS_SPIKE, DEVICE_ID: MESH_NODE_77', 
          context
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.purpleAccent.withOpacity(0.2), Colors.blueAccent.withOpacity(0.2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.purpleAccent.withOpacity(0.4)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.purpleAccent.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.nfc_rounded, color: Colors.purpleAccent, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'NFC Tap-to-Share',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap devices back-to-back to sync offline medical records securely.',
                    style: TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white54, size: 16),
          ],
        ),
      ),
    );
  }
'''

# Insert widget definition before closing brace
class_end_idx = content.find('class _PriorityRow')
if class_end_idx != -1:
    content = content[:class_end_idx] + nfc_section + "\n" + content[class_end_idx:]

# Insert it in the SliverList
sliver_list = '''
                  _buildNearbyDevicesSection(context, cs),
                  const SizedBox(height: 24),
                  _buildNfcSection(context, cs),
                  const SizedBox(height: 24),
                  const Divider(),
'''
content = content.replace('''
                  _buildNearbyDevicesSection(context, cs),
                  const SizedBox(height: 24),
                  const Divider(),
''', sliver_list)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print('Added NFC UI to HomeScreen')
