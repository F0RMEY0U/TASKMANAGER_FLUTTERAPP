import 'dart:async';
import 'dart:convert';

import 'package:abtmanager/widgets/date_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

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
    // Если задача уже показана, обновляем её в фоне, не подменяя страницу
    // экраном загрузки.
    final hasTask = _task != null;
    if (mounted && !hasTask) {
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

      final friends = await _service.fetchFriends(
        currentProfile.id,
        forceRefresh: forceRefresh,
      );
      final tasks = await _service.fetchTasks(
        currentProfile.id,
        forceRefresh: forceRefresh,
      );
      final profilesById = await _service.resolveProfiles(
        currentProfile: currentProfile,
        friends: friends,
        tasks: tasks,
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
        _profilesById = profilesById;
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
      if (hasTask && _task != null) {
        // Задача на экране остаётся, об ошибке — только сообщение.
        _showError(error);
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
                            height: 240,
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

  // ---------- Оформление ----------

  static const Color _heroInk = Color(0xFF221C17);

  TextStyle _ui(
    double size,
    FontWeight weight,
    Color color, {
    double? height,
    double? letterSpacing,
    TextDecoration? decoration,
  }) {
    return GoogleFonts.manrope(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      decoration: decoration,
      decorationColor: color,
    );
  }

  TextStyle _display(double size, FontWeight weight, Color color) {
    return GoogleFonts.unbounded(
      fontSize: size,
      fontWeight: weight,
      color: color,
    );
  }

  /// Цвета шапки по статусу: в процессе — синий, выполнено — зелёный,
  /// просрочено — красный.
  ({Color hero, Color chipBg, Color chipFg, Color ring}) _statusLook(
    RemoteTask task,
    _SharedPalette p,
  ) {
    if (_service.isTaskCompleted(task)) {
      return (
        hero: const Color(0xFF2F6136),
        chipBg: Colors.white,
        chipFg: const Color(0xFF24502C),
        ring: p.isDark ? const Color(0xFF7BC88A) : const Color(0xFF2F7A45),
      );
    }
    if (task.date.isBefore(DateTime.now())) {
      return (
        hero: const Color(0xFF8A1E18),
        chipBg: Colors.white,
        chipFg: const Color(0xFF8A1E18),
        ring: p.isDark ? const Color(0xFFFF8A80) : const Color(0xFFB3261E),
      );
    }
    return (
      hero: const Color(0xFF2B44A8),
      chipBg: const Color(0xFFFFD27A),
      chipFg: const Color(0xFF3A2400),
      ring: p.isDark ? const Color(0xFF9EB3F5) : const Color(0xFF2B44A8),
    );
  }

  Widget _heroButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
    Color background = Colors.transparent,
    Color foreground = Colors.white,
  }) {
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: background,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(icon, size: 20, color: foreground),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String text, _SharedPalette p) {
    return Text(
      text.toUpperCase(),
      style: _ui(12, FontWeight.w800, p.muted, letterSpacing: 1.3),
    );
  }

  Widget _pillButton({
    required String label,
    required IconData icon,
    required Color background,
    required Color foreground,
    required VoidCallback onTap,
  }) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(999),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: foreground),
              const SizedBox(width: 6),
              Text(label, style: _ui(13, FontWeight.w800, foreground)),
            ],
          ),
        ),
      ),
    );
  }

  /// Большая кнопка внизу шторок (неактивна, пока поле пустое).
  Widget _sheetActionButton({
    required String label,
    required IconData icon,
    required _SharedPalette p,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: p.action,
          foregroundColor: p.onAction,
          disabledBackgroundColor: p.track,
          disabledForegroundColor: p.muted,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: GoogleFonts.manrope(
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(
    _SharedPalette p, {
    String? hint,
    required Color focusColor,
  }) {
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: width),
    );

    return InputDecoration(
      hintText: hint,
      hintStyle: _ui(15, FontWeight.w600, p.muted),
      filled: true,
      fillColor: p.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: border(p.surface, 0),
      border: border(p.surface, 0),
      focusedBorder: border(focusColor, 2),
    );
  }

  Widget _sheetFrame({
    required BuildContext context,
    required _SharedPalette p,
    required List<Widget> children,
  }) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 10,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.dashed,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ...children,
            ],
          ),
        ),
      ),
    );
  }

  Widget _sheetHeader({
    required IconData icon,
    required String title,
    String? subtitle,
    required Color accent,
    required _SharedPalette p,
  }) {
    return Row(
      crossAxisAlignment: subtitle == null
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: _ui(20, FontWeight.w800, p.ink)),
              if (subtitle != null) ...[
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: _ui(13, FontWeight.w600, p.muted, height: 1.45),
                ),
              ],
            ],
          ),
        ),
      ],
    );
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
      backgroundColor: _SharedPalette.of(context).background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final p = _SharedPalette.of(context);
            final accent = _statusLook(task, p).hero;

            Future<void> pickDate() async {
              final picked = await showStyledDatePicker(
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

            Widget dateButton(IconData icon, String label, VoidCallback onTap) {
              return Material(
                color: p.surface,
                borderRadius: BorderRadius.circular(16),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onTap,
                  child: SizedBox(
                    height: 56,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Row(
                        children: [
                          Icon(icon, size: 20, color: accent),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _display(15, FontWeight.w500, p.ink),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }

            return _sheetFrame(
              context: context,
              p: p,
              children: [
                _sheetHeader(
                  icon: Icons.edit_outlined,
                  title: l10n.editSharedTask,
                  accent: accent,
                  p: p,
                ),
                const SizedBox(height: 18),
                _sectionLabel(l10n.taskName, p),
                const SizedBox(height: 6),
                TextField(
                  controller: titleController,
                  onChanged: (_) => setSheetState(() {}),
                  style: _ui(16, FontWeight.w800, p.ink),
                  decoration: _fieldDecoration(p, focusColor: accent),
                ),
                const SizedBox(height: 14),
                _sectionLabel(l10n.description, p),
                const SizedBox(height: 6),
                TextField(
                  controller: notesController,
                  textInputAction: TextInputAction.done,
                  minLines: 3,
                  maxLines: 5,
                  style: _ui(15, FontWeight.w500, p.ink, height: 1.5),
                  decoration: _fieldDecoration(p, focusColor: accent),
                ),
                const SizedBox(height: 14),
                _sectionLabel(l10n.deadlineTitle, p),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: dateButton(
                        Icons.calendar_today_outlined,
                        '${selectedDate.day.toString().padLeft(2, '0')}.'
                        '${selectedDate.month.toString().padLeft(2, '0')}.'
                        '${selectedDate.year}',
                        pickDate,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: dateButton(
                        Icons.schedule_outlined,
                        '${selectedDate.hour.toString().padLeft(2, '0')}:'
                        '${selectedDate.minute.toString().padLeft(2, '0')}',
                        pickTime,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _sheetActionButton(
                  label: l10n.saveChanges,
                  icon: Icons.check_rounded,
                  p: p,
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
                ),
              ],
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
      backgroundColor: _SharedPalette.of(context).background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final p = _SharedPalette.of(context);
            final accent = _statusLook(task, p).hero;
            final title = titleController.text.trim();

            return _sheetFrame(
              context: context,
              p: p,
              children: [
                _sheetHeader(
                  icon: Icons.playlist_add_check_rounded,
                  title: l10n.addTodoItem,
                  subtitle: l10n.addTodoItemDescription,
                  accent: accent,
                  p: p,
                ),
                const SizedBox(height: 18),
                _sectionLabel(l10n.todoContent, p),
                const SizedBox(height: 6),
                TextField(
                  controller: titleController,
                  onChanged: (_) => setSheetState(() {}),
                  style: _ui(16, FontWeight.w700, p.ink),
                  decoration: _fieldDecoration(
                    p,
                    hint: l10n.todoTitleHintQa,
                    focusColor: accent,
                  ),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    l10n.todoContentDescription,
                    style: _ui(12, FontWeight.w600, p.muted),
                  ),
                ),
                const SizedBox(height: 16),
                _sectionLabel(l10n.assignTo, p),
                const SizedBox(height: 4),
                Text(
                  l10n.assignTodoDescription,
                  style: _ui(12, FontWeight.w600, p.muted),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: task.participantIds.map((userId) {
                    final isSelected = userId == assignedUserId;
                    return Semantics(
                      selected: isSelected,
                      button: true,
                      child: Material(
                        color: isSelected ? p.action : p.surface,
                        borderRadius: BorderRadius.circular(999),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () =>
                              setSheetState(() => assignedUserId = userId),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(5, 5, 14, 5),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _buildAvatar(_profilesById[userId], radius: 17),
                                const SizedBox(width: 8),
                                Text(
                                  _nameForUser(userId),
                                  style: _ui(
                                    14,
                                    FontWeight.w800,
                                    isSelected ? p.onAction : p.ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      _buildAvatar(_profilesById[assignedUserId], radius: 17),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          title.isEmpty
                              ? l10n.todoAssignedTo(
                                  _nameForUser(assignedUserId),
                                )
                              : l10n.titledTodoAssignedTo(
                                  title,
                                  _nameForUser(assignedUserId),
                                ),
                          style: _ui(13, FontWeight.w600, p.ink, height: 1.45),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _sheetActionButton(
                  label: l10n.addTodoItem,
                  icon: Icons.add_rounded,
                  p: p,
                  onPressed: title.isEmpty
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
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildHero(RemoteTask task, _SharedPalette p) {
    final look = _statusLook(task, p);

    return Container(
      decoration: BoxDecoration(
        color: look.hero,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      padding: EdgeInsets.fromLTRB(8, MediaQuery.paddingOf(context).top, 8, 64),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 64,
            child: Row(
              children: [
                Tooltip(
                  message: MaterialLocalizations.of(context).backButtonTooltip,
                  child: Material(
                    color: Colors.transparent,
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => Navigator.of(context).maybePop(),
                      child: const SizedBox(
                        width: 44,
                        height: 44,
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                _heroButton(
                  icon: _notificationSettingFor(task).isNotEmpty
                      ? Icons.notifications_active_outlined
                      : Icons.notifications_off_outlined,
                  tooltip: S.of(context).notificationSettings,
                  onPressed: () => _configureNotifications(task),
                ),
                if (_canManageParticipants)
                  _heroButton(
                    icon: Icons.manage_accounts_outlined,
                    tooltip: S.of(context).manageParticipants,
                    onPressed: () => _editParticipants(task),
                  ),
                if (_canManageParticipants)
                  _heroButton(
                    icon: Icons.admin_panel_settings_outlined,
                    tooltip: S.of(context).editingAccess,
                    onPressed: () => _showEditAccessSheet(task),
                  ),
                if (_canLeaveTask)
                  _heroButton(
                    icon: Icons.logout_rounded,
                    tooltip: S.of(context).leaveSharedTask,
                    // Светло-красный, чтобы читался на тёмной шапке без подложки.
                    foreground: const Color(0xFFFFB4AB),
                    onPressed: () => _leaveTask(task),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: look.chipBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    _statusLabel(task).replaceAll(':', '').trim(),
                    style: _ui(12, FontWeight.w800, look.chipFg),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  task.title,
                  style: _ui(
                    26,
                    FontWeight.w800,
                    Colors.white,
                    height: 1.2,
                    letterSpacing: -0.4,
                  ),
                ),
                if (task.notes.trim().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    task.notes,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: _ui(
                      15,
                      FontWeight.w500,
                      Colors.white.withValues(alpha: 0.8),
                      height: 1.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(RemoteTask task, _SharedPalette p) {
    final look = _statusLook(task, p);
    final completedTodos = _completedTodoCount(task);
    final total = task.todos.length;
    final ratio = total == 0 ? 0.0 : completedTodos / total;

    Widget infoRow(IconData icon, String text) {
      return Row(
        children: [
          Icon(icon, size: 16, color: p.muted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _ui(14, FontWeight.w700, p.ink),
            ),
          ),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: p.isDark ? 0.3 : 0.12),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                infoRow(Icons.schedule_outlined, _formatDateTime(task.date)),
                const SizedBox(height: 8),
                infoRow(
                  Icons.person_outline_rounded,
                  S.of(context).ownerLabel(_nameForUser(task.ownerUserId)),
                ),
                const SizedBox(height: 8),
                Text(
                  S.of(context).todosDone(completedTodos, total),
                  style: _ui(13, FontWeight.w700, p.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          SizedBox(
            width: 76,
            height: 76,
            child: Stack(
              fit: StackFit.expand,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: ratio),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => CircularProgressIndicator(
                    value: value,
                    strokeWidth: 8,
                    strokeCap: StrokeCap.round,
                    backgroundColor: p.track,
                    valueColor: AlwaysStoppedAnimation<Color>(look.ring),
                  ),
                ),
                Center(
                  child: Text(
                    '${(ratio * 100).round()}%',
                    style: _display(16, FontWeight.w700, look.ring),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTodoCard(RemoteTask task, RemoteTodo todo, _SharedPalette p) {
    final look = _statusLook(task, p);
    final assignedProfile = _profilesById[todo.assignedUserId];
    final canEditTask = _canEditTask(task);
    final canToggleTodo = _canToggleTodo(task, todo);
    final done = todo.isCompleted;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(4, 8, 8, 8),
      decoration: BoxDecoration(
        color: done ? p.mutedSurface : p.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Semantics(
            checked: done,
            enabled: canToggleTodo,
            child: InkResponse(
              onTap: canToggleTodo
                  ? () => _toggleTodo(task, todo, !todo.isCompleted)
                  : null,
              radius: 24,
              child: SizedBox(
                width: 48,
                height: 48,
                child: Center(
                  child: Opacity(
                    opacity: canToggleTodo ? 1 : 0.55,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: done ? look.ring : Colors.transparent,
                        border: done
                            ? null
                            : Border.all(color: p.circleBorder, width: 2),
                      ),
                      child: done
                          ? Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: p.isDark ? _heroInk : Colors.white,
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  todo.title,
                  style: _ui(
                    15,
                    FontWeight.w800,
                    done ? p.doneText : p.ink,
                    decoration: done ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.fromLTRB(3, 3, 10, 3),
                  decoration: BoxDecoration(
                    color: p.chip,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildAvatar(assignedProfile, radius: 10),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          S
                              .of(context)
                              .assignedTo(_nameForUser(todo.assignedUserId)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _ui(12, FontWeight.w700, p.muted),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Tooltip(
            message: S.of(context).reassignTodo,
            child: Material(
              color: p.chip,
              borderRadius: BorderRadius.circular(14),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: canEditTask ? () => _reassignTodo(task, todo) : null,
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(
                    Icons.swap_horiz_rounded,
                    size: 20,
                    color: canEditTask ? p.ink : p.muted.withValues(alpha: 0.5),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final task = _task;
    final p = _SharedPalette.of(context);

    // Первая загрузка или ошибка: шапка в новом стиле вместо старого AppBar.
    if (_isLoading || _error != null || task == null) {
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: p.background,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF2B44A8),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(36),
                  ),
                ),
                padding: EdgeInsets.fromLTRB(
                  8,
                  MediaQuery.paddingOf(context).top,
                  8,
                  12,
                ),
                child: SizedBox(
                  height: 64,
                  child: Row(
                    children: [
                      Tooltip(
                        message: MaterialLocalizations.of(
                          context,
                        ).backButtonTooltip,
                        child: Material(
                          type: MaterialType.transparency,
                          shape: const CircleBorder(),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => Navigator.of(context).maybePop(),
                            child: const SizedBox(
                              width: 44,
                              height: 44,
                              child: Icon(
                                Icons.arrow_back_ios_new_rounded,
                                size: 18,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          S.of(context).sharedTask,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _ui(17, FontWeight.w800, Colors.white),
                        ),
                      ),
                      const SizedBox(width: 44),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            _error ?? S.of(context).sharedTaskUnavailable,
                            textAlign: TextAlign.center,
                            style: _ui(14, FontWeight.w600, p.muted),
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final canEditTask = _canEditTask(task);
    final hasNotes = task.notes.trim().isNotEmpty;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: p.background,
        body: RefreshIndicator(
          onRefresh: () => _loadData(forceRefresh: true),
          // Без оттягивания за край: иначе над шапкой открывается пустой фон.
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(
              context,
            ).copyWith(overscroll: false),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: ClampingScrollPhysics(),
              ),
              padding: EdgeInsets.zero,
              children: [
                _buildHero(task, p),
                // Карточка прогресса и всё ниже сдвинуты вверх, чтобы карточка
                // наполовину заходила на шапку.
                Transform.translate(
                  offset: const Offset(0, -40),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildProgressCard(task, p),
                        const SizedBox(height: 22),
                        Row(
                          children: [
                            Expanded(
                              child: _sectionLabel(S.of(context).notes, p),
                            ),
                            if (canEditTask)
                              _pillButton(
                                label: S.of(context).edit,
                                icon: Icons.edit_outlined,
                                background: p.chip,
                                foreground: p.ink,
                                onTap: () => _showEditTaskSheet(task),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: p.surface,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: hasNotes
                              ? Text(
                                  task.notes,
                                  style: _ui(
                                    15,
                                    FontWeight.w500,
                                    p.ink,
                                    height: 1.55,
                                  ),
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      S.of(context).noAdditionalNotes,
                                      style: _ui(14, FontWeight.w700, p.ink),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      S.of(context).lightweightTaskHint,
                                      style: _ui(
                                        13,
                                        FontWeight.w500,
                                        p.muted,
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                        const SizedBox(height: 22),
                        Row(
                          children: [
                            Expanded(
                              child: _sectionLabel(S.of(context).todoFlow, p),
                            ),
                            if (canEditTask)
                              _pillButton(
                                label: S.of(context).addTodoItem,
                                icon: Icons.add_rounded,
                                background: p.action,
                                foreground: p.onAction,
                                onTap: () => _showAddTodoSheet(task),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          S.of(context).todoFlowDescription,
                          style: _ui(13, FontWeight.w500, p.muted, height: 1.5),
                        ),
                        const SizedBox(height: 12),
                        for (final todo in task.todos)
                          _buildTodoCard(task, todo, p),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Цвета страницы общей задачи для светлой и тёмной темы.
class _SharedPalette {
  const _SharedPalette({
    required this.isDark,
    required this.background,
    required this.surface,
    required this.mutedSurface,
    required this.chip,
    required this.track,
    required this.ink,
    required this.muted,
    required this.doneText,
    required this.circleBorder,
    required this.dashed,
    required this.action,
    required this.onAction,
  });

  final bool isDark;
  final Color background;
  final Color surface;
  final Color mutedSurface;
  final Color chip;
  final Color track;
  final Color ink;
  final Color muted;
  final Color doneText;
  final Color circleBorder;
  final Color dashed;
  final Color action;
  final Color onAction;

  factory _SharedPalette.of(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (theme.brightness == Brightness.dark) {
      return _SharedPalette(
        isDark: true,
        background: theme.scaffoldBackgroundColor,
        surface: scheme.surfaceContainerHigh,
        mutedSurface: scheme.surfaceContainer,
        chip: scheme.surfaceContainerHighest,
        track: scheme.surfaceContainerHighest,
        ink: scheme.onSurface,
        muted: scheme.onSurfaceVariant,
        doneText: scheme.onSurfaceVariant.withValues(alpha: 0.75),
        circleBorder: scheme.outline,
        dashed: scheme.outlineVariant,
        action: scheme.inverseSurface,
        onAction: scheme.onInverseSurface,
      );
    }
    return _SharedPalette(
      isDark: false,
      background: theme.scaffoldBackgroundColor,
      surface: Colors.white,
      mutedSurface: const Color(0xFFF1EBE3),
      chip: const Color(0xFFEFE8DF),
      track: const Color(0xFFE9E1D6),
      ink: const Color(0xFF221C17),
      muted: const Color(0xFF6F6357),
      doneText: const Color(0xFF7A6E62),
      circleBorder: const Color(0xFFC2B5A6),
      dashed: const Color(0xFFD6CCC0),
      action: const Color(0xFF221C17),
      onAction: Colors.white,
    );
  }
}
