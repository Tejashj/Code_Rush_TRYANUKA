import 'package:chiguru_app_interface/core/constants/app_colors.dart';
import 'package:chiguru_app_interface/core/widgets/chiguru_clay_kit.dart';
import 'package:chiguru_app_interface/core/widgets/clinical_decision_support_banner.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/features/metabolic_tracker/services/metabolic_tracker_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MetabolicTrackerScreen extends StatefulWidget {
  const MetabolicTrackerScreen({super.key});

  @override
  State<MetabolicTrackerScreen> createState() => _MetabolicTrackerScreenState();
}

class _MetabolicTrackerScreenState extends State<MetabolicTrackerScreen> {
  final _fastingCtrl = TextEditingController(text: '92');
  final _pp1hCtrl = TextEditingController(text: '154');
  final _pp2hCtrl = TextEditingController(text: '118');
  final _tshCtrl = TextEditingController(text: '2.4');

  bool _ogtt75gFlag = false;
  double _dietAdherence = 85;
  bool _saving = false;
  List<MetabolicGlycemicLog> _logs = [];

  String get _patientId =>
      LocalAuthService.effectivePatientId ?? 'pat_malnad_001';

  @override
  void initState() {
    super.initState();
    _logs = MetabolicTrackerService.instance.getHistory(_patientId);
    _refreshFromCloud();
  }

  Future<void> _refreshFromCloud() async {
    final fetched =
        await MetabolicTrackerService.instance.fetchHistory(_patientId);
    if (!mounted) return;
    setState(() => _logs = fetched);
  }

  @override
  void dispose() {
    _fastingCtrl.dispose();
    _pp1hCtrl.dispose();
    _pp2hCtrl.dispose();
    _tshCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitLog() async {
    final fasting = double.tryParse(_fastingCtrl.text.trim());
    final pp2h = double.tryParse(_pp2hCtrl.text.trim());
    final pp1h = _pp1hCtrl.text.trim().isEmpty
        ? null
        : double.tryParse(_pp1hCtrl.text.trim());
    final tsh = _tshCtrl.text.trim().isEmpty
        ? null
        : double.tryParse(_tshCtrl.text.trim());

    if (fasting == null || pp2h == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid Fasting and 2-Hour PP glucose.'),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    final saved = await MetabolicTrackerService.instance.logReading(
      patientId: _patientId,
      fastingGlucoseMgDl: fasting,
      postprandial1hMgDl: pp1h,
      postprandial2hMgDl: pp2h,
      ogtt75gFlag: _ogtt75gFlag,
      tshMiuL: tsh,
      dietaryAdherenceScore: _dietAdherence.round(),
    );

    if (!mounted) return;
    setState(() {
      _logs = MetabolicTrackerService.instance.getHistory(_patientId);
      _saving = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Saved DIPSI/GDM log • ${saved.gdmRiskTier.displayLabel}',
        ),
        backgroundColor: _tierColor(saved.gdmRiskTier),
      ),
    );
  }

  Color _tierColor(GdmRiskTier tier) {
    switch (tier) {
      case GdmRiskTier.normal:
        return AppColors.tealAccent;
      case GdmRiskTier.borderlineDietControl:
        return Colors.orange.shade700;
      case GdmRiskTier.gdmInsulinReview:
        return Colors.red.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    final latest = _logs.isNotEmpty ? _logs.first : null;

    return ChiguruClayScaffold(
      bottomNavigationBar: const ClinicalDecisionSupportBanner(),
      appBar: AppBar(
        title: const Text(
          'DIPSI GDM & Thyroid Tracker',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh Cloud Logs',
            onPressed: _refreshFromCloud,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshFromCloud,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildDoctorOrderBanner(latest),
            const SizedBox(height: 16),
            _buildTrendChartCard(),
            const SizedBox(height: 16),
            _buildInputCard(),
            const SizedBox(height: 16),
            _buildMalnadDietGuidanceCard(),
            const SizedBox(height: 16),
            const Text(
              'Recent Glycemic & Thyroid Logs',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 8),
            ..._logs.map(_buildLogTile),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorOrderBanner(MetabolicGlycemicLog? latest) {
    return StreamBuilder<Map<String, dynamic>?>(
      stream:
          MetabolicTrackerService.instance.watchDoctorMetabolicOrder(_patientId),
      builder: (context, snapshot) {
        final order = snapshot.data;
        final hasCloudOrder = order != null &&
            (order['sbar_note'] != null || order['instruction'] != null);
        final title = hasCloudOrder
            ? 'Doctor MNT / Insulin Order'
            : (latest != null && latest.gdmRiskTier != GdmRiskTier.normal)
                ? 'Metabolic Advisory: ${latest.gdmRiskTier.displayLabel}'
                : 'DIPSI Pregnancy Target: Fasting < 95 • 2h PP < 120 mg/dL';
        final body = hasCloudOrder
            ? (order['sbar_note'] ?? order['instruction']).toString()
            : (latest != null &&
                    latest.gdmRiskTier == GdmRiskTier.gdmInsulinReview)
                ? 'Elevated glycemic spike synced to PHC doctor. Awaiting insulin / MNT titration order.'
                : 'Follow Malnad low-GI ragi & millet meal plan and log 2-hour post-meal glucose.';

        final bannerColor = hasCloudOrder
            ? Colors.indigo.shade700
            : latest != null
                ? _tierColor(latest.gdmRiskTier)
                : AppColors.tealAccent;

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: bannerColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: bannerColor.withValues(alpha: 0.35)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                hasCloudOrder
                    ? Icons.medical_information_rounded
                    : Icons.bloodtype_rounded,
                color: bannerColor,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: bannerColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      body,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.darkSlate,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTrendChartCard() {
    final ordered = _logs.reversed.toList();
    final fastingSpots = <FlSpot>[];
    final pp2hSpots = <FlSpot>[];

    for (var i = 0; i < ordered.length; i++) {
      final log = ordered[i];
      fastingSpots.add(FlSpot(i.toDouble(), log.fastingGlucoseMgDl));
      pp2hSpots.add(FlSpot(i.toDouble(), log.postprandial2hMgDl));
    }

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Glucose Trend (mg/dL)',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  'Fasting <95 | 2h PP <120',
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 180,
              child: ordered.isEmpty
                  ? const Center(child: Text('No readings yet'))
                  : LineChart(
                      LineChartData(
                        minY: 60,
                        maxY: 220,
                        gridData: const FlGridData(show: true),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 22,
                              getTitlesWidget: (v, _) {
                                final idx = v.toInt();
                                if (idx < 0 || idx >= ordered.length) {
                                  return const SizedBox.shrink();
                                }
                                return Text(
                                  DateFormat('d/M')
                                      .format(ordered[idx].recordedAt.toLocal()),
                                  style: const TextStyle(fontSize: 10),
                                );
                              },
                            ),
                          ),
                        ),
                        extraLinesData: ExtraLinesData(
                          horizontalLines: [
                            HorizontalLine(
                              y: MetabolicTrackerService.fastingLimitMgDl,
                              color: Colors.teal.withValues(alpha: 0.5),
                              strokeWidth: 1,
                              dashArray: [4, 4],
                            ),
                            HorizontalLine(
                              y: MetabolicTrackerService.pp2hLimitMgDl,
                              color: Colors.orange.withValues(alpha: 0.6),
                              strokeWidth: 1,
                              dashArray: [4, 4],
                            ),
                          ],
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: fastingSpots,
                            isCurved: true,
                            color: AppColors.tealAccent,
                            barWidth: 3,
                            dotData: const FlDotData(show: true),
                          ),
                          LineChartBarData(
                            spots: pp2hSpots,
                            isCurved: true,
                            color: Colors.deepOrange,
                            barWidth: 3,
                            dotData: const FlDotData(show: true),
                          ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 10),
            const Row(
              children: [
                _LegendDot(color: AppColors.tealAccent, label: 'Fasting'),
                SizedBox(width: 16),
                _LegendDot(color: Colors.deepOrange, label: '2h Postprandial'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Log Glycemic & Thyroid Reading',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _fastingCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Fasting (mg/dL)',
                      hintText: '< 95',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _pp1hCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: '1h PP (mg/dL)',
                      hintText: '< 180',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _pp2hCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: '2h PP (mg/dL)',
                      hintText: '< 120',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _tshCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'TSH (mIU/L)',
                      hintText: '< 3.0',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('75g DIPSI OGTT Test'),
              subtitle: const Text(
                '2-hour plasma glucose >= 140 mg/dL indicates GDM',
                style: TextStyle(fontSize: 12),
              ),
              value: _ogtt75gFlag,
              onChanged: (v) => setState(() => _ogtt75gFlag = v),
            ),
            Row(
              children: [
                const Text('Low-GI Diet Adherence:'),
                Expanded(
                  child: Slider(
                    value: _dietAdherence,
                    min: 0,
                    max: 100,
                    divisions: 10,
                    label: '${_dietAdherence.round()}%',
                    onChanged: (v) => setState(() => _dietAdherence = v),
                  ),
                ),
                Text(
                  '${_dietAdherence.round()}%',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _saving ? null : _submitLog,
                icon: _saving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.cloud_upload_rounded),
                label: Text(_saving ? 'Syncing...' : 'Save & Sync Metabolic Log'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMalnadDietGuidanceCard() {
    return Card(
      color: AppColors.accentLight,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.restaurant_menu_rounded, color: AppColors.accent),
                SizedBox(width: 8),
                Text(
                  'Malnad Low-GI Diet Guidance (MNT)',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              '• Replace white rice with 1 small Ragi Mudde or Foxtail Millet (Navane) portion per meal.\n'
              '• Pair carbs with drumstick sambar, boiled egg, or sprouted horsegram (Huruli).\n'
              '• Avoid jaggery tea, sweetened tender coconut, and bakery snacks; walk 15 mins after meals.',
              style: TextStyle(fontSize: 13, height: 1.45),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogTile(MetabolicGlycemicLog log) {
    final color = _tierColor(log.gdmRiskTier);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.14),
          child: Icon(Icons.water_drop_rounded, color: color, size: 20),
        ),
        title: Text(
          'Fasting ${log.fastingGlucoseMgDl} • 2h PP ${log.postprandial2hMgDl} mg/dL',
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Text(
          [
            DateFormat('dd MMM, hh:mm a').format(log.recordedAt.toLocal()),
            'TSH ${log.tshMiuL} mIU/L',
            if (log.ogtt75gFlag) '75g OGTT',
          ].join(' • '),
          style: const TextStyle(fontSize: 12),
        ),
        trailing: Chip(
          label: Text(
            log.gdmRiskTier.displayLabel,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: color.withValues(alpha: 0.12),
          side: BorderSide.none,
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
