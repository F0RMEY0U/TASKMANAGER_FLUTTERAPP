import 'package:flutter/material.dart';

Future<DateTime?> showStyledDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
}) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  return showDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: firstDate,
    lastDate: lastDate,
    builder: (context, child) {
      // This builder wraps the default Date Picker with a custom theme.
      return Theme(
        data: theme.copyWith(
          // Apply custom colors that match the app's theme.
          colorScheme: theme.colorScheme.copyWith(
            primary: theme.colorScheme.primary, // Color for selected day
            onPrimary:
            theme.colorScheme.onPrimary, // Text color on selected day
            surface: isDark
                ? theme.cardColor
                : theme
                .scaffoldBackgroundColor, // Background of the date picker
            onSurface:
            theme.colorScheme.onSurface, // Color for text (days, months)
          ),
          // Style the dialog itself with rounded corners.
          dialogTheme: DialogThemeData(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24.0),
            ),
            backgroundColor: isDark
                ? theme.cardColor
                : theme.scaffoldBackgroundColor, // Dialog background
          ),
          // Fine-tune button styles.
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.primary, // OK/Cancel button text color
              textStyle: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        child: child!,
      );
    },
  );
}