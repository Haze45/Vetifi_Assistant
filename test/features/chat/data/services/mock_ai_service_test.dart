import 'package:flutter_test/flutter_test.dart';
import 'package:vetifi_assistant/features/chat/data/services/mock_ai_service.dart';

void main() {
  group('MockAIService', () {
    test('Should generate valid JSON response', () async {
      final service = MockAIService(
        failureProbability: 0,
        brokenJsonProbability: 0,
      );

      final chunks = await service
          .generateResponse('Dog 3 yrs vomiting')
          .toList();

      final response = chunks.join();

      expect(response, contains('"species"'));
      expect(response, contains('"signs"'));
      expect(response, contains('"duration"'));
      expect(response.trim().endsWith('}'), isTrue);
    });

    test('Should stream multiple chunks', () async {
      final service = MockAIService(
        failureProbability: 0,
        brokenJsonProbability: 0,
      );

      final chunks = await service.generateResponse('Dog vomiting').toList();

      expect(chunks.length, greaterThan(1));
    });

    test('Should generate malformed JSON when configured', () async {
      final service = MockAIService(
        failureProbability: 0,
        brokenJsonProbability: 1,
      );

      final chunks = await service.generateResponse('Dog vomiting').toList();

      final response = chunks.join();

      expect(response.trim().endsWith('}'), isFalse);
    });

    test('Should simulate network failure when configured', () async {
      final service = MockAIService(failureProbability: 1);

      await expectLater(
        service.generateResponse('Dog vomiting').toList(),
        throwsA(isA<Exception>()),
      );
    });
  });
}
