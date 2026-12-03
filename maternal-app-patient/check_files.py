import os

base = 'C:/Users/tejas/AppData/Local/Pub/Cache/hosted/pub.dev/nfc_manager-4.2.1/lib'
print('nfc_manager lib files:')
for root, _, files in os.walk(base):
    for f in files:
        print(os.path.join(root, f))
        
base_ndef = 'C:/Users/tejas/AppData/Local/Pub/Cache/hosted/pub.dev/nfc_manager_ndef-1.1.0/lib'
if os.path.exists(base_ndef):
    print('\nnfc_manager_ndef lib files:')
    for root, _, files in os.walk(base_ndef):
        for f in files:
            print(os.path.join(root, f))
