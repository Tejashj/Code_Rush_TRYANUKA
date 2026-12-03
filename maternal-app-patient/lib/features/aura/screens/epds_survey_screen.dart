import 'dart:async';
import 'package:chiguru_app_interface/core/services/firebase_sync_service.dart';
import 'package:chiguru_app_interface/core/services/local_auth_service.dart';
import 'package:chiguru_app_interface/core/services/supabase_service.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chiguru_app_interface/features/aura/providers/providers.dart';
import 'package:chiguru_app_interface/features/aura/models/epds_assessment.dart';
import '../theme/app_theme.dart';

class EpdsSurveyScreen extends ConsumerStatefulWidget {
  final VoidCallback? onCompleted;

  const EpdsSurveyScreen({super.key, this.onCompleted});

  @override
  ConsumerState<EpdsSurveyScreen> createState() => _EpdsSurveyScreenState();
}

class _EpdsSurveyScreenState extends ConsumerState<EpdsSurveyScreen> {
  final List<int> _answers = List.generate(10, (_) => -1);
  int _currentQuestionIndex = 0;

  final List<Map<String, dynamic>> _questions = [
    {
      'question': '1. I have been able to laugh and see the funny side of things:',
      'options': [
        'As much as I always could',
        'Not quite so much now',
        'Definitely not so much now',
        'Not at all'
      ],
      'isReverse': false, // Q1 standard (0-3)
    },
    {
      'question': '2. I have looked forward with enjoyment to things:',
      'options': [
        'As much as I ever did',
        'Rather less than I used to',
        'Definitely less than I used to',
        'Hardly at all'
      ],
      'isReverse': false, // Q2 standard (0-3)
    },
    {
      'question': '3. I have blamed myself unnecessarily when things went wrong:',
      'options': [
        'Yes, most of the time',
        'Yes, some of the time',
        'Not very often',
        'No, never'
      ],
      'isReverse': true, // Q3 reverse-scored (3-0)
    },
    {
      'question': '4. I have been anxious or worried for no good reason:',
      'options': [
        'No, not at all',
        'Hardly ever',
        'Yes, sometimes',
        'Yes, very often'
      ],
      'isReverse': false, // Q4 standard (0-3)
    },
    {
      'question': '5. I have felt scared or panicky for no very good reason:',
      'options': [
        'Yes, quite a lot',
        'Yes, sometimes',
        'No, not much',
        'No, not at all'
      ],
      'isReverse': true, // Q5 reverse-scored (3-0)
    },
    {
      'question': '6. Things have been getting on top of me:',
      'options': [
        'Yes, most of the time I haven\'t been able to cope at all',
        'Yes, sometimes I haven\'t been coping as well as usual',
        'No, most of the time I have coped quite well',
        'No, I have been coping as well as ever'
      ],
      'isReverse': true, // Q6 reverse-scored (3-0)
    },
    {
      'question': '7. I have been so unhappy that I have had difficulty sleeping:',
      'options': [
        'Yes, most of the time',
        'Yes, sometimes',
        'Not very often',
        'No, not at all'
      ],
      'isReverse': true, // Q7 reverse-scored (3-0)
    },
    {
      'question': '8. I have felt sad or miserable:',
      'options': [
        'Yes, most of the time',
        'Yes, quite often',
        'Not very often',
        'No, not at all'
      ],
      'isReverse': true, // Q8 reverse-scored (3-0)
    },
    {
      'question': '9. I have been so unhappy that I have been crying:',
      'options': [
        'Yes, most of the time',
        'Yes, quite a lot',
        'Only occasionally',
        'No, never'
      ],
      'isReverse': true, // Q9 reverse-scored (3-0)
    },
    {
      'question': '10. The thought of harming myself has occurred to me:',
      'options': [
        'Yes, quite often',
        'Sometimes',
        'Hardly ever',
        'Never'
      ],
      'isReverse': true, // Q10 reverse-scored (3-0)
    },
  ];

  int _calculateTotalScore() {
    int total = 0;
    for (int i = 0; i < 10; i++) {
      if (_answers[i] == -1) continue;
      final isReverse = _questions[i]['isReverse'] as bool;
      if (isReverse) {
        // Reverse scoring: Option 0 -> 3 points, Option 1 -> 2 points, Option 2 -> 1 point, Option 3 -> 0 points
        total += (3 - _answers[i]);
      } else {
        // Standard scoring: Option 0 -> 0 points, Option 1 -> 1 point, Option 2 -> 2 points, Option 3 -> 3 points
        total += _answers[i];
      }
    }
    return total;
  }

  void _submitSurvey() async {
    final db = ref.read(databaseServiceProvider);
    final totalScore = _calculateTotalScore();
    
    // Check Question 10 (self-harm/suicide). 
    // Option 3 is 'Never' (0 points in reverse score). Anything else (Option 0, 1, 2) scores > 0 points
    final q10SelectedOption = _answers[9];
    final q10Score = 3 - q10SelectedOption; // Reverse scored
    
    final isTriggered = (totalScore >= 13 || q10Score > 0);

    final assessment = EPDSAssessment()
      ..date = DateTime.now()
      ..answers = _answers
      ..totalScore = totalScore
      ..isEmergencyLocked = isTriggered;

    try {
      await db.saveEPDSAssessment(assessment);
      ref.invalidate(lastEPDSAssessmentProvider);

      final patientId = LocalAuthService.effectivePatientId ?? 'local_patient';
      final epdsRecord = EpdsRecord(
        id: 'epds_${DateTime.now().millisecondsSinceEpoch}',
        patientId: patientId,
        recordedByUserId: LocalAuthService.currentUserId,
        answers: List<int>.from(_answers),
        totalScore: totalScore,
        isEmergencyLocked: isTriggered,
        severity: isTriggered
            ? RiskSeverity.critical
            : (totalScore >= 10 ? RiskSeverity.high : RiskSeverity.low),
        recordedAt: DateTime.now().toUtc(),
      );
      unawaited(SupabaseClinicalSyncService.instance.syncEpdsRecord(epdsRecord));
      if (isTriggered) {
        unawaited(
          FirebaseSyncService.instance.broadcastLiveAlert(
            MedMeshEmergencyPacket(
              alertId: 'epds_sos_${DateTime.now().millisecondsSinceEpoch}',
              patientId: patientId,
              recordedByUserId: LocalAuthService.currentUserId,
              district: LocalAuthService.activePatientDistrict,
              deviceId: 'epds_screening',
              alertType: 'EPDS_CRISIS_TRIGGER',
              riskScore: 95.0,
              severity: RiskSeverity.critical,
              priorityTier: RiskSeverity.critical.priorityTier,
              notes: 'EPDS Crisis Protocol Triggered (Score: $totalScore/30)',
              recordedAt: DateTime.now().toUtc(),
            ),
          ),
        );
      }

      if (!mounted) return;

      if (isTriggered) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Crisis protocol triggered due to screening results.'),
            backgroundColor: AppTheme.coralAlert,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('EPDS Screen completed. Score: $totalScore/30.'),
            backgroundColor: AppTheme.sageGreen,
          ),
        );
      }
      if (widget.onCompleted != null) {
        widget.onCompleted!();
      } else if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save assessment: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final question = _questions[_currentQuestionIndex];
    final progress = (_currentQuestionIndex + 1) / 10;

    return Scaffold(
      backgroundColor: AppTheme.spaceDark,
      appBar: AppBar(
        title: const Text('Clinical EPDS Screening'),
        backgroundColor: AppTheme.spaceDark,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Progress Bar
              LinearProgressIndicator(
                value: progress,
                backgroundColor: AppTheme.lavenderMuted.withValues(alpha: 0.2),
                valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.lavenderPrimary),
              ),
              const SizedBox(height: 10),
              Text(
                'Question ${_currentQuestionIndex + 1} of 10',
                style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
              ),
              const SizedBox(height: 32),

              // Question Statement
              Text(
                question['question'] as String,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppTheme.textLight,
                      height: 1.4,
                    ),
              ),
              const SizedBox(height: 24),

              // Options
              Expanded(
                child: ListView.builder(
                  itemCount: 4,
                  itemBuilder: (context, index) {
                    final isSelected = _answers[_currentQuestionIndex] == index;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _answers[_currentQuestionIndex] = index;
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.lavenderPrimary.withValues(alpha: 0.1)
                              : AppTheme.surfaceDeep,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.lavenderPrimary
                                : const Color(0xFF28253B),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isSelected
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                              color: isSelected
                                  ? AppTheme.lavenderPrimary
                                  : AppTheme.textMuted,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                (question['options'] as List<String>)[index],
                                style: TextStyle(
                                  color: isSelected
                                      ? AppTheme.textLight
                                      : AppTheme.textMuted,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Controls
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentQuestionIndex > 0)
                    OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _currentQuestionIndex--;
                        });
                      },
                      child: const Text('Back'),
                    )
                  else
                    const SizedBox.shrink(),
                  
                  if (_currentQuestionIndex < 9)
                    ElevatedButton(
                      onPressed: _answers[_currentQuestionIndex] != -1
                          ? () {
                              setState(() {
                                _currentQuestionIndex++;
                              });
                            }
                          : null,
                      child: const Text('Next'),
                    )
                  else
                    ElevatedButton(
                      onPressed: _answers[_currentQuestionIndex] != -1
                          ? _submitSurvey
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.sageGreen,
                        foregroundColor: AppTheme.spaceDark,
                      ),
                      child: const Text('Submit Assessment'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
