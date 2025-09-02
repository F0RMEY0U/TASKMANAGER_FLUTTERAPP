import 'package:flutter/material.dart';
import '../generated/l10n.dart';

class Language {
  final String name;
  final Locale locale;

  const Language({required this.name, required this.locale});
}

Future<void> showLanguageSelectionDialog(
    BuildContext context, {
      required Function(Locale) onLanguageSelected,
    }) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return LanguageSelectionDialog(
        onLanguageSelected: onLanguageSelected,
      );
    },
  );
}

class LanguageSelectionDialog extends StatefulWidget {
  final Function(Locale) onLanguageSelected;

  const LanguageSelectionDialog({
    super.key,
    required this.onLanguageSelected,
  });

  @override
  State<LanguageSelectionDialog> createState() =>
      _LanguageSelectionDialogState();
}

class _LanguageSelectionDialogState extends State<LanguageSelectionDialog> {
  late Locale _currentLocale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _currentLocale = Localizations.localeOf(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final List<Language> supportedLanguages = [
      Language(name: S.of(context).english, locale: const Locale('en')),
      Language(name: S.of(context).russian, locale: const Locale('ru')),
      Language(name: S.of(context).ukrainian, locale: const Locale('uk')),
    ];

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              S.of(context).language,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            Card(
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0),
              ),
              elevation: 0,
              color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
              child: Column(
                // Use a loop to build the list with dividers
                children: List.generate(supportedLanguages.length, (index) {
                  final language = supportedLanguages[index];
                  final isSelected =
                      _currentLocale.languageCode == language.locale.languageCode;
                  return Column(
                    children: [
                      ListTile(
                        title: Text(language.name),
                        trailing: isSelected
                            ? Icon(Icons.check_circle,
                            color: theme.colorScheme.primary)
                            : null,
                        onTap: () {
                          widget.onLanguageSelected(language.locale);
                        },
                      ),
                      if (index < supportedLanguages.length - 1)
                        const Divider(
                          height: 1,
                          thickness: 1,
                          indent: 16,
                          endIndent: 16,
                        ),
                    ],
                  );
                }),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}