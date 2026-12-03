with open('C:/Users/tejas/AppData/Local/Pub/Cache/hosted/pub.dev/ndef_record-1.4.2/lib/ndef_record.dart', 'r', encoding='utf-8') as file:
    content = file.read()
    import re
    match = re.search(r'enum TypeNameFormat\s*\{([^}]+)\}', content)
    if match:
        print(match.group(1).strip())
