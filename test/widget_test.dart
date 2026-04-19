import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:duemate/app.dart';

void main() {
  testWidgets('DueMate app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: DueMateApp(),
      ),
    );
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
