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

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print('FeaturesHubScreen deduplication complete.')
