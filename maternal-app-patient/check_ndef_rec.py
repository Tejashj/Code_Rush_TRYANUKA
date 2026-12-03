with open('C:/Users/tejas/AppData/Local/Pub/Cache/hosted/pub.dev/nfc_manager-4.2.1/lib/ndef_record.dart', 'r', encoding='utf-8') as file:
    content = file.read()
    if 'NdefMessage' in content:
        print('NdefMessage is in ndef_record.dart')
    if 'NdefRecord' in content:
        print('NdefRecord is in ndef_record.dart')
    if 'NdefTypeNameFormat' in content:
        print('NdefTypeNameFormat is in ndef_record.dart')
