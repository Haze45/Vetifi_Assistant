import 'package:flutter_test/flutter_test.dart';
import 'package:vetifi_assistant/features/chat/data/services/case_details_parser.dart';

void main() {
  late CaseDetailsParser parser;

  setUp(() {
    parser = CaseDetailsParser();
  });

  group('CaseDetailsParser', () {
    test('parses valid case details JSON', () {
      const response = '''
The case note has been reviewed.

{
  "species": "dog",
  "age": "3 years",
  "signs": ["vomiting", "not eating"],
  "duration": "2 days",
  "missing": ["weight", "vaccination status"]
}
''';

      final result = parser.parse(response);

      expect(result.isSuccessful, isTrue);
      expect(result.caseDetails, isNotNull);
      expect(result.caseDetails!.species, 'dog');
      expect(result.caseDetails!.age, '3 years');
      expect(result.caseDetails!.signs, ['vomiting', 'not eating']);
      expect(result.caseDetails!.duration, '2 days');
      expect(result.caseDetails!.missing, ['weight', 'vaccination status']);
      expect(result.plainText, contains('case note has been reviewed'));
    });

    test('handles broken JSON without throwing an exception', () {
      const response = '''
The case note has been reviewed.

{
  "species": "dog",
  "age": "3 years",
  "signs": ["vomiting",
''';

      expect(() => parser.parse(response), returnsNormally);

      final result = parser.parse(response);

      expect(result.isSuccessful, isFalse);
      expect(result.caseDetails, isNull);
      expect(result.plainText.trim(), response.trim());
    });

    test('handles half-finished JSON without throwing an exception', () {
      const response = '''
The case note has been reviewed.

{
  "species": "dog",
  "age": "3 years",
  "signs": ["vomiting"],
  "duration":
''';

      expect(() => parser.parse(response), returnsNormally);

      final result = parser.parse(response);

      expect(result.isSuccessful, isFalse);
      expect(result.caseDetails, isNull);
      expect(result.plainText.trim(), response.trim());
    });
  });
}
