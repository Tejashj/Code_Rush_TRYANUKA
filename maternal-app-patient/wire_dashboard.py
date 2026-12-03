import re

file_path = 'lib/features/dashboard/presentation/screens/patient_dashboard_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Replace the navigation target
content = content.replace('MaterialPageRoute(builder: (_) => ChiguruAnomalyAgent()),', 'MaterialPageRoute(builder: (_) => const VitalsAnomalyScreen()),')

# Add import if missing
if 'vitals_anomaly_screen.dart' not in content:
    content = content.replace('import \'package:flutter/material.dart\';', 'import \'package:flutter/material.dart\';\nimport \'package:chiguru_app_interface/features/vitals_anomaly/presentation/screens/vitals_anomaly_screen.dart\';')
else:
    # Wait, vitals_monitoring_screen might be there, let's just make sure it's added properly
    if 'features/vitals_anomaly/presentation/screens/vitals_anomaly_screen.dart' not in content:
        content = content.replace('import \'package:flutter/material.dart\';', 'import \'package:flutter/material.dart\';\nimport \'package:chiguru_app_interface/features/vitals_anomaly/presentation/screens/vitals_anomaly_screen.dart\';')

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print('Wired VitalsAnomalyScreen to PatientDashboardScreen.')
