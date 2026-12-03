with open('C:/Users/tejas/AppData/Local/Pub/Cache/hosted/pub.dev/nfc_manager_ndef-1.1.0/lib/ndef.dart', 'r', encoding='utf-8') as file:
    lines = file.readlines()
    for i, line in enumerate(lines):
        if 'NdefMessage' in line or 'NdefRecord' in line or 'class' in line:
            print(f"{i}: {line.strip()}")
