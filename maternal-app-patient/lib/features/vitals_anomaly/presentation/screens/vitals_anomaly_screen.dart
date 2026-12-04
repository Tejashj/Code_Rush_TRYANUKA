import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import 'package:chiguru_app_interface/core/services/firebase_sync_service.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_app_interface/features/asha/presentation/widgets/asha_cohort_banner.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import '../../ml_service.dart';
import 'package:chiguru_app_interface/core/theme/app_theme.dart';
import 'package:chiguru_app_interface/core/constants/app_colors.dart';

// ═══════════════════════════════════════════════════════════════════
// ═══════════════════════════════════════════════════════════════════
//  Main screen
// ═══════════════════════════════════════════════════════════════════

class VitalsAnomalyScreen extends StatefulWidget {
  const VitalsAnomalyScreen({super.key});
  @override
  State<VitalsAnomalyScreen> createState() => _VitalsAnomalyScreenState();
}

class _VitalsAnomalyScreenState extends State<VitalsAnomalyScreen>
    with TickerProviderStateMixin {
  // ── State ──────────────────────────────────────────────────────
  final _formKey = GlobalKey<FormState>();
  final MLService _mlService = MLService();
  bool _modelReady = false;
  bool _analyzing = false;
  AnalysisResult? _result;

  late final AnimationController _gaugeAnimCtrl;
  late final Animation<double>   _gaugeAnim;

  // ── Controllers for all 12 vitals ─────────────────────────────
  final _controllers = <String, TextEditingController>{
    'week'    : TextEditingController(),
    'sysBp'   : TextEditingController(),
    'diaBp'   : TextEditingController(),
    'hr'      : TextEditingController(),
    'spo2'    : TextEditingController(),
    'temp'    : TextEditingController(),
    'rr'      : TextEditingController(),
    'glucose' : TextEditingController(),
    'hgb'     : TextEditingController(),
    'weight'  : TextEditingController(),
    'fhr'     : TextEditingController(),
    'uprot'   : TextEditingController(),
  };

  @override
  void initState() {
    super.initState();
    _gaugeAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _gaugeAnim = CurvedAnimation(
      parent: _gaugeAnimCtrl,
      curve: Curves.easeOutCubic,
    );
    _initModel();
  }

  Future<void> _initModel() async {
    final svc = _mlService;
    try {
      await svc.init();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Model init error: $e'),
              backgroundColor: AppColors.roseAccent));
      }
      return;
    }
    if (mounted) setState(() => _modelReady = true);
  }

  @override
  void dispose() {
    for (final c in _controllers.values) { c.dispose(); }
    _gaugeAnimCtrl.dispose();
    super.dispose();
  }

  // ── Analysis ──────────────────────────────────────────────────
  Future<void> _analyze() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_modelReady) return;

    setState(() { _analyzing = true; _result = null; });

    final svc = _mlService;

    final vitals = VitalsInput(
      gestationalWeek : double.parse(_controllers['week']!.text),
      systolicBp      : double.parse(_controllers['sysBp']!.text),
      diastolicBp     : double.parse(_controllers['diaBp']!.text),
      heartRate       : double.parse(_controllers['hr']!.text),
      spO2            : double.parse(_controllers['spo2']!.text),
      temperature     : double.parse(_controllers['temp']!.text),
      respiratoryRate : double.parse(_controllers['rr']!.text),
      bloodGlucose    : double.parse(_controllers['glucose']!.text),
      hemoglobin      : double.parse(_controllers['hgb']!.text),
      bodyWeight      : double.parse(_controllers['weight']!.text),
      fetalHeartRate  : double.parse(_controllers['fhr']!.text),
      urineProtein    : double.parse(_controllers['uprot']!.text),
    );

    AnalysisResult result;
    try {
      result = svc.analyzeVitals(vitals);
    } catch (e) {
      if (mounted) {
        setState(() => _analyzing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Inference error: $e'),
              backgroundColor: AppColors.roseAccent));
      }
      return;
    }

    setState(() { _result = result; _analyzing = false; });
    // Animate gauge to new risk score
    _gaugeAnimCtrl.forward(from: 0.0);

    // Sync vitals reading to unified Supabase table for active mother
    final patientId = LocalAuthService.effectivePatientId ?? 'local_patient';
    unawaited(
      SupabaseClinicalSyncService.instance.syncVitalsReading(
        VitalsReading(
          id: 'vitals_${DateTime.now().millisecondsSinceEpoch}',
          patientId: patientId,
          recordedByUserId: LocalAuthService.currentUserId,
          gestationalWeek: vitals.gestationalWeek,
          systolicBp: vitals.systolicBp,
          diastolicBp: vitals.diastolicBp,
          heartRate: vitals.heartRate,
          spO2: vitals.spO2,
          temperature: vitals.temperature,
          respiratoryRate: vitals.respiratoryRate,
          bloodGlucose: vitals.bloodGlucose,
          hemoglobin: vitals.hemoglobin,
          bodyWeight: vitals.bodyWeight,
          fetalHeartRate: vitals.fetalHeartRate,
          urineProtein: vitals.urineProtein,
          riskScore: result.riskScore,
          rawMse: result.rawMse,
          isAnomaly: result.isAnomaly,
          severity: result.severity,
          source: 'manual',
          recordedAt: DateTime.now().toUtc(),
        ),
      ),
    );

    // Auto-trigger Cloud Firestore + Supabase emergency alert on vitals spike / elevated risk (>= 50/100)
    final isSpike = vitals.systolicBp >= 140 ||
        vitals.diastolicBp >= 90 ||
        vitals.heartRate >= 110 ||
        vitals.spO2 <= 92 ||
        result.riskScore >= 50.0;

    if (isSpike) {
      final spikeLabel = vitals.systolicBp >= 140 || vitals.diastolicBp >= 90
          ? 'Severe BP Spike (${vitals.systolicBp.toInt()}/${vitals.diastolicBp.toInt()} mmHg)'
          : (vitals.heartRate >= 110
              ? 'Tachycardia Spike (${vitals.heartRate.toInt()} bpm)'
              : 'Elevated Anomaly Risk (${result.riskScore.toStringAsFixed(0)}%)');

      FirebaseSyncService.instance.broadcastLiveAlert(
        MedMeshEmergencyPacket(
          alertId: 'va_${DateTime.now().millisecondsSinceEpoch}',
          patientId: LocalAuthService.effectivePatientId ?? 'local_patient',
          recordedByUserId: LocalAuthService.currentUserId,
          deviceId: 'vitals_anomaly_engine',
          alertType: spikeLabel,
          riskScore: result.riskScore,
          severity: result.riskScore >= 75
              ? RiskSeverity.critical
              : RiskSeverity.high,
          priorityTier: result.riskScore >= 75 ? 'P0' : 'P1',
          systolicBp: vitals.systolicBp,
          diastolicBp: vitals.diastolicBp,
          heartRate: vitals.heartRate,
          notes: '$spikeLabel (${result.riskLevelLabel})',
          recordedAt: DateTime.now().toUtc(),
        ),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.notifications_active, color: Colors.white),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '⚡ Cloud Emergency Alert Broadcasted! ($spikeLabel)',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.roseAccent,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  // ── Build ─────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Maternal Vitals Monitor',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            Text('AI-Powered Anomaly Detection · v2.0',
                style: TextStyle(fontSize: 11, color: Colors.white70)),
          ],
        ),
        actions: [
          if (!_modelReady)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(
                child: SizedBox(
                  width: 18, height: 18,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2),
                ),
              ),
            )
          else
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Icon(Icons.check_circle, color: Colors.greenAccent, size: 22),
            ),
        ],
      ),
      body: _modelReady
          ? _buildForm()
          : const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Initialising AI Model...',
                      style: TextStyle(color: AppTheme.textSecondary)),
                ],
              ),
            ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          const AshaCohortBanner(),
          // Result card (shown only after analysis)
          if (_result != null) ...[
            _ResultCard(result: _result!, gaugeAnim: _gaugeAnim),
            const SizedBox(height: 16),
          ],

          _SectionHeader(
            icon: Icons.pregnant_woman,
            label: 'Patient / Pregnancy Info',
          ),
          _VitalField(
            ctrl     : _controllers['week']!,
            label    : 'Gestational Week',
            hint     : '4 – 40 weeks',
            suffix   : 'wk',
            min      : 4,   max: 40,
            allowDec : false,
          ),
          const SizedBox(height: 6),
          _VitalField(
            ctrl   : _controllers['weight']!,
            label  : 'Body Weight',
            hint   : '45 – 95 kg (normal range)',
            suffix : 'kg',
            min    : 30,  max: 150,
          ),

          const SizedBox(height: 14),
          _SectionHeader(
            icon: Icons.favorite,
            label: 'Cardiovascular & Respiratory',
          ),
          Row(children: [
            Expanded(child: _VitalField(
              ctrl   : _controllers['sysBp']!,
              label  : 'Systolic BP',
              hint   : '90 – 120 mmHg',
              suffix : 'mmHg',
              min    : 60,   max: 220,
              allowDec: false,
            )),
            const SizedBox(width: 10),
            Expanded(child: _VitalField(
              ctrl   : _controllers['diaBp']!,
              label  : 'Diastolic BP',
              hint   : '60 – 80 mmHg',
              suffix : 'mmHg',
              min    : 40,   max: 130,
              allowDec: false,
            )),
          ]),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(child: _VitalField(
              ctrl   : _controllers['hr']!,
              label  : 'Heart Rate',
              hint   : '60 – 95 bpm',
              suffix : 'bpm',
              min    : 30,   max: 200,
              allowDec: false,
            )),
            const SizedBox(width: 10),
            Expanded(child: _VitalField(
              ctrl   : _controllers['rr']!,
              label  : 'Respiratory Rate',
              hint   : '12 – 20 br/min',
              suffix : 'br/m',
              min    : 5,    max: 60,
              allowDec: false,
            )),
          ]),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(child: _VitalField(
              ctrl   : _controllers['spo2']!,
              label  : 'SpO2',
              hint   : '95 – 100%',
              suffix : '%',
              min    : 50,   max: 100,
            )),
            const SizedBox(width: 10),
            Expanded(child: _VitalField(
              ctrl   : _controllers['temp']!,
              label  : 'Temperature',
              hint   : '36.4 – 37.5 °C',
              suffix : '°C',
              min    : 34,   max: 42,
            )),
          ]),

          const SizedBox(height: 14),
          _SectionHeader(
            icon: Icons.biotech,
            label: 'Laboratory Values',
          ),
          Row(children: [
            Expanded(child: _VitalField(
              ctrl   : _controllers['glucose']!,
              label  : 'Blood Glucose',
              hint   : '70 – 100 mg/dL',
              suffix : 'mg/dL',
              min    : 40,   max: 400,
              allowDec: false,
            )),
            const SizedBox(width: 10),
            Expanded(child: _VitalField(
              ctrl   : _controllers['hgb']!,
              label  : 'Hemoglobin',
              hint   : '10.5 – 14 g/dL',
              suffix : 'g/dL',
              min    : 4,    max: 20,
            )),
          ]),
          const SizedBox(height: 6),
          _UrineProteinField(ctrl: _controllers['uprot']!),

          const SizedBox(height: 14),
          _SectionHeader(
            icon: Icons.child_care,
            label: 'Fetal Monitoring',
          ),
          _VitalField(
            ctrl   : _controllers['fhr']!,
            label  : 'Fetal Heart Rate',
            hint   : '110 – 160 bpm (normal)',
            suffix : 'bpm',
            min    : 60,   max: 220,
            allowDec: false,
          ),

          const SizedBox(height: 24),
          _AnalyzeButton(
            analyzing  : _analyzing,
            modelReady : _modelReady,
            onPressed  : _analyze,
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
//  Reusable Widgets
// ═══════════════════════════════════════════════════════════════════

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String label;
  const _SectionHeader({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(children: [
      Icon(icon, size: 18, color: AppTheme.primary),
      const SizedBox(width: 8),
      Text(label,
          style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppTheme.darkSlate,
              letterSpacing: 0.3)),
      const SizedBox(width: 8),
      const Expanded(child: Divider(thickness: 1, color: AppTheme.borderBg)),
    ]),
  );
}

class _VitalField extends StatelessWidget {
  final TextEditingController ctrl;
  final String label, hint, suffix;
  final double min, max;
  final bool allowDec;

  const _VitalField({
    required this.ctrl,
    required this.label,
    required this.hint,
    required this.suffix,
    required this.min,
    required this.max,
    this.allowDec = true,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: TextFormField(
      controller: ctrl,
      keyboardType: TextInputType.numberWithOptions(decimal: allowDec),
      inputFormatters: [
        FilteringTextInputFormatter.allow(
            allowDec ? RegExp(r'[0-9.]') : RegExp(r'[0-9]')),
      ],
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
        suffixText: suffix,
        suffixStyle: const TextStyle(
            color: AppTheme.primary, fontWeight: FontWeight.w600),
      ),
      validator: (v) {
        if (v == null || v.isEmpty) return 'Required';
        final n = double.tryParse(v);
        if (n == null) return 'Invalid';
        if (n < min || n > max) {
          return '${min.toStringAsFixed(allowDec ? 1 : 0)}–'
              '${max.toStringAsFixed(allowDec ? 1 : 0)}';
        }
        return null;
      },
    ),
  );
}

class _UrineProteinField extends StatelessWidget {
  final TextEditingController ctrl;
  const _UrineProteinField({required this.ctrl});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: DropdownButtonFormField<String>(
      decoration: const InputDecoration(
        labelText: 'Urine Protein',
        hintText: 'Select level',
        suffixText: '0-3',
      ),
      value: ctrl.text.isEmpty ? null : ctrl.text,
      items: const [
        DropdownMenuItem(value: '0', child: Text('0 — None (-)  ')),
        DropdownMenuItem(value: '1', child: Text('1 — Trace (+/-)')),
        DropdownMenuItem(value: '2', child: Text('2 — Moderate (+)')),
        DropdownMenuItem(value: '3', child: Text('3 — Heavy (++)')),
      ],
      onChanged: (v) { if (v != null) ctrl.text = v; },
      validator: (v) => v == null ? 'Required' : null,
    ),
  );
}

class _AnalyzeButton extends StatelessWidget {
  final bool analyzing, modelReady;
  final VoidCallback onPressed;
  const _AnalyzeButton(
      {required this.analyzing,
      required this.modelReady,
      required this.onPressed});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 52,
    child: ElevatedButton.icon(
      onPressed: (analyzing || !modelReady) ? null : onPressed,
      icon: analyzing
          ? const SizedBox(
              width: 18, height: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            )
          : const Icon(Icons.analytics_outlined),
      label: Text(analyzing ? 'Analyzing...' : 'Analyze Vitals',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}

// ═══════════════════════════════════════════════════════════════════
//  Result Card with animated gauge
// ═══════════════════════════════════════════════════════════════════

class _ResultCard extends StatelessWidget {
  final AnalysisResult result;
  final Animation<double> gaugeAnim;
  const _ResultCard({required this.result, required this.gaugeAnim});

  @override
  Widget build(BuildContext context) {
    final isAnomaly = result.isAnomaly;
    final color     = isAnomaly ? AppColors.roseAccent : AppColors.tealAccent;
    final bgColor   = isAnomaly
        ? AppColors.roseAccent.withAlpha(13)
        : AppColors.tealAccent.withAlpha(13);

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 2),
        boxShadow: [
          BoxShadow(
              color: color.withAlpha(40),
              blurRadius: 12,
              offset: const Offset(0, 4)),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Icon + Title row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isAnomaly ? Icons.warning_rounded : Icons.check_circle_rounded,
                color: color, size: 32,
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  isAnomaly ? 'ANOMALY DETECTED' : 'Vitals Normal',
                  style: TextStyle(
                    color: color, fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            isAnomaly
                ? 'Seek Medical Review Immediately'
                : 'All parameters within acceptable range',
            style: const TextStyle(
                fontSize: 13, color: AppTheme.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),

          // Animated gauge
          AnimatedBuilder(
            animation: gaugeAnim,
            builder: (_, __) => _RiskGauge(
              progress: gaugeAnim.value * (result.riskScore / 100.0),
              label: '${result.riskScore.toStringAsFixed(1)}%',
              isAnomaly: isAnomaly,
            ),
          ),
          const SizedBox(height: 16),

          // Metadata row
          _MetaRow(
            items: [
              _MetaItem('Risk Score',
                  '${result.riskScore.toStringAsFixed(1)}%'),
              _MetaItem('Confidence', result.confidenceLevel),
              _MetaItem('MSE', result.rawMse.toStringAsExponential(2)),
            ],
          ),
        ],
      ),
    );
  }
}

class _RiskGauge extends StatelessWidget {
  final double progress;   // 0.0 – 1.0
  final String label;
  final bool isAnomaly;
  const _RiskGauge(
      {required this.progress, required this.label, required this.isAnomaly});

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(double.infinity, 90),
    painter: _GaugePainter(progress: progress, isAnomaly: isAnomaly),
    child: Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 48),
        child: Text(label,
            style: TextStyle(
              color: isAnomaly ? AppColors.roseAccent : AppColors.tealAccent,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            )),
      ),
    ),
  );
}

class _GaugePainter extends CustomPainter {
  final double progress;
  final bool isAnomaly;
  const _GaugePainter({required this.progress, required this.isAnomaly});

  @override
  void paint(Canvas canvas, Size size) {
    const strokeW = 14.0;
    final center  = Offset(size.width / 2, size.height * 0.75);
    final radius  = (size.width * 0.42).clamp(80.0, 140.0);
    const start   = math.pi;
    const sweep   = math.pi;

    // Background arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      start, sweep, false,
      Paint()
        ..color = AppTheme.borderBg
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW
        ..strokeCap = StrokeCap.round,
    );

    // Gradient filled arc
    final gradient = SweepGradient(
      startAngle : start,
      endAngle   : start + sweep,
      colors     : const [
        AppColors.tealAccent,
        Colors.amber,
        AppColors.roseAccent,
      ],
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      start, sweep * progress, false,
      Paint()
        ..shader = gradient.createShader(
            Rect.fromCircle(center: center, radius: radius))
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.progress != progress;
}

class _MetaRow extends StatelessWidget {
  final List<_MetaItem> items;
  const _MetaRow({required this.items});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: items,
  );
}

class _MetaItem extends StatelessWidget {
  final String title, value;
  const _MetaItem(this.title, this.value);
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(title,
          style: const TextStyle(
              fontSize: 10, color: AppTheme.textSecondary,
              letterSpacing: 0.5)),
      const SizedBox(height: 2),
      Text(value,
          style: const TextStyle(
              fontSize: 14, fontWeight: FontWeight.w700,
              color: AppTheme.darkSlate)),
    ],
  );
}
