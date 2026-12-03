import re

file_path = 'lib/core/services/nfc_mesh_service.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

content = content.replace("TypeNameFormat.nfcWellknown", "TypeNameFormat.wellKnown")
content = content.replace("NdefMessage([record])", "NdefMessage(records: [record])")

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print('Applied TypeNameFormat and NdefMessage syntax fixes')
