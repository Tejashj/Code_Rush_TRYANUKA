import re

file_path = 'lib/features/medmesh/patient_app/presentation/screens/home_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Add import for flutter_blue_plus
import_blue = "import 'package:flutter_blue_plus/flutter_blue_plus.dart';"
if import_blue not in content:
    content = content.replace("import 'package:flutter/material.dart';", "import 'package:flutter/material.dart';\n" + import_blue)

# Find the end of _buildPriorityStats
priority_stats_idx = content.find('  Widget _buildPriorityStats')

# Define the new widget
nearby_devices_widget = '''
  Widget _buildNearbyDevicesSection(BuildContext context, ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Nearby Devices (Offline Mesh)',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            Icon(Icons.bluetooth_searching, color: cs.primary, size: 18),
          ],
        ),
        const SizedBox(height: 12),
        StreamBuilder<List<ScanResult>>(
          stream: FlutterBluePlus.scanResults,
          initialData: const [],
          builder: (c, snapshot) {
            final results = snapshot.data ?? [];
            final namedDevices = results.where((r) => r.device.platformName.isNotEmpty).toList();
            if (namedDevices.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: cs.outlineVariant),
                ),
                child: const Center(
                  child: Text('Scanning for offline peers...', 
                    style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey)),
                ),
              );
            }
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: namedDevices.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final d = namedDevices[index].device;
                final rssi = namedDevices[index].rssi;
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: cs.primary.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: cs.primary.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.smartphone_rounded, color: cs.primary, size: 16),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(d.platformName, style: const TextStyle(fontWeight: FontWeight.bold)),
                            Text('ID: ...', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: cs.secondaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(' dBm', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: cs.onSecondaryContainer)),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
'''

# Insert after _buildPriorityStats ends (before the closing bracket of the HomeScreen class)
# We can find the end of _buildPriorityStats
class_end_idx = content.find('class _PriorityRow')
if class_end_idx != -1:
    content = content[:class_end_idx] + nearby_devices_widget + "\n" + content[class_end_idx:]

# Now add a call to _buildNearbyDevicesSection in the CustomScrollView SliverList
sliver_list = '''
                  _buildPriorityStats(context, cs, meshState),
                  const SizedBox(height: 24),
                  _buildNearbyDevicesSection(context, cs),
                  const SizedBox(height: 24),
                  const Divider(),
'''
content = content.replace('''
                  _buildPriorityStats(context, cs, meshState),
                  const SizedBox(height: 24),
                  const Divider(),
''', sliver_list)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print('Added Nearby Devices section')
