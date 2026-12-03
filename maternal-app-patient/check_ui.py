file_path = 'lib/features/monitoring/presentation/screens/vitals_monitoring_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    lines = f.readlines()

start_idx = 0
for i, line in enumerate(lines):
    if 'AI Anomaly Risk' in line:
        start_idx = max(0, i - 15)
        break

for i in range(start_idx, min(len(lines), start_idx + 40)):
    print(f"{i}: {lines[i].rstrip()}")
