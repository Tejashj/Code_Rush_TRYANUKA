import os

base = 'C:/Users/tejas/AppData/Local/Pub/Cache/hosted/pub.dev/nfc_manager_ndef-1.1.0/lib'
for root, dirs, files in os.walk(base):
    for f in files:
        if f.endswith('.dart'):
            with open(os.path.join(root, f), 'r', encoding='utf-8') as file:
                content = file.read()
                if 'class NdefMessage' in content or 'NdefMessage' in content:
                    print(f"Found NdefMessage in {f}")
