import 'package:flutter/material.dart';

/// Кнопка «Назад» в стиле нового дизайна: тонкая стрелка без подложки.
class BackArrowButton extends StatelessWidget {
  const BackArrowButton({super.key, this.color});

  final Color? color;

  /// Для `AppBar.leading`: кнопка видна, только если есть куда вернуться,
  /// как у стандартной стрелки AppBar.
  static Widget? ifCanPop(BuildContext context, {Color? color}) {
    return Navigator.canPop(context) ? BackArrowButton(color: color) : null;
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      onPressed: () => Navigator.of(context).maybePop(),
      icon: Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: color),
    );
  }
}
