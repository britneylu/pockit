import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../viewmodels/locale_viewmodel.dart';

// let users switch the interface language at any time
class LanguageSettingsCard extends StatelessWidget {
  const LanguageSettingsCard({super.key});

  @override
  Widget build(BuildContext context) {
    // highlight the language currently used by material app
    final locale = Localizations.localeOf(context).languageCode;
    final text = context.l10n;
    final model = context.watch<LocaleViewModel>();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        // let the selector wrap on narrow screens or with larger text
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 4,
          children: [
            Text(
              text.text('language'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SegmentedButton<String>(
              key: const Key('languageSelector'),
              segments: [
                const ButtonSegment(value: 'en', label: Text('EN')),
                ButtonSegment(value: 'zh', label: Text(text.text('chinese'))),
              ],
              selected: {locale == 'zh' ? 'zh' : 'en'},
              // send the selected language to persistent app state
              onSelectionChanged: model.saving
                  ? null
                  : (selection) => model.select(Locale(selection.first)),
            ),
            if (model.saveFailed) Text(text.text('language.saveError')),
          ],
        ),
      ),
    );
  }
}
