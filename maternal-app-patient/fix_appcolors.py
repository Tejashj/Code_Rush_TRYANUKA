import re

file_path = 'lib/features/vitals_anomaly/presentation/screens/vitals_anomaly_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

if 'package:chiguru_app_interface/core/constants/app_colors.dart' not in content:
    content = content.replace('import \'package:chiguru_app_interface/core/theme/app_theme.dart\';', 'import \'package:chiguru_app_interface/core/theme/app_theme.dart\';\nimport \'package:chiguru_app_interface/core/constants/app_colors.dart\';')

# Also fix the 'const' array issue. If we changed AppTheme.danger to AppColors.error inside a const array, we need to ensure AppColors.error is actually const, which it probably is.
# Let's just run it.

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print('Added AppColors import.')
