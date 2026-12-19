import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../viewmodels/auth_viewmodel.dart';
import '../l10n/app_localizations.dart';
import '../widgets/budget_settings_card.dart';
import '../widgets/custom_categories_card.dart';
import '../widgets/preferred_currency_card.dart';
import '../widgets/language_settings_card.dart';

// show budget and default currency settings
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static final _privacyPolicyUrl = Uri.https(
    'github.com',
    '/britneylu/pockit/blob/main/PRIVACY.md',
  );

  // open the public policy and show feedback if the browser cannot open it
  Future<void> _openPrivacyPolicy(BuildContext context) async {
    try {
      if (await launchUrl(
        _privacyPolicyUrl,
        mode: LaunchMode.externalApplication,
      )) {
        return;
      }
    } catch (_) {
      // the same message covers platform errors and unavailable browsers
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.text('settings.privacyOpenError'))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final text = context.l10n;
    final privacyPolicy = TextButton.icon(
      onPressed: () => _openPrivacyPolicy(context),
      icon: const Icon(Icons.open_in_new, size: 16),
      label: Text(text.text('settings.privacyPolicy')),
    );
    // explain guest storage without requiring an account
    if (auth.state.account == null) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        children: [
          Text(
            text.text('settings.title'),
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(text.text('settings.subtitle')),
          const SizedBox(height: 8),
          Text(
            '${text.text('settings.guest')} · ${text.text('settings.guestNote')}',
          ),
          const SizedBox(height: 16),
          const BudgetSettingsCard(guest: true),
          // keep guest preferences in memory only
          const PreferredCurrencyCard(),
          const LanguageSettingsCard(),
          Center(child: privacyPolicy),
        ],
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      children: [
        Text(
          text.text('settings.title'),
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(text.text('settings.subtitle')),
        const SizedBox(height: 16),
        const BudgetSettingsCard(guest: false),
        // save signed in preferences to firestore
        const PreferredCurrencyCard(),
        // custom categories are available only for signed in accounts
        const CustomCategoriesCard(),
        const LanguageSettingsCard(),
        Center(child: privacyPolicy),
      ],
    );
  }
}
