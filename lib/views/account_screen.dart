import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/budget_viewmodel.dart';
import '../viewmodels/expenses_viewmodel.dart';

// keep account details and sign out controls outside settings
class AccountScreen extends StatelessWidget {
  const AccountScreen({
    super.key,
    required this.onExpenses,
    required this.onSettings,
  });

  final VoidCallback onExpenses;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final budget = context.watch<BudgetViewModel>().state;
    final expenses = context.watch<ExpensesViewModel>().state;
    // include every write that may still be syncing
    final saving =
        expenses.saving ||
        budget.saving ||
        budget.currencySaving ||
        budget.categorySaving ||
        budget.transferring;
    final loading =
        expenses.loading ||
        budget.loading ||
        budget.currencyLoading ||
        budget.categoryLoading;
    // show when cloud data needs another attempt
    final syncIssue =
        expenses.error != null ||
        budget.loadError != null ||
        budget.saveError != null ||
        budget.currencyLoadError != null ||
        budget.currencySaveError != null ||
        budget.categoryLoadError != null ||
        budget.categorySaveError != null ||
        budget.transferError != null;
    final theme = Theme.of(context);
    final text = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(text.text('account.title'))),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Center(
                  child: CircleAvatar(
                    radius: 34,
                    backgroundColor: Color(0xFFE5E5E5),
                    foregroundColor: Color(0xFF525252),
                    child: Icon(Icons.person_outline, size: 34),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  auth.state.account?.email ?? '',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 24),
                // summarize cloud storage without adding account settings here
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Semantics(
                      liveRegion: saving || syncIssue,
                      child: Row(
                        children: [
                          Icon(
                            saving || loading
                                ? Icons.sync
                                : syncIssue
                                ? Icons.cloud_off_outlined
                                : Icons.cloud_done_outlined,
                            color: syncIssue
                                ? theme.colorScheme.error
                                : theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  saving
                                      ? text.text('account.syncing')
                                      : syncIssue
                                      ? text.text('account.syncIssue')
                                      : loading
                                      ? text.text('account.loading')
                                      : text.text('account.syncOn'),
                                  style: theme.textTheme.titleSmall,
                                ),
                                const SizedBox(height: 2),
                                if (!expenses.loading && expenses.error == null)
                                  Text(
                                    text.text('account.savedCount', {
                                      'count': expenses.expenses.length,
                                      'label': text.text(
                                        expenses.expenses.length == 1
                                            ? 'home.expense'
                                            : 'home.expenses',
                                      ),
                                    }),
                                    style: theme.textTheme.bodySmall,
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // open the existing tabs from account shortcuts
                Card(
                  margin: EdgeInsets.zero,
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.receipt_long_outlined),
                        title: Text(text.text('home.viewExpenses')),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: onExpenses,
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        leading: const Icon(Icons.settings_outlined),
                        title: Text(text.text('settings')),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: onSettings,
                      ),
                    ],
                  ),
                ),
                if (auth.state.error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        text.message(auth.state.error!),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: auth.state.busy
                      ? null
                      : () => _confirmSignOut(context, auth, saving),
                  icon: const Icon(Icons.logout),
                  label: Text(
                    text.text(
                      auth.state.busy ? 'auth.wait' : 'account.signOut',
                    ),
                  ),
                ),
                if (auth.state.account != null) ...[
                  const SizedBox(height: 20),
                  const Divider(height: 1),
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: theme.colorScheme.error,
                      ),
                      onPressed: auth.state.busy || saving
                          ? null
                          : () => _confirmDelete(context, auth),
                      child: Text(text.text('account.delete')),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // confirm the account and its synced data before requesting deletion
  Future<void> _confirmDelete(BuildContext context, AuthViewModel auth) async {
    final accountId = auth.state.account?.id;
    final text = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          Icons.warning_amber_rounded,
          color: Theme.of(dialogContext).colorScheme.error,
        ),
        title: Text(text.text('account.deleteTitle')),
        content: Text(text.text('account.deleteWarning')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(text.text('cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(text.text('account.delete')),
          ),
        ],
      ),
    );
    // apply the confirmation only to the account shown in the dialog
    if (confirmed == true &&
        context.mounted &&
        accountId != null &&
        auth.state.account?.id == accountId) {
      await auth.deleteAccount();
    }
  }

  // confirm before ending the current account session
  Future<void> _confirmSignOut(
    BuildContext context,
    AuthViewModel auth,
    bool saving,
  ) async {
    final text = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(text.text('account.signOutTitle')),
        content: Text(
          saving
              ? text.text('account.signOutSyncing')
              : text.text('account.signOutQuestion'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(text.text('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(text.text('account.signOut')),
          ),
        ],
      ),
    );
    if (confirmed == true) await auth.signOut();
  }
}
