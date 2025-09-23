import 'package:flutter/material.dart';
import '../generated/l10n.dart';
import '../services/image_utils.dart';
import '../widgets/color_picker.dart';

class DesignSettings {
  final String? backgroundImagePath;
  final Color selectedColor;
  final bool noColorSelected;

  DesignSettings({
    this.backgroundImagePath,
    required this.selectedColor,
    required this.noColorSelected,
  });
}

/// Отображает панель настроек дизайна в ModalBottomSheet.
void showDesignPanel(
    BuildContext context, {
      required DesignSettings initialSettings,
      required List<Color> colorOptions,
      required Function(DesignSettings) onSettingsChanged,
      required Function(List<Color>) onPaletteChanged,
    }) {
  showModalBottomSheet(
    context: context,
    builder: (context) {
      return DesignPanel(
        initialSettings: initialSettings,
        colorOptions: colorOptions,
        onSettingsChanged: onSettingsChanged,
        onPaletteChanged: onPaletteChanged,
      );
    },
  );
}

/// Виджет, который отображает настройки цвета и фона.
class DesignPanel extends StatefulWidget {
  final DesignSettings initialSettings;
  final List<Color> colorOptions;
  final Function(DesignSettings) onSettingsChanged;
  final Function(List<Color>) onPaletteChanged;

  const DesignPanel({
    super.key,
    required this.initialSettings,
    required this.colorOptions,
    required this.onSettingsChanged,
    required this.onPaletteChanged,
  });

  @override
  State<DesignPanel> createState() => _DesignPanelState();
}

class _DesignPanelState extends State<DesignPanel> {
  late String? _backgroundImagePath;
  late Color _selectedColor;
  late bool _noColorSelected;
  late List<Color> _colorOptions;

  final List<Color> _defaultColors = [
    Colors.blue,
    Colors.pink,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.teal,
    Colors.red,
  ];

  @override
  void initState() {
    super.initState();
    _backgroundImagePath = widget.initialSettings.backgroundImagePath;
    _selectedColor = widget.initialSettings.selectedColor;
    _noColorSelected = widget.initialSettings.noColorSelected;
    _colorOptions = List.from(widget.colorOptions);
  }

  /// Уведомляет родительский виджет об изменениях настроек.
  void _notifyParentAboutSettings() {
    widget.onSettingsChanged(
      DesignSettings(
        backgroundImagePath: _backgroundImagePath,
        selectedColor: _selectedColor,
        noColorSelected: _noColorSelected,
      ),
    );
  }

  Future<void> _pickImage() async {
    final String? path = await ImageUtils.pickAndResizeImage(
      context: context,
      maxWidth: 900,
      quality: 85,
    );
    if (path != null) {
      setState(() => _backgroundImagePath = path);
      if (mounted) {
        await ImageUtils.precacheFileImage(context, path, targetWidth: 900);
      }
      _notifyParentAboutSettings();
    }
  }

  void _pickCustomColor() async {
    final Color? pickedColor = await showColorSelectionDialog(
      context,
      initialColor: _selectedColor,
    );
    if (pickedColor != null) {
      _replaceColorInSlot(pickedColor);
    }
  }

  void _replaceColorInSlot(Color color) {
    if (_colorOptions.any((c) => c.toARGB32() == color.toARGB32())) {
      setState(() => _selectedColor = color);
      _notifyParentAboutSettings();
      return;
    }
    setState(() {
      _colorOptions.insert(0, color);
      if (_colorOptions.length > _defaultColors.length) {
        _colorOptions.removeLast();
      }
      _selectedColor = color;
    });
    widget.onPaletteChanged(_colorOptions);
    _notifyParentAboutSettings();
  }

  void _resetPalette() {
    setState(() {
      _colorOptions = List.from(_defaultColors);
      _selectedColor = _colorOptions.first;
    });
    widget.onPaletteChanged(_colorOptions);
    _notifyParentAboutSettings();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: Wrap(
        children: [
          _buildColorPicker(),
          const SizedBox(height: 8),
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: const Icon(Icons.image_outlined),
              title: Text(
                _backgroundImagePath == null
                    ? S.of(context).selectBackgroundImage
                    : S.of(context).imageSelected,
              ),
              subtitle: _backgroundImagePath != null
                  ? Text(
                _backgroundImagePath!.split('/').last,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              )
                  : null,
              trailing: _backgroundImagePath != null
                  ? IconButton(
                icon: const Icon(Icons.clear, color: Colors.red),
                onPressed: () {
                  setState(() => _backgroundImagePath = null);
                  _notifyParentAboutSettings();
                },
              )
                  : null,
              onTap: _pickImage,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColorPicker() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 16.0, right: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    S.of(context).design,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() => _noColorSelected = !_noColorSelected);
                      _notifyParentAboutSettings();
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Checkbox(
                          value: _noColorSelected,
                          onChanged: (bool? value) {
                            setState(() => _noColorSelected = value ?? false);
                            _notifyParentAboutSettings();
                          },
                        ),
                        Text(
                          S.of(context).noColor.toUpperCase(),
                          style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.bold),
                        ),
                        const Padding(padding: EdgeInsets.all(8.0)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (!_noColorSelected) ...[
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: _colorOptions.map((color) {
                    final isSelected = _selectedColor.toARGB32() == color.toARGB32();
                    return GestureDetector(
                      onTap: () {
                        setState(() => _selectedColor = color);
                        _notifyParentAboutSettings();
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(
                            color: Theme.of(context).brightness == Brightness.dark
                                ? Colors.white
                                : Colors.black,
                            width: 1.5,
                          )
                              : null,
                        ),
                        child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
                      ),
                    );
                  }).toList(),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: _pickCustomColor,
                    child: Text(S.of(context).custom, style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: _resetPalette,
                    child: Text(
                      S.of(context).reset,
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey.shade600),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}