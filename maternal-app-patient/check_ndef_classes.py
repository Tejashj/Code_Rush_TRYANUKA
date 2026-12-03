import os
import re

base = 'C:/Users/tejas/AppData/Local/Pub/Cache/hosted/pub.dev/nfc_manager_ndef-1.1.0/lib'
for root, dirs, files in os.walk(base):
    for f in files:
        if f.endswith('.dart'):
            with open(os.path.join(root, f), 'r', encoding='utf-8') as file:
                content = file.read()
                if 'NdefMessage' in content or 'NdefRecord' in content:
                    print(f"File: {f}")
                    # Print the class definitions in this file
                    lines = content.split('\n')
                    for line in lines:
                        if line.startswith('class '):
                            print(line)
