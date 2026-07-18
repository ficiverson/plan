// Smoke test sin Firebase: comprueba que el tema y widgets básicos montan.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plan_app/utils/plan_colors.dart';

void main() {
  testWidgets('theme builds and renders a scaffold', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: PlanColors.theme(),
      home: const Scaffold(body: Center(child: Text('Plan'))),
    ));
    expect(find.text('Plan'), findsOneWidget);
  });
}
