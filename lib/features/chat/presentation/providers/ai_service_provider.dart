import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services/ai_service.dart';
import '../../data/services/mock_ai_service.dart';

final aiServiceProvider = Provider<AIService>((ref) {
  return MockAIService();
});