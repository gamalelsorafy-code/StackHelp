import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stackhelp/data.dart';
import 'package:stackhelp/main.dart';

void main() {
  testWidgets('onboarding leads to login and is persisted', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = StudyStore(await SharedPreferences.getInstance(), false);
    await store.start();
    await tester.pumpWidget(StackHelp(store: store));
    expect(find.text('Learn from real questions'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Follow your tags'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    expect(store.onboarded, isTrue);
    expect(find.byType(TextFormField), findsNWidgets(2));
  });
}
