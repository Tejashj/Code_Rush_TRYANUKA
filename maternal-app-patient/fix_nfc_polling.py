import re

file_path = 'lib/core/services/nfc_mesh_service.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Make sure imports are correct
if "import 'package:nfc_manager/nfc_manager.dart';" not in content:
    content = "import 'package:nfc_manager/nfc_manager.dart';\n" + content

# Fix startSession calls to include pollingOptions
content = content.replace("await NfcManager.instance.startSession(onDiscovered: (NfcTag tag) async {", "await NfcManager.instance.startSession(pollingOptions: {NfcPollingOption.iso14443, NfcPollingOption.iso15693, NfcPollingOption.iso18092}, onDiscovered: (NfcTag tag) async {")

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print('Fixed pollingOptions')
