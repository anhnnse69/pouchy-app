import 'package:flutter_test/flutter_test.dart';
import 'package:pouchy_app/features/onboarding/domain/starter_template.dart';

void main() {
  group('BudgetSplit503020', () {
    test('splits integer income with exact sum preservation', () {
      final split = BudgetSplit503020.fromIncome(10000001);
      expect(split.needs, 5000000);
      expect(split.wants, 3000000);
      expect(split.savings, 2000001);
      expect(split.needs + split.wants + split.savings, 10000001);
      expect(split.spendingBudget, 8000000);
    });

    test('rejects negative income', () {
      expect(() => BudgetSplit503020.fromIncome(-1), throwsArgumentError);
    });
  });

  group('StarterTemplates', () {
    test(
      'every persona includes system bundled category, jar, and 3 presets',
      () {
        for (final persona in PersonaTemplate.values) {
          final bundle = StarterTemplates.forPersona(persona);
          expect(bundle.wallets, isNotEmpty);
          expect(bundle.presets, hasLength(3));
          expect(bundle.defaultJar.targetAmount, greaterThan(0));
          expect(
            bundle.categories.any(
              (c) => c.id == StarterTemplates.bundledCategoryId && c.isSystem,
            ),
            isTrue,
          );
        }

        expect(
          StarterTemplates.forPersona(
            PersonaTemplate.student,
          ).showWeeklyEquivalent,
          isTrue,
        );
        expect(
          StarterTemplates.forPersona(
            PersonaTemplate.office,
          ).showWeeklyEquivalent,
          isFalse,
        );
      },
    );
  });
}
