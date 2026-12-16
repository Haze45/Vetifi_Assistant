import 'dart:convert';

import '../models/case_details_model.dart';

class CaseDetailsParseResult {
  final String plainText;
  final CaseDetailsModel? caseDetails;

  const CaseDetailsParseResult({required this.plainText, this.caseDetails});

  bool get isSuccessful => caseDetails != null;
}

class CaseDetailsParser {
  CaseDetailsParseResult parse(String response) {
    final jsonStart = response.lastIndexOf('{');

    // No JSON object found.
    if (jsonStart == -1) {
      return CaseDetailsParseResult(plainText: response.trim());
    }

    final plainText = response.substring(0, jsonStart).trim();
    final jsonText = response.substring(jsonStart).trim();

    try {
      final decoded = jsonDecode(jsonText);

      if (decoded is! Map<String, dynamic>) {
        return CaseDetailsParseResult(plainText: response.trim());
      }

      final details = CaseDetailsModel.fromJson(decoded);

      return CaseDetailsParseResult(plainText: plainText, caseDetails: details);
    } catch (_) {
      // Broken or incomplete JSON must never crash the app.
      return CaseDetailsParseResult(plainText: response.trim());
    }
  }
}
