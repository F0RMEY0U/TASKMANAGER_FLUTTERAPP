import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

void showDesignPanel(
  BuildContext context, {
  required DesignSettings initialSettings,
  required List<Color> colorOptions,
  required Function(DesignSettings) onSettingsChanged,
  required Function(List<Color>) onPaletteChanged,
  bool allowImagePicker = true,
  bool allowNoColor = true,
}) {
  showModalBottomSheet(
    context: context,
    builder: (context) {
      return DesignPanel(
        initialSettings: initialSettings,
        colorOptions: colorOptions,
        onSettingsChanged: onSettingsChanged,
        onPaletteChanged: onPaletteChanged,
        allowImagePicker: allowImagePicker,
        allowNoColor: allowNoColor,
      );
    },
  );
}

class DesignPanel extends StatefulWidget {
  final DesignSettings initialSettings;
  final List<Color> colorOptions;
  final Function(DesignSettings) onSettingsChanged;
  final Function(List<Color>) onPaletteChanged;
  final bool allowImagePicker;
  final bool allowNoColor;

  const DesignPanel({
    super.key,
    required this.initialSettings,
    required this.colorOptions,
    required this.onSettingsChanged,
    required this.onPaletteChanged,
    this.allowImagePicker = true,
    this.allowNoColor = true,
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

    if (!mounted) return;

    if (path != null) {
      setState(() => _backgroundImagePath = path);
      await ImageUtils.precacheFileImage(context, path, targetWidth: 900);
      _notifyParentAboutSettings();
    }
  }

  void _pickCustomColor() async {
    final Color? pickedColor = await showColorSelectionDialog(
      context,
      initialColor: _selectedColor,
    );

    if (!mounted) return;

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
          _buildColorPicker(),
          if (widget.allowImagePicker) ...[
            const SizedBox(height: 8),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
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
        ],
      ),
    );
  }

  Widget _buildColorPicker() {
    if (_colorOptions.isEmpty) {
      return const SizedBox.shrink();
    }
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme
                            .of(context)
                            .colorScheme
                            .primary
                            .withAlpha(25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.palette,
                        color: Theme
                            .of(context)
                            .colorScheme
                            .primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      S
                          .of(context)
                          .design,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                if (widget.allowNoColor)
                  AnimatedScale(
                    scale: _noColorSelected ? 1.05 : 1.0,
                    duration: const Duration(milliseconds: 200),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _noColorSelected = !_noColorSelected;
                          _notifyParentAboutSettings();
                        });
                        HapticFeedback.lightImpact();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _noColorSelected
                              ? Theme.of(context).colorScheme.primary.withAlpha(25)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _noColorSelected
                                ? Theme.of(context).colorScheme.primary
                                : Colors.grey.shade300,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: _noColorSelected
                                    ? Theme.of(context).colorScheme.primary
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(3),
                                border: Border.all(
                                  color: _noColorSelected
                                      ? Theme.of(context).colorScheme.primary
                                      : Colors.grey.shade400,
                                ),
                              ),
                              child: _noColorSelected
                                  ? const Icon(
                                      Icons.check,
                                      color: Colors.white,
                                      size: 12,
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              S.of(context).noColor.toUpperCase(),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return SizeTransition(
                  sizeFactor: CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeInOutCubic,
                  ),
                  axisAlignment: -1.0,
                  child: child,
                );
              },
              child: !_noColorSelected
                  ? Column(
                key: const ValueKey('color-picker-content'),
                children: [
                  const SizedBox(height: 20),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme
                          .of(context)
                          .brightness == Brightness.dark
                          ? Colors.grey.shade800.withAlpha(80)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: _colorOptions
                          .asMap()
                          .entries
                          .map((entry) {
                        final index = entry.key;
                        final color = entry.value;
                        final isSelected = _selectedColor.toARGB32() == color.toARGB32();
                        return GestureDetector(
                          onTap: () {
                            setState(() => _selectedColor = color);
                            HapticFeedback.selectionClick();
                            _notifyParentAboutSettings();
                          },
                          child: AnimatedContainer(
                            duration: Duration(
                                milliseconds: 200 + (index * 50)),
                            curve: Curves.elasticOut,
                            width: isSelected ? 44 : 36,
                            height: isSelected ? 44 : 36,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: isSelected
                                  ? Border.all(
                                color: Theme
                                    .of(context)
                                    .brightness == Brightness.dark
                                    ? Colors.white
                                    : Colors.black,
                                width: 2,
                              )
                                  : null,
                            ),
                            child: AnimatedScale(
                              scale: isSelected ? 1.0 : 0.0,
                              duration: const Duration(milliseconds: 200),
                              child: isSelected
                                  ? const Icon(
                                  Icons.check, color: Colors.white, size: 20)
                                  : null,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildActionButton(
                        context,
                        icon: Icons.add,
                        label: S.of(context).custom,
                        onPressed: _pickCustomColor,
                        isPrimary: true,
                      ),
                      const SizedBox(width: 16),
                      _buildActionButton(
                        context,
                        icon: Icons.refresh,
                        label: S.of(context).reset,
                        onPressed: _resetPalette,
                        isPrimary: false,
                      ),
                    ],
                  ),
                ],
              )
                  : const SizedBox.shrink(key: ValueKey('empty')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required bool isPrimary,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onPressed();
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isPrimary
                ? Theme
                .of(context)
                .colorScheme
                .primary
                .withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isPrimary
                  ? Theme
                  .of(context)
                  .colorScheme
                  .primary
                  : Colors.grey.shade400,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: isPrimary
                    ? Theme
                    .of(context)
                    .colorScheme
                    .primary
                    : Colors.grey.shade600,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: isPrimary
                      ? Theme
                      .of(context)
                      .colorScheme
                      .primary
                      : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
