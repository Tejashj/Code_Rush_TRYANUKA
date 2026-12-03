import re

file_path = 'lib/features/features_hub/presentation/screens/features_hub_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Add missing import for HospitalMapPage
import_str = "import 'package:chiguru_app_interface/features/support/presentation/screens/hosp_list.dart';"
if import_str not in content:
    content = content.replace("import 'package:chiguru_app_interface/features/support/presentation/screens/sos_screen.dart';", "import 'package:chiguru_app_interface/features/support/presentation/screens/sos_screen.dart';\n" + import_str)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print('Added HospitalMapPage import')
