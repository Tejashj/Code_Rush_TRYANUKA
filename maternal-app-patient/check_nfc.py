import os

base = 'C:/Users/tejas/AppData/Local/Pub/Cache/hosted/pub.dev'
if os.path.exists(base):
    dirs = [d for d in os.listdir(base) if d.startswith('nfc_manager')]
    if dirs:
        lib_path = os.path.join(base, dirs[-1], 'lib')
        print(f"nfc_manager found at {lib_path}")
        print("Files:")
        for f in os.listdir(lib_path):
            print(f)
        
        # Check platform_tags.dart
        pt = os.path.join(lib_path, 'platform_tags.dart')
        if os.path.exists(pt):
            with open(pt, 'r') as f:
                if 'class Ndef' in f.read():
                    print("Ndef found in platform_tags.dart")
