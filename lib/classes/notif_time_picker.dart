import 'package:flutter/material.dart';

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
    final types = ['минут', 'часов', 'дней', 'недель'];
    
    return Stack(
      children: [
        ListWheelScrollView.useDelegate(
          controller: controller,
          itemExtent: 50,
          useMagnifier: true,
          magnification: 1.5,
          onSelectedItemChanged: (index) {
            onTypeChanged(types[index]);
          },
          childDelegate: ListWheelChildBuilderDelegate(
            childCount: types.length,
            builder: (context, index) {
              return Center(
                child: Text(
                  types[index],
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