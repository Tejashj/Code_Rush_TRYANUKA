with open('C:/Users/tejas/AppData/Local/Pub/Cache/hosted/pub.dev/nfc_manager_ndef-1.1.0/lib/src/ndef.dart', 'r', encoding='utf-8') as file:
    lines = file.readlines()
    for line in lines:
        if 'write(' in line:
            print(line.strip())
