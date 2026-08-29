import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../classes/notif_strings.dart';
import '../generated/l10n.dart';
import '../notifications/notifications.dart';
import '../services/remote_backend_service.dart';
import '../services/shared_task_notification_service.dart';
import '../widgets/notif_dialog.dart';

class SharedTaskDetailsPage extends StatefulWidget {
  const SharedTaskDetailsPage({super.key, required this.taskId});

  final String taskId;

  @override
  State<SharedTaskDetailsPage> createState() => _SharedTaskDetailsPageState();
}

class _SharedTaskDetailsPageState extends State<SharedTaskDetailsPage> {
  final RemoteBackendService _service = RemoteBackendService.instance;
  final SharedTaskNotificationService _notificationService =
      SharedTaskNotificationService.instance;

  RemoteProfile? _currentProfile;
  RemoteTask? _task;
  List<RemoteProfile> _friends = const <RemoteProfile>[];
  Map<String, RemoteProfile> _profilesById = const <String, RemoteProfile>{};
  Map<String, String> _notificationSettings = const <String, String>{};
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _service.revision.addListener(_handleRevision);
    _loadData();
  }

  @override
  void dispose() {
    _service.revision.removeListener(_handleRevision);
    super.dispose();
  }

  void _handleRevision() {
    _loadData();
  }

  Future<void> _loadData({bool forceRefresh = false}) async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final currentProfile = await _service.loadCurrentProfile();
      if (currentProfile == null) {
        if (!mounted) {
          return;
        }
        setState(() {
          _currentProfile = null;
          _task = null;
          _friends = const <RemoteProfile>[];
          _profilesById = const <String, RemoteProfile>{};
          _notificationSettings = const <String, String>{};
          _isLoading = false;
          _error = S.of(context).enableSocialFeaturesForSharedTaskDetails;
        });
        return;
      }

      final profiles = await _service.fetchProfiles(forceRefresh: forceRefresh);
      final friends = await _service.fetchFriends(
        currentProfile.id,
        forceRefresh: forceRefresh,
      );
      final tasks = await _service.fetchTasks(
        currentProfile.id,
        forceRefresh: forceRefresh,
      );
      final notificationSettings = await _notificationService.loadSettings();

      RemoteTask? selectedTask;
      for (final task in tasks) {
        if (task.id == widget.taskId) {
          selectedTask = task;
          break;
        }
      }

      if (!mounted) {
        return;
      }

      setState(() {
        _currentProfile = currentProfile;
        _task = selectedTask;
        _friends = friends;
        _profilesById = {for (final profile in profiles) profile.id: profile};
        _notificationSettings = notificationSettings;
        _isLoading = false;
        _error = selectedTask == null
            ? S.of(context).sharedTaskUnavailable
            : null;
      });

      unawaited(
        _notificationService
            .syncTasks(tasks: tasks, strings: NotificationStrings.from(context))
            .catchError((_) {}),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoading = false;
        _error = '$error';
      });
    }
  }

  Future<TimeOfDay?> _showSharedDeadlineTimePicker(
    TimeOfDay initialTime,
  ) async {
    var selectedHour = initialTime.hour.toString().padLeft(2, '0');
    var selectedMinute = initialTime.minute.toString().padLeft(2, '0');

    return showDialog<TimeOfDay>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        final hourController = FixedExtentScrollController(
          initialItem: initialTime.hour,
        );
        final minuteController = FixedExtentScrollController(
          initialItem: initialTime.minute,
        );

        return StatefulBuilder(
          builder: (context, setDialogState) {
            final theme = Theme.of(context);
            final primaryColor = theme.primaryColor;

            return Dialog(
              backgroundColor: Colors.transparent,
              child: Container(
                width: 340,
                decoration: BoxDecoration(
                  color: theme.dialogBackgroundColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            primaryColor.withValues(alpha: 0.1),
                            primaryColor.withValues(alpha: 0.05),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(24),
                          topRight: Radius.circular(24),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: primaryColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.schedule_outlined,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              S.of(context).selectTime,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 32,
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Center(
                              child: Container(
                                height: 60,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      primaryColor.withValues(alpha: 0.08),
                                      primaryColor.withValues(alpha: 0.12),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: primaryColor.withValues(alpha: 0.2),
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: primaryColor.withValues(
                                        alpha: 0.1,
                                      ),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 320,
                            child: Row(
                              children: [
                                Expanded(
                                  child: ListWheelScrollView.useDelegate(
                                    controller: hourController,
                                    itemExtent: 60,
                                    useMagnifier: true,
                                    magnification: 1.3,
                                    diameterRatio: 1.8,
                                    physics: const FixedExtentScrollPhysics(),
                                    onSelectedItemChanged: (index) {
                                      HapticFeedback.selectionClick();
                                      setDialogState(() {
                                        selectedHour = (index % 24)
                                            .toString()
                                            .padLeft(2, '0');
                                      });
                                    },
                                    childDelegate: ListWheelChildLoopingListDelegate(
                                      children: List.generate(24, (index) {
                                        final hour = index.toString().padLeft(
                                          2,
                                          '0',
                                        );
                                        final isSelected = hour == selectedHour;
                                        return AnimatedContainer(
                                          duration: const Duration(
                                            milliseconds: 200,
                                          ),
                                          curve: Curves.easeOut,
                                          child: Center(
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 8,
                                                  ),
                                              decoration: isSelected
                                                  ? BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                    )
                                                  : null,
                                              child: Text(
                                                hour,
                                                style: TextStyle(
                                                  fontSize: isSelected
                                                      ? 26
                                                      : 22,
                                                  fontWeight: isSelected
                                                      ? FontWeight.w700
                                                      : FontWeight.w500,
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      }),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 50,
                                  child: Center(
                                    child: Text(
                                      ':',
                                      style: theme.textTheme.headlineMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: ListWheelScrollView.useDelegate(
                                    controller: minuteController,
                                    itemExtent: 50,
                                    useMagnifier: true,
                                    magnification: 1.3,
                                    diameterRatio: 1.8,
                                    physics: const FixedExtentScrollPhysics(),
                                    onSelectedItemChanged: (index) {
                                      HapticFeedback.selectionClick();
                                      setDialogState(() {
                                        selectedMinute = (index % 60)
                                            .toString()
                                            .padLeft(2, '0');
                                      });
                                    },
                                    childDelegate: ListWheelChildLoopingListDelegate(
                                      children: List.generate(60, (index) {
                                        final minute = index.toString().padLeft(
                                          2,
                                          '0',
                                        );
                                        final isSelected =
                                            minute == selectedMinute;
                                        return AnimatedContainer(
                                          duration: const Duration(
                                            milliseconds: 200,
                                          ),
                                          curve: Curves.easeOut,
                                          child: Center(
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 8,
                                                  ),
                                              decoration: isSelected
                                                  ? BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                    )
                                                  : null,
                                              child: Text(
                                                minute,
                                                style: TextStyle(
                                                  fontSize: isSelected
                                                      ? 26
                                                      : 22,
                                                  fontWeight: isSelected
                                                      ? FontWeight.w700
                                                      : FontWeight.w500,
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      }),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton(
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              Navigator.pop(dialogContext);
                            },
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: theme.dividerColor.withValues(
                                    alpha: 0.3,
                                  ),
                                ),
                              ),
                            ),
                            child: Text(
                              S.of(context).cancel,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: theme.textTheme.bodyLarge?.color
                                    ?.withValues(alpha: 0.8),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  primaryColor,
                                  primaryColor.withValues(alpha: 0.8),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: primaryColor.withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                Navigator.pop(
                                  dialogContext,
                                  TimeOfDay(
                                    hour: int.parse(selectedHour),
                                    minute: int.parse(selectedMinute),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.check_rounded,
                                    size: 20,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    S.of(context).done,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade600 : null,
      ),
    );
  }

  void _showError(Object error) {
    _showMessage('$error', isError: true);
  }

  bool get _canManageParticipants {
    final task = _task;
    final currentProfile = _currentProfile;
    return task != null &&
        currentProfile != null &&
        task.ownerUserId == currentProfile.id;
  }

  bool get _canLeaveTask {
    final task = _task;
    final currentProfile = _currentProfile;
    return task != null &&
        currentProfile != null &&
        task.ownerUserId != currentProfile.id;
  }

  bool _canEditTask(RemoteTask task) {
    return _service.canEditTask(task: task, currentUserId: _currentProfile?.id);
  }

  bool _canToggleTodo(RemoteTask task, RemoteTodo todo) {
    return _service.canToggleTodo(
      task: task,
      todo: todo,
      currentUserId: _currentProfile?.id,
    );
  }

  String _nameForUser(String userId) {
    if (_currentProfile?.id == userId) {
      return _currentProfile?.name ?? S.of(context).you;
    }
    return _profilesById[userId]?.name ?? S.of(context).unknownUser;
  }

  int _completedTodoCount(RemoteTask task) {
    return task.todos.where((todo) => todo.isCompleted).length;
  }

  String _formatDateTime(DateTime value) {
    return '${value.day.toString().padLeft(2, '0')}.'
        '${value.month.toString().padLeft(2, '0')}.'
        '${value.year} '
        '${value.hour.toString().padLeft(2, '0')}:'
        '${value.minute.toString().padLeft(2, '0')}';
  }

  String _statusLabel(RemoteTask task) {
    if (_service.isTaskCompleted(task)) {
      return S.of(context).completed;
    }
    if (task.date.isBefore(DateTime.now())) {
      return S.of(context).overdue;
    }
    return S.of(context).inProgress;
  }

  Color _tintedSurface(
    ThemeData theme, {
    required Color tint,
    required double tintOpacity,
    double surfaceOpacity = 1,
  }) {
    final base = theme.colorScheme.surface.withValues(alpha: surfaceOpacity);
    return Color.alphaBlend(tint.withValues(alpha: tintOpacity), base);
  }

  ({Color start, Color end, Color accent, Color chip}) _statusPalette(
    ThemeData theme,
    RemoteTask task,
  ) {
    final scheme = theme.colorScheme;
    if (_service.isTaskCompleted(task)) {
      return (
        start: _tintedSurface(
          theme,
          tint: scheme.secondary,
          tintOpacity: theme.brightness == Brightness.dark ? 0.22 : 0.12,
        ),
        end: _tintedSurface(
          theme,
          tint: scheme.primary,
          tintOpacity: theme.brightness == Brightness.dark ? 0.14 : 0.06,
          surfaceOpacity: theme.brightness == Brightness.dark ? 0.96 : 1,
        ),
        accent: scheme.secondary,
        chip: _tintedSurface(
          theme,
          tint: scheme.secondary,
          tintOpacity: theme.brightness == Brightness.dark ? 0.18 : 0.1,
        ),
      );
    }
    if (task.date.isBefore(DateTime.now())) {
      return (
        start: _tintedSurface(
          theme,
          tint: scheme.error,
          tintOpacity: theme.brightness == Brightness.dark ? 0.24 : 0.12,
        ),
        end: _tintedSurface(
          theme,
          tint: scheme.primary,
          tintOpacity: theme.brightness == Brightness.dark ? 0.1 : 0.04,
        ),
        accent: scheme.error,
        chip: _tintedSurface(
          theme,
          tint: scheme.error,
          tintOpacity: theme.brightness == Brightness.dark ? 0.18 : 0.1,
        ),
      );
    }
    return (
      start: _tintedSurface(
        theme,
        tint: theme.primaryColor,
        tintOpacity: theme.brightness == Brightness.dark ? 0.22 : 0.12,
      ),
      end: _tintedSurface(
        theme,
        tint: scheme.secondary,
        tintOpacity: theme.brightness == Brightness.dark ? 0.12 : 0.05,
      ),
      accent: theme.primaryColor,
      chip: _tintedSurface(
        theme,
        tint: theme.primaryColor,
        tintOpacity: theme.brightness == Brightness.dark ? 0.16 : 0.08,
      ),
    );
  }

  ImageProvider? _avatarProvider(String? avatarBase64) {
    if (avatarBase64 == null || avatarBase64.trim().isEmpty) {
      return null;
    }

    try {
      return MemoryImage(base64Decode(avatarBase64.trim()));
    } catch (_) {
      return null;
    }
  }

  Widget _buildAvatar(RemoteProfile? profile, {double radius = 18}) {
    final provider = _avatarProvider(profile?.avatarBase64);
    final initial = (profile?.name.isNotEmpty == true ? profile!.name[0] : '?')
        .toUpperCase();

    if (provider != null) {
      return CircleAvatar(radius: radius, backgroundImage: provider);
    }

    return CircleAvatar(
      radius: radius,
      child: Text(
        initial,
        style: TextStyle(fontSize: radius * 0.7, fontWeight: FontWeight.w800),
      ),
    );
  }

  String _notificationSettingFor(RemoteTask task) {
    return _notificationService.resolveNotificationSetting(
      task.id,
      _notificationSettings,
    );
  }

  ({int value, String type}) _parseNotificationSelection(String setting) {
    final normalized = setting
        .replaceAll('.', '')
        .replaceAll(RegExp(' +'), ' ')
        .trim();
    final parts = normalized.split(' ');
    if (parts.length >= 3) {
      final value = int.tryParse(parts[1]);
      final type = parts[2];
      if (value != null &&
          LocalNotifications.maxNotificationValues.containsKey(type)) {
        return (value: value, type: type);
      }
    }

    return (value: 1, type: 'часов');
  }

  Future<void> _configureNotifications(RemoteTask task) async {
    final effectiveSetting = _notificationSettingFor(task);
    final initialSelection = effectiveSetting.isEmpty
        ? SharedTaskNotificationService.defaultNotificationSetting
        : effectiveSetting;
    final parsed = _parseNotificationSelection(initialSelection);

    showNotificationSettingsDialog(
      context,
      initialSettings: NotificationSettingsData(
        isEnabled: effectiveSetting.isNotEmpty,
        selection: initialSelection,
        customValue: parsed.value,
        customType: parsed.type,
      ),
      onSettingsChanged: (settings) async {
        try {
          final nextSetting = settings.isEnabled ? settings.selection : '';
          await _notificationService.saveSetting(
            taskId: task.id,
            notificationSetting: nextSetting,
          );

          if (!mounted) {
            return;
          }

          setState(() {
            _notificationSettings = {
              ..._notificationSettings,
              task.id: nextSetting,
            };
          });

          await _notificationService.syncForCurrentProfile(
            strings: NotificationStrings.from(context),
          );

          if (!mounted) {
            return;
          }

          _showMessage(
            nextSetting.isEmpty
                ? S.of(context).sharedTaskNotificationsOff
                : S.of(context).sharedTaskNotificationsUpdated,
          );
        } catch (error) {
          _showError(error);
        }
      },
    );
  }

  Future<void> _toggleTodo(RemoteTask task, RemoteTodo todo, bool value) async {
    if (!_canToggleTodo(task, todo)) {
      _showMessage(S.of(context).todoUpdatePermissionDenied, isError: true);
      return;
    }

    try {
      await _service.toggleTodo(
        taskId: task.id,
        todoId: todo.id,
        isCompleted: value,
      );
      await _loadData();
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _reassignTodo(RemoteTask task, RemoteTodo todo) async {
    if (!_canEditTask(task)) {
      _showMessage(S.of(context).taskEditPermissionDenied, isError: true);
      return;
    }

    final nextUserId = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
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
                  S.of(context).reassignTodo,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                ...task.participantIds.map(
                  (userId) => ListTile(
                    leading: _buildAvatar(_profilesById[userId], radius: 16),
                    title: Text(_nameForUser(userId)),
                    trailing: todo.assignedUserId == userId
                        ? const Icon(Icons.check_circle)
                        : null,
                    onTap: () => Navigator.of(context).pop(userId),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );

    if (nextUserId == null || nextUserId == todo.assignedUserId) {
      return;
    }

    try {
      await _service.reassignTodo(
        taskId: task.id,
        todoId: todo.id,
        assignedUserId: nextUserId,
      );
      await _loadData();
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _showEditAccessSheet(RemoteTask task) async {
    final l10n = S.of(context);
    if (!_canManageParticipants) {
      _showMessage(l10n.manageEditAccessOwnerOnly, isError: true);
      return;
    }

    final selectedEditors = task.editableUserIds.toSet()..add(task.ownerUserId);

    final savedEditors = await showModalBottomSheet<Set<String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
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
                      l10n.editingAccess,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.editingAccessDescription,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...task.participantIds.map((userId) {
                      final isOwner = userId == task.ownerUserId;
                      return SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: selectedEditors.contains(userId),
                        secondary: _buildAvatar(
                          _profilesById[userId],
                          radius: 16,
                        ),
                        title: Text(_nameForUser(userId)),
                        subtitle: Text(
                          isOwner ? l10n.owner : l10n.canEditThisTask,
                        ),
                        onChanged: isOwner
                            ? null
                            : (value) {
                                setSheetState(() {
                                  if (value) {
                                    selectedEditors.add(userId);
                                  } else {
                                    selectedEditors.remove(userId);
                                  }
                                });
                              },
                      );
                    }),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () =>
                            Navigator.of(sheetContext).pop(selectedEditors),
                        child: Text(l10n.saveAccess),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (savedEditors == null) {
      return;
    }

    try {
      await _service.updateTaskEditors(
        taskId: task.id,
        editableUserIds: savedEditors
            .where((userId) => userId != task.ownerUserId)
            .toList(),
      );
      await _loadData();
      _showMessage(l10n.editingAccessUpdated);
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _editParticipants(RemoteTask task) async {
    final l10n = S.of(context);
    final currentProfile = _currentProfile;
    if (currentProfile == null) {
      return;
    }

    if (!_canManageParticipants) {
      _showMessage(l10n.editParticipantsOwnerOnly, isError: true);
      return;
    }

    final selectableProfiles = <RemoteProfile>[
      currentProfile,
      ..._friends.where((friend) => friend.id != currentProfile.id),
    ];
    final selected = task.participantIds.toSet();

    final nextSelected = await showModalBottomSheet<Set<String>>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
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
                      l10n.taskParticipants,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 14),
                    ...selectableProfiles.map(
                      (profile) => CheckboxListTile(
                        value: selected.contains(profile.id),
                        secondary: _buildAvatar(profile, radius: 16),
                        title: Text(profile.name),
                        onChanged: profile.id == task.ownerUserId
                            ? null
                            : (value) {
                                setSheetState(() {
                                  if (value == true) {
                                    selected.add(profile.id);
                                  } else {
                                    selected.remove(profile.id);
                                  }
                                });
                              },
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => Navigator.of(context).pop(selected),
                        child: Text(l10n.saveParticipants),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (nextSelected == null) {
      return;
    }

    try {
      await _service.updateParticipants(
        taskId: task.id,
        participantIds: nextSelected.toList(),
      );
      await _loadData();
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _leaveTask(RemoteTask task) async {
    final l10n = S.of(context);
    final shouldLeave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.leaveSharedTask),
          content: Text(l10n.leaveSharedTaskConfirmation(task.title)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(
                l10n.leave,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ],
        );
      },
    );

    if (shouldLeave != true) {
      return;
    }

    try {
      await _service.leaveTask(taskId: task.id);
      await _notificationService.removeTaskState(task.id);
      if (!mounted) {
        return;
      }
      _showMessage(l10n.sharedTaskLeft);
      Navigator.of(context).pop();
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _showEditTaskSheet(RemoteTask task) async {
    final l10n = S.of(context);
    if (!_canEditTask(task)) {
      _showMessage(l10n.taskEditPermissionDenied, isError: true);
      return;
    }

    final titleController = TextEditingController(text: task.title);
    final notesController = TextEditingController(text: task.notes);
    var selectedDate = task.date;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            Future<void> pickDate() async {
              final picked = await showDatePicker(
                context: context,
                initialDate: selectedDate,
                firstDate: DateTime.now().subtract(const Duration(days: 365)),
                lastDate: DateTime(2101),
              );
              if (picked == null) {
                return;
              }
              setSheetState(() {
                selectedDate = DateTime(
                  picked.year,
                  picked.month,
                  picked.day,
                  selectedDate.hour,
                  selectedDate.minute,
                );
              });
            }

            Future<void> pickTime() async {
              final picked = await _showSharedDeadlineTimePicker(
                TimeOfDay.fromDateTime(selectedDate),
              );
              if (picked == null) {
                return;
              }
              setSheetState(() {
                selectedDate = DateTime(
                  selectedDate.year,
                  selectedDate.month,
                  selectedDate.day,
                  picked.hour,
                  picked.minute,
                );
              });
            }

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                ),
                child: SingleChildScrollView(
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
                        l10n.editSharedTask,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: titleController,
                        onChanged: (_) => setSheetState(() {}),
                        decoration: InputDecoration(
                          labelText: l10n.taskName,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: notesController,
                        textInputAction: TextInputAction.done,
                        maxLines: 5,
                        decoration: InputDecoration(
                          labelText: l10n.description,
                          alignLabelWithHint: true,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: pickDate,
                              icon: const Icon(Icons.calendar_today_outlined),
                              label: Text(
                                '${selectedDate.day}.${selectedDate.month}.${selectedDate.year}',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: pickTime,
                              icon: const Icon(Icons.schedule_outlined),
                              label: Text(
                                '${selectedDate.hour.toString().padLeft(2, '0')}:${selectedDate.minute.toString().padLeft(2, '0')}',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: titleController.text.trim().isEmpty
                              ? null
                              : () async {
                                  final navigator = Navigator.of(sheetContext);
                                  try {
                                    await _service.updateTask(
                                      taskId: task.id,
                                      title: titleController.text,
                                      notes: notesController.text,
                                      date: selectedDate,
                                    );
                                    if (!mounted) {
                                      return;
                                    }
                                    navigator.pop();
                                    await _loadData();
                                    _showMessage(l10n.sharedTaskUpdated);
                                  } catch (error) {
                                    _showError(error);
                                  }
                                },
                          child: Text(l10n.saveChanges),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _showAddTodoSheet(RemoteTask task) async {
    final l10n = S.of(context);
    if (!_canEditTask(task)) {
      _showMessage(l10n.taskEditPermissionDenied, isError: true);
      return;
    }

    final titleController = TextEditingController();
    var assignedUserId = _currentProfile?.id ?? task.ownerUserId;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final theme = Theme.of(context);
            final scheme = theme.colorScheme;

            Widget buildSheetSection({
              required IconData icon,
              required String title,
              String? subtitle,
              required Widget child,
            }) {
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: theme.shadowColor.withValues(
                        alpha: theme.brightness == Brightness.dark
                            ? 0.22
                            : 0.07,
                      ),
                      blurRadius: 18,
                      offset: const Offset(0, 10),
                    ),
                  ],
                  border: Border.all(
                    color: theme.colorScheme.outlineVariant.withValues(
                      alpha: 0.38,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: _tintedSurface(
                              theme,
                              tint: scheme.primary,
                              tintOpacity: theme.brightness == Brightness.dark
                                  ? 0.24
                                  : 0.12,
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(icon, color: scheme.primary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              if (subtitle != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  subtitle,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    height: 1.3,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    child,
                  ],
                ),
              );
            }

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                ),
                child: SingleChildScrollView(
                  child: Column(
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
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(32),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              _tintedSurface(
                                theme,
                                tint: scheme.primary,
                                tintOpacity: theme.brightness == Brightness.dark
                                    ? 0.22
                                    : 0.12,
                              ),
                              _tintedSurface(
                                theme,
                                tint: scheme.secondary,
                                tintOpacity: theme.brightness == Brightness.dark
                                    ? 0.18
                                    : 0.08,
                              ),
                            ],
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.surface.withValues(
                                      alpha: theme.brightness == Brightness.dark
                                          ? 0.68
                                          : 0.86,
                                    ),
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: Icon(
                                    Icons.playlist_add_check_circle_outlined,
                                    color: scheme.primary,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.addTodoItem,
                                        style: theme.textTheme.headlineSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w900,
                                            ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        l10n.addTodoItemDescription,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: scheme.onSurfaceVariant,
                                              height: 1.35,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      buildSheetSection(
                        icon: Icons.edit_note_outlined,
                        title: l10n.todoContent,
                        subtitle: l10n.todoContentDescription,
                        child: TextField(
                          controller: titleController,
                          onChanged: (_) => setSheetState(() {}),
                          decoration: InputDecoration(
                            labelText: l10n.todoTitle,
                            hintText: l10n.todoTitleHintQa,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      buildSheetSection(
                        icon: Icons.person_search_outlined,
                        title: l10n.assignTo,
                        subtitle: l10n.assignTodoDescription,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: task.participantIds.map((userId) {
                                final isSelected = userId == assignedUserId;
                                return ChoiceChip(
                                  label: Text(_nameForUser(userId)),
                                  avatar: _buildAvatar(
                                    _profilesById[userId],
                                    radius: 12,
                                  ),
                                  selected: isSelected,
                                  showCheckmark: false,
                                  selectedColor: _tintedSurface(
                                    theme,
                                    tint: scheme.secondary,
                                    tintOpacity:
                                        theme.brightness == Brightness.dark
                                        ? 0.24
                                        : 0.12,
                                  ),
                                  backgroundColor: theme
                                      .colorScheme
                                      .surfaceContainerHighest
                                      .withValues(alpha: 0.24),
                                  labelStyle: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: isSelected
                                        ? scheme.secondary
                                        : scheme.onSurface,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  onSelected: (_) {
                                    setSheetState(() {
                                      assignedUserId = userId;
                                    });
                                  },
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 14),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surfaceContainerHighest
                                    .withValues(alpha: 0.28),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                children: [
                                  _buildAvatar(
                                    _profilesById[assignedUserId],
                                    radius: 13,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      titleController.text.trim().isEmpty
                                          ? l10n.todoAssignedTo(
                                              _nameForUser(assignedUserId),
                                            )
                                          : l10n.titledTodoAssignedTo(
                                              titleController.text.trim(),
                                              _nameForUser(assignedUserId),
                                            ),
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                            height: 1.35,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: titleController.text.trim().isEmpty
                              ? null
                              : () async {
                                  final navigator = Navigator.of(sheetContext);
                                  try {
                                    await _service.addTodo(
                                      taskId: task.id,
                                      title: titleController.text,
                                      assignedUserId: assignedUserId,
                                    );
                                    if (!mounted) {
                                      return;
                                    }
                                    navigator.pop();
                                    await _loadData();
                                    _showMessage(l10n.newTodoAdded);
                                  } catch (error) {
                                    _showError(error);
                                  }
                                },
                          icon: const Icon(Icons.add),
                          label: Text(l10n.addTodoItem),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildHero(RemoteTask task) {
    final theme = Theme.of(context);
    final completedTodos = _completedTodoCount(task);
    final ratio = task.todos.isEmpty ? 0.0 : completedTodos / task.todos.length;
    final palette = _statusPalette(theme, task);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [palette.start, palette.end],
        ),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withValues(
              alpha: theme.brightness == Brightness.dark ? 0.28 : 0.12,
            ),
            blurRadius: 24,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: palette.chip,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        _statusLabel(task),
                        style: TextStyle(
                          color: palette.accent,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      task.title,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      task.notes.isEmpty ? S.of(context).noNotes : task.notes,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.75,
                        ),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              SizedBox(
                width: 84,
                height: 84,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: ratio,
                      strokeWidth: 9,
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                      valueColor: AlwaysStoppedAnimation<Color>(palette.accent),
                    ),
                    Center(
                      child: Text(
                        '${(ratio * 100).round()}%',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: palette.accent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _buildStatChip(
                icon: Icons.schedule_outlined,
                label: _formatDateTime(task.date),
                color: palette.accent,
                backgroundColor: palette.chip,
              ),
              _buildStatChip(
                icon: Icons.person_outline_rounded,
                label: S.of(context).ownerLabel(_nameForUser(task.ownerUserId)),
                color: palette.accent,
                backgroundColor: palette.chip,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip({
    required IconData icon,
    required String label,
    required Color color,
    required Color backgroundColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(fontWeight: FontWeight.w700, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    String? subtitle,
    Widget? action,
    required Widget child,
  }) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withValues(
              alpha: theme.brightness == Brightness.dark ? 0.24 : 0.08,
            ),
            blurRadius: 20,
            offset: const Offset(0, 12),
          ),
        ],
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              if (action != null) action,
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildTodoCard(RemoteTask task, RemoteTodo todo) {
    final theme = Theme.of(context);
    final assignedProfile = _profilesById[todo.assignedUserId];
    final canEditTask = _canEditTask(task);
    final canToggleTodo = _canToggleTodo(task, todo);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(
          alpha: 0.32,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.28),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: todo.isCompleted,
            onChanged: canToggleTodo
                ? (value) => _toggleTodo(task, todo, value ?? false)
                : null,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  todo.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    decoration: todo.isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildAvatar(assignedProfile, radius: 12),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          S
                              .of(context)
                              .assignedTo(_nameForUser(todo.assignedUserId)),
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          IconButton.filledTonal(
            tooltip: S.of(context).reassignTodo,
            onPressed: canEditTask ? () => _reassignTodo(task, todo) : null,
            icon: const Icon(Icons.swap_horiz_rounded),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final task = _task;
    final theme = Theme.of(context);
    final canEditTask = task == null ? false : _canEditTask(task);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        title: Text(task?.title ?? S.of(context).sharedTask),
        actions: [
          if (task != null)
            IconButton(
              tooltip: S.of(context).notificationSettings,
              onPressed: () => _configureNotifications(task),
              icon: Icon(
                _notificationSettingFor(task).isNotEmpty
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_off_outlined,
              ),
            ),
          if (task != null && _canManageParticipants)
            IconButton(
              tooltip: S.of(context).manageParticipants,
              onPressed: () => _editParticipants(task),
              icon: const Icon(Icons.manage_accounts_outlined),
            ),
          if (task != null && _canManageParticipants)
            IconButton(
              tooltip: S.of(context).editingAccess,
              onPressed: () => _showEditAccessSheet(task),
              icon: const Icon(Icons.admin_panel_settings_outlined),
            ),
          if (task != null && _canLeaveTask)
            IconButton(
              tooltip: S.of(context).leaveSharedTask,
              onPressed: () => _leaveTask(task),
              icon: Icon(Icons.logout_rounded, color: theme.colorScheme.error),
            ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.scaffoldBackgroundColor,
              _tintedSurface(
                theme,
                tint: theme.primaryColor,
                tintOpacity: theme.brightness == Brightness.dark ? 0.08 : 0.03,
              ),
            ],
          ),
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(_error!, textAlign: TextAlign.center),
                ),
              )
            : task == null
            ? const SizedBox.shrink()
            : RefreshIndicator(
                onRefresh: () => _loadData(forceRefresh: true),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                  children: [
                    _buildHero(task),
                    const SizedBox(height: 18),
                    _buildSectionCard(
                      title: S.of(context).notes,
                      subtitle: task.notes.trim().isEmpty
                          ? S.of(context).noAdditionalNotes
                          : null,
                      action: canEditTask
                          ? TextButton.icon(
                              onPressed: () => _showEditTaskSheet(task),
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              label: Text(S.of(context).edit),
                            )
                          : null,
                      child: Text(
                        task.notes.trim().isEmpty
                            ? S.of(context).lightweightTaskHint
                            : task.notes,
                        style: Theme.of(
                          context,
                        ).textTheme.bodyLarge?.copyWith(height: 1.45),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _buildSectionCard(
                      title: S.of(context).todoFlow,
                      subtitle: S.of(context).todoFlowDescription,
                      action: canEditTask
                          ? TextButton.icon(
                              onPressed: () => _showAddTodoSheet(task),
                              icon: const Icon(Icons.add, size: 18),
                              label: Text(S.of(context).addTodoItem),
                            )
                          : null,
                      child: Column(
                        children: task.todos
                            .map((todo) => _buildTodoCard(task, todo))
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
