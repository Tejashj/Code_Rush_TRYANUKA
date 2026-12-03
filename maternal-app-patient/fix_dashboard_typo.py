import re

file_path = 'lib/features/dashboard/presentation/screens/patient_dashboard_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

content = content.replace("MultiSensorScreen()", "const VitalsMonitoringScreen()")

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print('Fixed MultiSensorScreen typo in patient_dashboard_screen.dart')
