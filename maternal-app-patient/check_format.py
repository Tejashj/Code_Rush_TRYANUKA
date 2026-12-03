with open('C:/Users/tejas/AppData/Local/Pub/Cache/hosted/pub.dev/ndef_record-1.4.2/lib/ndef_record.dart', 'r', encoding='utf-8') as file:
    lines = file.readlines()
    for line in lines:
        if 'enum' in line or 'format' in line.lower() or 'NdefTypeNameFormat' in line:
            print(line.strip())
