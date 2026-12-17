import 'dart:async';
import 'dart:math';

import 'ai_service.dart';

class MockAIService implements AIService {
  final Random _random;

  final double _failureProbability;
  final double _brokenJsonProbability;

  MockAIService({
    Random? random,
    this._failureProbability = 0.20,
    this._brokenJsonProbability = 0.20,
  }) : _random = random ?? Random();

  static const List<String> _responseTemplates = [
    'The submitted veterinary note has been received. '
        'The reported information has been organized into a case summary.',

    'The case description has been processed. '
        'Some additional information may be needed to complete the record.',

    'A new case note has been received. '
        'The available details have been organized for review.',
  ];

  @override
  Stream<String> generateResponse(String prompt) async* {
    // 1. Simulate network failure.
    if (_random.nextDouble() < _failureProbability) {
      throw Exception('Network error. Please try again.');
    }

    // 2. Generate a dummy response.
    final response = _buildResponse(prompt);

    // 3. Decide whether JSON should be malformed.
    final shouldBreakJson = _random.nextDouble() < _brokenJsonProbability;

    final finalResponse = shouldBreakJson
        ? _makeBrokenJson(response)
        : response;

    // 4. Split response into small chunks.
    final chunks = _splitIntoChunks(finalResponse);

    await Future.delayed(const Duration(milliseconds: 700));

    // 6. Stream each chunk with a random delay.
    for (final chunk in chunks) {
      final delay = 30 + _random.nextInt(121);

      await Future.delayed(Duration(milliseconds: delay));

      yield chunk;
    }
  }

  String _buildResponse(String prompt) {
    final template =
        _responseTemplates[_random.nextInt(_responseTemplates.length)];

    final normalizedPrompt = prompt.toLowerCase();

    final species = normalizedPrompt.contains('cat') ? 'cat' : 'dog';

    final signs = <String>[];

    if (normalizedPrompt.contains('vomiting')) {
      signs.add('vomiting');
    }

    if (normalizedPrompt.contains('not eating')) {
      signs.add('not eating');
    }

    if (normalizedPrompt.contains('cough')) {
      signs.add('cough');
    }

    if (signs.isEmpty) {
      signs.add('information not specified');
    }

    final caseJson =
        '''
{
  "species": "$species",
  "age": "not provided",
  "signs": ${_encodeList(signs)},
  "duration": "not provided",
  "missing": ["age confirmation", "weight", "vaccination status"]
}
''';

    return '$template\n\n$caseJson';
  }

  String _encodeList(List<String> values) {
    final escaped = values.map((value) => '"$value"').join(', ');
    return '[$escaped]';
  }

  String _makeBrokenJson(String response) {
    final jsonStart = response.indexOf('{');

    if (jsonStart == -1) {
      return response;
    }

    // Remove the final closing brace to simulate truncated JSON.
    return response.substring(0, response.length - 2);
  }

  List<String> _splitIntoChunks(String response) {
    final words = response.split(' ');
    final chunks = <String>[];

    for (int i = 0; i < words.length; i++) {
      if (i == words.length - 1) {
        chunks.add(words[i]);
      } else {
        chunks.add('${words[i]} ');
      }
    }

    return chunks;
  }
}
