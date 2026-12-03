import re

file_path = 'lib/features/vitals_anomaly/presentation/screens/vitals_anomaly_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Replace Provider usage with direct instance
content = content.replace('final svc = Provider.of<MLService>(context, listen: false);', 'final svc = _mlService;')

# Insert instance into state
content = content.replace('  final _formKey = GlobalKey<FormState>();', '  final _formKey = GlobalKey<FormState>();\n  final MLService _mlService = MLService();')

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print('Refactored Provider to local instance.')
