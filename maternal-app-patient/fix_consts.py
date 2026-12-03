import re

file_path = 'lib/features/features_hub/presentation/screens/features_hub_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Fix constant expressions that might not be const
# HospitalMapPage
content = content.replace('const HospitalMapPage()', 'HospitalMapPage()')
# VaccinationPage
content = content.replace('const VaccinationPage()', 'VaccinationPage()')
# DueDateCalculator
content = content.replace('const DueDateCalculator()', 'DueDateCalculator()')
# PrescriptionHomeScreen
content = content.replace('const PrescriptionHomeScreen()', 'PrescriptionHomeScreen()')

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print('Removed invalid const modifiers')
