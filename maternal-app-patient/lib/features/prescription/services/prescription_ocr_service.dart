import 'package:chiguru_app_interface/core/services/ai_gateway_client.dart';

/// Optional online enhancer for prescription / clinical document OCR.
/// Calls `/api/v1/ocr/parse-clinical-doc` via [AiGatewayClient] (4s timeout)
/// and falls back cleanly when offline or unreachable.
class PrescriptionOcrService {
  PrescriptionOcrService._();
  static final PrescriptionOcrService instance = PrescriptionOcrService._();

  /// Attempts online clinical document parsing via [AiGatewayClient].
  /// Returns `null` immediately on timeout or network failure so callers
  /// fall back to their existing on-device / Gemini pipeline.
  Future<Map<String, dynamic>?> tryGatewayParse(
    String extractedText, {
    String? patientId,
    AiGatewayClient? gatewayClient,
  }) async {
    final result = await (gatewayClient ?? AiGatewayClient.instance)
        .parseClinicalDocument(
      extractedText: extractedText,
      documentType: 'prescription',
      patientId: patientId,
    );
    if (result == null) return null;
    if (result['medications'] == null && result['general_advice'] == null) {
      return null;
    }
    return result;
  }

  /// Lightweight deterministic offline fallback for common maternal
  /// prescription keywords when both Gateway and Gemini are offline.
  Map<String, dynamic> parseOfflineRuleFallback(String extractedText) {
    final lower = extractedText.toLowerCase();
    final meds = <Map<String, String>>[];

    void addIfMatched(
      List<String> keywords,
      String name,
      String usage,
      String safety,
    ) {
      if (keywords.any(lower.contains)) {
        meds.add({
          'name': name,
          'usage': usage,
          'pregnancy_safety': safety,
        });
      }
    }

    addIfMatched(
      ['ifa', 'ferrous', 'iron', 'folic'],
      'Iron & Folic Acid (IFA)',
      'Maternal anemia prophylaxis and hemoglobin support',
      'Recommended and safe during pregnancy per MoHFW ANC guidelines.',
    );
    addIfMatched(
      ['calcium', 'calci'],
      'Calcium + Vitamin D3',
      'Preeclampsia prophylaxis and maternal bone health',
      'Safe and recommended in 2nd and 3rd trimester.',
    );
    addIfMatched(
      ['labetalol', 'nifedipine', 'methyldopa'],
      'Antihypertensive (Labetalol / Methyldopa / Nifedipine)',
      'Blood pressure control in gestational hypertension / preeclampsia',
      'Standard pregnancy-compatible antihypertensive; monitor BP closely.',
    );
    addIfMatched(
      ['metformin', 'insulin'],
      'Glycemic Therapy (Metformin / Insulin)',
      'Gestational diabetes (GDM) blood sugar control',
      'Use strictly under obstetric supervision with fasting & 2h-PP tracking.',
    );

    if (meds.isEmpty) {
      meds.add({
        'name': 'Extracted Clinical Text',
        'usage': 'Offline rule-based scan completed',
        'pregnancy_safety':
            'Verify medication safety with your PHC Medical Officer or OB/GYN.',
      });
    }

    return {
      'medications': meds,
      'general_advice':
          'Parsed offline via local clinical rules. Re-sync when online for full AI review.',
      'disclaimer':
          'Clinical Decision Support — Always verify prescriptions with a licensed physician.',
    };
  }
}
