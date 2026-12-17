import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vetifi_assistant/app/app.dart';

void main() {
  testWidgets('App renders title text smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: VetifiApp()));

    expect(find.text('Vetifi Assistant'), findsOneWidget);
    expect(find.text('Case Notes Assistant'), findsOneWidget);
  });
}
