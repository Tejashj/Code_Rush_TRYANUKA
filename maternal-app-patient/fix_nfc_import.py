import re

file_path = 'lib/core/services/nfc_mesh_service.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

import_tags = "import 'package:nfc_manager/platform_tags.dart';"
if import_tags not in content:
    content = content.replace("import 'package:nfc_manager/nfc_manager.dart';", "import 'package:nfc_manager/nfc_manager.dart';\n" + import_tags)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print('Added platform_tags import')
