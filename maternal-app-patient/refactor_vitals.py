import re

file_path = 'lib/features/vitals_anomaly/presentation/screens/vitals_anomaly_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Rename VitalsScreen to VitalsAnomalyScreen
content = content.replace('VitalsScreen', 'VitalsAnomalyScreen')
content = content.replace('_VitalsScreenState', '_VitalsAnomalyScreenState')

# 2. Add import for global AppTheme if missing
if 'package:chiguru_app_interface/core/theme/app_theme.dart' not in content:
    content = content.replace('import \'../../ml_service.dart\';', 'import \'../../ml_service.dart\';\nimport \'package:chiguru_app_interface/core/theme/app_theme.dart\';')

# 3. Remove local AppTheme and MaternalHealthApp definitions
# Find class AppTheme { ... } and class MaternalHealthApp ... }
# Instead of complex regex, let's just comment out or replace the AppTheme class block and MaternalHealthApp block.
content = re.sub(r'class AppTheme \{.*?\n\}\n\n', '', content, flags=re.DOTALL)
content = re.sub(r'// [^\n]*Root widget[^\n]*\n// [^\n]*\n\nclass MaternalHealthApp extends StatelessWidget \{.*?\n\}\n\n', '', content, flags=re.DOTALL)

# 4. Map the local AppTheme colors to the global AppTheme colors
content = content.replace('AppTheme.primary', 'AppTheme.primary')
content = content.replace('AppTheme.accent', 'AppTheme.accent')
content = content.replace('AppTheme.danger', 'AppColors.error')
content = content.replace('AppTheme.safe', 'AppColors.success')
content = content.replace('AppTheme.warning', 'AppColors.warning')
content = content.replace('AppTheme.surface', 'AppTheme.surface')
content = content.replace('AppTheme.cardBg', 'AppTheme.surface')
content = content.replace('AppTheme.textPrimary', 'AppTheme.darkSlate')
content = content.replace('AppTheme.textSecond', 'AppTheme.textSecondary')
content = content.replace('AppTheme.border', 'AppTheme.borderBg')

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print('Refactoring complete.')
