import re

file_path = 'lib/features/features_hub/presentation/screens/features_hub_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Remove the 5 duplicated tiles
content = re.sub(r'\s*_FeatureTile\(\s*title: \'Subjective Vitals\',.*?\),\s*', '\n              ', content, flags=re.DOTALL)
content = re.sub(r'\s*_FeatureTile\(\s*title: \'Aura EPDS Assessment\',.*?\),\s*', '\n              ', content, flags=re.DOTALL)
content = re.sub(r'\s*_FeatureTile\(\s*title: \'Postnatal Recovery\',.*?\),\s*', '\n              ', content, flags=re.DOTALL)
content = re.sub(r'\s*_FeatureTile\(\s*title: \'Food Nutrition AI\',.*?\),\s*', '\n              ', content, flags=re.DOTALL)
content = re.sub(r'\s*_FeatureTile\(\s*title: \'MedMesh SOS Network\',.*?\),\s*', '\n              ', content, flags=re.DOTALL)

# Map icons
icon_map = {
    'Maternal Health Hub': 'Icons.pregnant_woman_rounded',
    'Diet & Exercise': 'Icons.fitness_center_rounded',
    'Due Date': 'Icons.calendar_month_rounded',
    'Vaccinations': 'Icons.vaccines_rounded',
    'Cycle Tracker': 'Icons.calendar_view_week_rounded',
    'Govt Schemes': 'Icons.account_balance_rounded',
    'Library & Relax': 'Icons.menu_book_rounded',
    'Vitals Monitor': 'Icons.monitor_rounded',
    'Bed Finder': 'Icons.local_hospital_rounded',
    'Prescription Scanner': 'Icons.document_scanner_rounded'
}

for title, icon in icon_map.items():
    pattern = r'(title: \'' + title + r'\',\s*)imagePath: \'[^\']+\','
    replacement = r'\1icon: ' + icon + ','
    content = re.sub(pattern, replacement, content)

# Change _FeatureTile constructor
content = content.replace('final String imagePath;', 'final IconData icon;')
content = content.replace('required this.imagePath,', 'required this.icon,')

# Replace Image.asset with Icon
img_asset_block = r'''Image\.asset\(
              imagePath,
              height: 48,
              width: 48,
              fit: BoxFit\.contain,
              errorBuilder: \(context, error, stackTrace\) \{
                return Icon\(Icons\.broken_image,
                    size: 48, color: Theme\.of\(context\)\.colorScheme\.secondary\);
              \},
            \)'''
icon_block = r'''Icon(
              icon,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            )'''
content = re.sub(img_asset_block, icon_block, content)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print('Restored icons and deduplicated.')
