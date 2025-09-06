import 'package:flutter/material.dart';
import '../pages/tasks.dart';
import '../generated/l10n.dart';

class NotificationTypePicker extends StatelessWidget {
  final FixedExtentScrollController controller;
  final String initialType;
  final Function(String) onTypeChanged;

  const NotificationTypePicker({
    super.key,
    required this.controller,
    required this.initialType,
    required this.onTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final displayTypes = [S.of(context).notif_minutes, S.of(context).notif_hours, S.of(context).notif_days, S.of(context).notif_weeks];
    final logicTypes = ['минут', 'часов', 'дней', 'недель'];

    return Stack(
      children: [
        ListWheelScrollView.useDelegate(
          controller: controller,
          itemExtent: 50,
          useMagnifier: true,
          magnification: 1.5,
          onSelectedItemChanged: (index) {
            onTypeChanged(logicTypes[index]);
          },
          childDelegate: ListWheelChildBuilderDelegate(
            childCount: displayTypes.length,
            builder: (context, index) {
              return Center(
                child: Text(
                  displayTypes[index],
                  style: const TextStyle(
                    fontSize: 20,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}