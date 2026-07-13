// Widget test for the shared PillButton. It needs no Firebase, so it runs fast
// and proves the button renders its label and swaps to a spinner while loading.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bridge/core/widgets.dart';

void main() {
  testWidgets('PillButton shows its label, and a spinner while loading', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: PillButton(label: 'Log in'))),
    );
    expect(find.text('Log in'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: PillButton(label: 'Log in', loading: true))),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
