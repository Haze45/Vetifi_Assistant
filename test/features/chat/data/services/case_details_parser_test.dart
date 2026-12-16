import 'package:flutter_test/flutter_test.dart';

import 'package:vetifi_assistant/features/chat/data/services/case_details_parser.dart';

void main() {
  late CaseDetailsParser parser;

  setUp(() {
    parser = CaseDetailsParser();
  });

  group('CaseDetailsParser', () {
    test('parses valid JSON successfully', () {
      const response = '''
The case note has been organized.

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
      expect(result.plainText, contains('case note'));
      expect(result.caseDetails!.species, 'dog');
      expect(result.caseDetails!.age, '3 years');
      expect(result.caseDetails!.signs, ['vomiting', 'not eating']);
      expect(result.caseDetails!.duration, '2 days');
      expect(result.caseDetails!.missing, ['weight', 'vaccination status']);
    });

    test('handles broken JSON without crashing', () {
      const response = '''
The case note has been organized.

{
  "species": "dog",
  "age": "3 years",
''';

      final result = parser.parse(response);

      expect(result.isSuccessful, isFalse);
      expect(result.caseDetails, isNull);
      expect(result.plainText, response.trim());
    });

    test('handles half-finished JSON without crashing', () {
      const response = '''
The case note has been organized.

{
  "species": "dog",
  "age": "3 years",
  "signs": ["vomiting"],
''';

      final result = parser.parse(response);

      expect(result.isSuccessful, isFalse);
      expect(result.caseDetails, isNull);
      expect(result.plainText, response.trim());
    });
  });
}
