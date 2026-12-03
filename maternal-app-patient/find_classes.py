import os

base1 = 'C:/Users/tejas/AppData/Local/Pub/Cache/hosted/pub.dev/nfc_manager-4.2.1/lib'
base2 = 'C:/Users/tejas/AppData/Local/Pub/Cache/hosted/pub.dev/nfc_manager_ndef-1.1.0/lib'
bases = [base1, base2]

for base in bases:
    for root, _, files in os.walk(base):
        for f in files:
            if f.endswith('.dart'):
                with open(os.path.join(root, f), 'r', encoding='utf-8') as file:
                    content = file.read()
                    if 'class NdefMessage' in content:
                        print(f"class NdefMessage is in {os.path.join(root, f)}")
                    if 'class NdefRecord' in content:
                        print(f"class NdefRecord is in {os.path.join(root, f)}")
                    if 'enum NdefTypeNameFormat' in content:
                        print(f"enum NdefTypeNameFormat is in {os.path.join(root, f)}")
