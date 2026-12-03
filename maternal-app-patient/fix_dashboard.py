import re

file_path = 'lib/features/dashboard/presentation/screens/patient_dashboard_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Replace const VitalsMonitoringScreen() with const MultiSensorScreen()
content = content.replace('const VitalsMonitoringScreen()', 'const MultiSensorScreen()')
# Or if MultiSensorScreen doesn't have a const constructor, just MultiSensorScreen()
content = content.replace('const MultiSensorScreen()', 'MultiSensorScreen()')

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print('Updated patient_dashboard_screen.dart with MultiSensorScreen')
