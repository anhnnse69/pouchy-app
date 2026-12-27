import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pouchy_app/app.dart';
import 'package:pouchy_app/core/utils/money_format.dart';

void main() {
  testWidgets('boots 4-tab shell and toggles Privacy Mode masking', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: PouchyApp()));
    await tester.pumpAndSettle();

    expect(find.text('Pouchy'), findsOneWidget);
    expect(find.text('0 đ'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pumpAndSettle();

    expect(find.text(MoneyFormat.maskedVnd), findsOneWidget);
    expect(find.text('0 đ'), findsNothing);
  });
}
