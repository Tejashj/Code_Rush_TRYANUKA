import re

file_path = 'pubspec.yaml'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Add translations to assets if not present
if '- assets/translations/' not in content:
    pattern = r'(\s*)- assets/images/'
    replacement = r'\1- assets/translations/\n\1- assets/images/'
    content = re.sub(pattern, replacement, content)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print('Updated pubspec.yaml assets')
