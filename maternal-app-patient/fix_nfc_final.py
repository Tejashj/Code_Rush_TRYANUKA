import re

file_path = 'lib/core/services/nfc_mesh_service.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

if "import 'package:ndef_record/ndef_record.dart';" not in content:
    content = content.replace("import 'package:nfc_manager/nfc_manager.dart';", "import 'package:nfc_manager/nfc_manager.dart';\nimport 'package:ndef_record/ndef_record.dart';")

content = content.replace("NdefTypeNameFormat", "TypeNameFormat")
content = content.replace("await ndef.write(message);", "await ndef.write(message: message);")

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print('Applied final 4.2.1 fixes')
