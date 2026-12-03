import re

file_path = 'lib/features/dashboard/presentation/screens/patient_dashboard_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Replace the "Vitals Monitoring" title and route
content = content.replace(
    "'Vitals Monitoring'",
    "'Continuous Monitoring (IoT + AI)'"
)

# Since I previously changed MultiSensorScreen() to const VitalsMonitoringScreen() in the python script,
# I need to change the first occurrence back to MultiSensorScreen() for Continuous Monitoring.
# Wait, VitalsMonitoringScreen is imported as:
# import 'package:chiguru_app_interface/features/monitoring/presentation/screens/vitals_monitoring_screen.dart';
# In that file, the class is MultiSensorScreen! So VitalsMonitoringScreen class DOES NOT EXIST anymore. 
# Therefore I MUST replace const VitalsMonitoringScreen() with const MultiSensorScreen() everywhere!
content = content.replace("const VitalsMonitoringScreen()", "const MultiSensorScreen()")
content = content.replace("VitalsMonitoringScreen()", "const MultiSensorScreen()")

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print('Updated dashboard with Continuous Monitoring feature.')
