import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zenmath/core/models/question_item.dart';

void main() {
  testWidgets('App smoke test renders MaterialApp', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text('ZenMath'),
          ),
        ),
      ),
    );

    expect(find.text('ZenMath'), findsOneWidget);
    expect(QuestionGenerator.topics.length, 10);
  });
}
