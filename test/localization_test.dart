import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pockit/app.dart';
import 'package:pockit/l10n/app_localizations.dart';
import 'package:pockit/models/currency.dart';
import 'package:pockit/repositories/budget_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_auth_service.dart';
import 'helpers/memory_expense_repository.dart';

void main() {
  test(
    'intl formats dates and currency precision for both languages',
    () async {
      const delegate = AppLocalizationsDelegate();
      final english = await delegate.load(const Locale('en'));
      final chinese = await delegate.load(const Locale('zh'));
      final date = DateTime(2026, 12, 3);

      expect(english.date(date), '12/03/2026');
      expect(chinese.date(date), '2026年12月3日');
      expect(english.expenseGroupDate(date), '12/03 Thursday');
      expect(chinese.expenseGroupDate(date), '12月3日 星期四');
      expect(english.month(date), 'December 2026');
      expect(chinese.month(date), '2026年12月');
      expect(english.amount(123456, Currency.usd), '1,234.56');
      expect(chinese.amount(1234, Currency.jpy), '1,234');
    },
  );

  testWidgets('language selection changes the app and stays saved', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      PockitApp(
        authService: FakeAuthService(account: null),
        expenseRepositoryFactory: (_) => MemoryExpenseRepository(),
        budgetRepositoryFactory: (_) => MemoryBudgetRepository(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('languageSelector')),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('简体中文'));
    await tester.pumpAndSettle();

    expect(find.text('设置'), findsOneWidget);
    expect(find.text('语言'), findsOneWidget);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('interface_language'), 'zh');
  });

  testWidgets('account language saves and applies remote changes', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'interface_language': 'en'});
    final repository = MemoryBudgetRepository();
    await tester.pumpWidget(
      PockitApp(
        authService: FakeAuthService(),
        expenseRepositoryFactory: (_) => MemoryExpenseRepository(),
        budgetRepositoryFactory: (_) => repository,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    final selector = find.byKey(const Key('languageSelector'));
    await tester.scrollUntilVisible(
      selector,
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('简体中文'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('简体中文'));
    await tester.pumpAndSettle();
    expect(find.text('设置'), findsOneWidget);
    expect(await repository.watchLanguage().first, 'zh');
    expect(
      (await SharedPreferences.getInstance()).getString('interface_language'),
      'en',
    );

    // simulate another device changing the account preference
    await repository.saveLanguage('en');
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
  });
}
