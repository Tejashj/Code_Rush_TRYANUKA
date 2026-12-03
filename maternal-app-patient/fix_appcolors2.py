import re

file_path = 'lib/features/vitals_anomaly/presentation/screens/vitals_anomaly_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

content = content.replace('AppColors.error', 'AppColors.roseAccent')
content = content.replace('AppColors.success', 'AppColors.tealAccent')
content = content.replace('AppColors.warning', 'Colors.amber')

# ensure Colors is imported implicitly via material.dart which is already there.

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print('Fixed AppColors.')
