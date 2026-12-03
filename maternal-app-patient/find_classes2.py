import os

base = 'C:/Users/tejas/AppData/Local/Pub/Cache/hosted/pub.dev/ndef_record-1.4.2/lib'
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
