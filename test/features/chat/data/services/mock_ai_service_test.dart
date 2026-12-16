import 'package:flutter_test/flutter_test.dart';
import 'package:vetifi_assistant/features/chat/data/services/mock_ai_service.dart';

void main() {
  group('MockAIService', () {
    late MockAIService service;

    setUp(() {
      service = MockAIService();
    });

    test('Should generate a response containing case JSON', () async {
      final chunks = await service
          .generateResponse('Dog 3 yrs vomiting')
          .toList();

      final response = chunks.join();

      expect(response, contains('"species"'));
      expect(response, contains('"signs"'));
      expect(response, contains('"duration"'));
    });

    test('Should return multiple streaming chunks', () async {
      final chunks = await service.generateResponse('Dog vomiting').toList();

      expect(chunks.length, greaterThan(1));
    });
  });
}
