import 'dart:async';
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../classes/notif_strings.dart';
import '../generated/l10n.dart';
import '../services/image_utils.dart';
import '../services/profile_service.dart';
import '../services/remote_backend_service.dart';
import '../services/shared_task_notification_service.dart';
import 'shared_task_details_page.dart';

class SharedTasksPage extends StatefulWidget {
  const SharedTasksPage({super.key});

  @override
  State<SharedTasksPage> createState() => _SharedTasksPageState();
}

class _SharedTasksPageState extends State<SharedTasksPage> {
  final RemoteBackendService _service = RemoteBackendService.instance;
  final SharedTaskNotificationService _notificationService =
      SharedTaskNotificationService.instance;

  RemoteProfile? _currentProfile;
  List<RemoteProfile> _friends = const <RemoteProfile>[];
  List<RemoteTask> _tasks = const <RemoteTask>[];
  Map<String, RemoteProfile> _profilesById = const <String, RemoteProfile>{};
  bool _requiresConnection = false;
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
    setState(() {
      _isLoading = true;
      _requiresConnection = false;
      _error = null;
    });

    try {
      final currentProfile = await _service.loadCurrentProfile();
      if (currentProfile == null) {
        if (!mounted) {
          return;
        }

        setState(() {
          _currentProfile = null;
          _friends = const <RemoteProfile>[];
          _tasks = const <RemoteTask>[];
          _profilesById = const <String, RemoteProfile>{};
          _requiresConnection = true;
          _isLoading = false;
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
      tasks.sort((a, b) => a.date.compareTo(b.date));

      if (!mounted) {
        return;
      }

      setState(() {
        _currentProfile = currentProfile;
        _friends = friends;
        _tasks = tasks;
        _profilesById = {for (final profile in profiles) profile.id: profile};
        _isLoading = false;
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
        _error = '$error';
        _isLoading = false;
      });
    }
  }

  Future<void> _connectLocalProfile() async {
    final l10n = S.of(context);
    try {
      final profile = await ProfileService.loadProfile();
      final name = profile.name.trim();
      if (name.isEmpty) {
        throw Exception(l10n.setLocalProfileNameFirst);
      }

      await _service.createProfile(
        name,
        avatarBase64: await ImageUtils.encodeFileToBase64(profile.avatarPath),
        backgroundColorValue: profile.backgroundColorValue,
      );
      await _loadData();
    } catch (error) {
      _showError(error);
    }
  }

  String _nameForUser(String userId) {
    if (_currentProfile?.id == userId) {
      return _currentProfile?.name ?? S.of(context).you;
    }
    return _profilesById[userId]?.name ?? S.of(context).unknownUser;
  }

  Future<void> _openTaskDetails(RemoteTask task) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => SharedTaskDetailsPage(taskId: task.id),
      ),
    );
    if (mounted) {
      await _loadData();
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

  Future<void> _showCreateTaskSheet() async {
    final currentProfile = _currentProfile;
    if (currentProfile == null) {
      return;
    }

    final titleController = TextEditingController();
    final notesController = TextEditingController();
    final todoController = TextEditingController();
    final selectedParticipants = <String>{currentProfile.id};
    final drafts = <RemoteTodoDraft>[];
    var draftAssignedUserId = currentProfile.id;
    DateTime selectedDate = DateTime.now().add(const Duration(hours: 1));

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final theme = Theme.of(context);
            final scheme = theme.colorScheme;

            Widget buildSection({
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

            Future<void> pickDate() async {
              final picked = await showDatePicker(
                context: context,
                initialDate: selectedDate,
                firstDate: DateTime.now(),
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

            final selectedFriendProfiles = _friends
                .where((friend) => selectedParticipants.contains(friend.id))
                .toList();
            final assigneeProfiles = <RemoteProfile>[
              currentProfile,
              ...selectedFriendProfiles,
            ];
            final canCreate =
                titleController.text.trim().isNotEmpty && drafts.isNotEmpty;

            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.9,
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 20, bottom: 10),
                      child: Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.only(
                          left: 20,
                          right: 20,
                          top: 0,
                          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 16),
                            buildSection(
                              icon: Icons.notes_rounded,
                              title: S.of(context).taskBasics,
                              subtitle: S.of(context).taskBasicsDescription,
                              child: Column(
                                children: [
                                  TextField(
                                    controller: titleController,
                                    onChanged: (_) => setSheetState(() {}),
                                    decoration: InputDecoration(
                                      labelText: S.of(context).taskName,
                                      hintText: S
                                          .of(context)
                                          .sharedTaskTitleHint,
                                      border: const OutlineInputBorder(),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  TextField(
                                    controller: notesController,
                                    textInputAction: TextInputAction.done,
                                    maxLines: 4,
                                    decoration: InputDecoration(
                                      labelText: S.of(context).description,
                                      hintText: S
                                          .of(context)
                                          .sharedTaskDescriptionHint,
                                      alignLabelWithHint: true,
                                      border: const OutlineInputBorder(),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            buildSection(
                              icon: Icons.schedule_outlined,
                              title: S.of(context).deadlineTitle,
                              subtitle: S
                                  .of(context)
                                  .sharedTaskDeadlineDescription,
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          onPressed: pickDate,
                                          icon: const Icon(
                                            Icons.calendar_today_outlined,
                                          ),
                                          label: Text(
                                            '${selectedDate.day.toString().padLeft(2, '0')}.${selectedDate.month.toString().padLeft(2, '0')}.${selectedDate.year}',
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          onPressed: pickTime,
                                          icon: const Icon(
                                            Icons.schedule_outlined,
                                          ),
                                          label: Text(
                                            '${selectedDate.hour.toString().padLeft(2, '0')}:${selectedDate.minute.toString().padLeft(2, '0')}',
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: theme
                                          .colorScheme
                                          .surfaceContainerHighest
                                          .withValues(alpha: 0.34),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.access_time_rounded,
                                          color: scheme.primary,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            S
                                                .of(context)
                                                .scheduledForDate(
                                                  _formatDateTime(selectedDate),
                                                ),
                                            style: theme.textTheme.bodyMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            buildSection(
                              icon: Icons.groups_2_outlined,
                              title: S.of(context).participants,
                              subtitle: S
                                  .of(context)
                                  .sharedTaskParticipantsDescription,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 10,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _tintedSurface(
                                            theme,
                                            tint: scheme.primary,
                                            tintOpacity:
                                                theme.brightness ==
                                                    Brightness.dark
                                                ? 0.24
                                                : 0.1,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                          border: Border.all(
                                            color: scheme.primary.withValues(
                                              alpha: 0.18,
                                            ),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            _buildAvatar(
                                              currentProfile,
                                              radius: 13,
                                            ),
                                            const SizedBox(width: 10),
                                            Text(
                                              S
                                                  .of(context)
                                                  .nameOwner(
                                                    currentProfile.name,
                                                  ),
                                              style: TextStyle(
                                                color: scheme.primary,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Icon(
                                              Icons.lock_outline_rounded,
                                              size: 16,
                                              color: scheme.primary,
                                            ),
                                          ],
                                        ),
                                      ),
                                      ..._friends.map(
                                        (friend) => FilterChip(
                                          selected: selectedParticipants
                                              .contains(friend.id),
                                          showCheckmark: false,
                                          avatar: _buildAvatar(
                                            friend,
                                            radius: 12,
                                          ),
                                          label: Text(friend.name),
                                          selectedColor: _tintedSurface(
                                            theme,
                                            tint: scheme.secondary,
                                            tintOpacity:
                                                theme.brightness ==
                                                    Brightness.dark
                                                ? 0.24
                                                : 0.12,
                                          ),
                                          backgroundColor: theme
                                              .colorScheme
                                              .surfaceContainerHighest
                                              .withValues(alpha: 0.22),
                                          labelStyle: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color:
                                                selectedParticipants.contains(
                                                  friend.id,
                                                )
                                                ? scheme.secondary
                                                : scheme.onSurface,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              18,
                                            ),
                                            side: BorderSide(
                                              color:
                                                  selectedParticipants.contains(
                                                    friend.id,
                                                  )
                                                  ? scheme.secondary.withValues(
                                                      alpha: 0.18,
                                                    )
                                                  : scheme.outlineVariant,
                                            ),
                                          ),
                                          onSelected: (value) {
                                            setSheetState(() {
                                              if (value) {
                                                selectedParticipants.add(
                                                  friend.id,
                                                );
                                              } else {
                                                selectedParticipants.remove(
                                                  friend.id,
                                                );
                                                if (draftAssignedUserId ==
                                                    friend.id) {
                                                  draftAssignedUserId =
                                                      currentProfile.id;
                                                }
                                                for (
                                                  var i = 0;
                                                  i < drafts.length;
                                                  i++
                                                ) {
                                                  final draft = drafts[i];
                                                  if (draft.assignedUserId ==
                                                      friend.id) {
                                                    drafts[i] = RemoteTodoDraft(
                                                      title: draft.title,
                                                      assignedUserId:
                                                          currentProfile.id,
                                                    );
                                                  }
                                                }
                                              }
                                            });
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: _tintedSurface(
                                        theme,
                                        tint: scheme.primary,
                                        tintOpacity:
                                            theme.brightness == Brightness.dark
                                            ? 0.16
                                            : 0.06,
                                      ),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Icon(
                                          Icons.admin_panel_settings_outlined,
                                          color: scheme.primary,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            S
                                                .of(context)
                                                .ownerEditDefaultDescription,
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                                  color:
                                                      scheme.onSurfaceVariant,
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
                            const SizedBox(height: 16),
                            buildSection(
                              icon: Icons.checklist_rtl_rounded,
                              title: S.of(context).initialTodoFlow,
                              subtitle: S
                                  .of(context)
                                  .initialTodoFlowDescription,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TextField(
                                    controller: todoController,
                                    onChanged: (_) => setSheetState(() {}),
                                    decoration: InputDecoration(
                                      labelText: S.of(context).todoTitle,
                                      hintText: S.of(context).firstTodoHint,
                                      border: const OutlineInputBorder(),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    S.of(context).assignNewTodoTo,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 10,
                                    children: assigneeProfiles.map((profile) {
                                      final isSelected =
                                          draftAssignedUserId == profile.id;
                                      return ChoiceChip(
                                        selected: isSelected,
                                        showCheckmark: false,
                                        avatar: _buildAvatar(
                                          profile,
                                          radius: 12,
                                        ),
                                        label: Text(profile.name),
                                        selectedColor: _tintedSurface(
                                          theme,
                                          tint: scheme.secondary,
                                          tintOpacity:
                                              theme.brightness ==
                                                  Brightness.dark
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
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                        ),
                                        onSelected: (_) {
                                          setSheetState(() {
                                            draftAssignedUserId = profile.id;
                                          });
                                        },
                                      );
                                    }).toList(),
                                  ),
                                  const SizedBox(height: 14),
                                  Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: theme
                                          .colorScheme
                                          .surfaceContainerHighest
                                          .withValues(alpha: 0.28),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            todoController.text.trim().isEmpty
                                                ? S.of(context).firstTodoPrompt
                                                : S
                                                      .of(context)
                                                      .todoAssignedTo(
                                                        _nameForUser(
                                                          draftAssignedUserId,
                                                        ),
                                                      ),
                                            style: theme.textTheme.bodyMedium
                                                ?.copyWith(
                                                  color:
                                                      scheme.onSurfaceVariant,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        FilledButton.icon(
                                          onPressed:
                                              todoController.text.trim().isEmpty
                                              ? null
                                              : () {
                                                  final value = todoController
                                                      .text
                                                      .trim();
                                                  if (value.isEmpty) {
                                                    return;
                                                  }
                                                  setSheetState(() {
                                                    drafts.add(
                                                      RemoteTodoDraft(
                                                        title: value,
                                                        assignedUserId:
                                                            draftAssignedUserId,
                                                      ),
                                                    );
                                                    todoController.clear();
                                                  });
                                                },
                                          icon: const Icon(Icons.add),
                                          label: Text(S.of(context).addTodo),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  if (drafts.isEmpty)
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(18),
                                      decoration: BoxDecoration(
                                        color: _tintedSurface(
                                          theme,
                                          tint: scheme.tertiary,
                                          tintOpacity:
                                              theme.brightness ==
                                                  Brightness.dark
                                              ? 0.16
                                              : 0.06,
                                        ),
                                        borderRadius: BorderRadius.circular(22),
                                      ),
                                      child: Column(
                                        children: [
                                          Icon(
                                            Icons
                                                .playlist_add_check_circle_outlined,
                                            color: scheme.tertiary,
                                            size: 28,
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            S
                                                .of(context)
                                                .addAtLeastOneSharedTodo,
                                            textAlign: TextAlign.center,
                                            style: theme.textTheme.bodyMedium
                                                ?.copyWith(
                                                  color:
                                                      scheme.onSurfaceVariant,
                                                ),
                                          ),
                                        ],
                                      ),
                                    )
                                  else
                                    ...drafts.asMap().entries.map((entry) {
                                      final index = entry.key;
                                      final draft = entry.value;
                                      return Container(
                                        margin: EdgeInsets.only(
                                          bottom: index == drafts.length - 1
                                              ? 0
                                              : 12,
                                        ),
                                        padding: const EdgeInsets.all(14),
                                        decoration: BoxDecoration(
                                          color: theme
                                              .colorScheme
                                              .surfaceContainerHighest
                                              .withValues(alpha: 0.22),
                                          borderRadius: BorderRadius.circular(
                                            22,
                                          ),
                                          border: Border.all(
                                            color: scheme.outlineVariant
                                                .withValues(alpha: 0.28),
                                          ),
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              width: 40,
                                              height: 40,
                                              decoration: BoxDecoration(
                                                color: _tintedSurface(
                                                  theme,
                                                  tint: scheme.primary,
                                                  tintOpacity:
                                                      theme.brightness ==
                                                          Brightness.dark
                                                      ? 0.18
                                                      : 0.08,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                              ),
                                              child: Icon(
                                                Icons
                                                    .subdirectory_arrow_right_rounded,
                                                color: scheme.primary,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    draft.title,
                                                    style: theme
                                                        .textTheme
                                                        .titleSmall
                                                        ?.copyWith(
                                                          fontWeight:
                                                              FontWeight.w800,
                                                        ),
                                                  ),
                                                  const SizedBox(height: 6),
                                                  Row(
                                                    children: [
                                                      _buildAvatar(
                                                        _profilesById[draft
                                                                .assignedUserId] ??
                                                            (draft.assignedUserId ==
                                                                    currentProfile
                                                                        .id
                                                                ? currentProfile
                                                                : null),
                                                        radius: 11,
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Text(
                                                        S
                                                            .of(context)
                                                            .assignedTo(
                                                              _nameForUser(
                                                                draft
                                                                    .assignedUserId,
                                                              ),
                                                            ),
                                                        style: theme
                                                            .textTheme
                                                            .bodySmall
                                                            ?.copyWith(
                                                              color: scheme
                                                                  .onSurfaceVariant,
                                                            ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                            IconButton(
                                              onPressed: () {
                                                setSheetState(() {
                                                  drafts.removeAt(index);
                                                });
                                              },
                                              icon: const Icon(
                                                Icons.close_rounded,
                                              ),
                                              tooltip: S.of(context).removeTodo,
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: !canCreate
                                    ? null
                                    : () async {
                                        final navigator = Navigator.of(context);
                                        try {
                                          await _service.createTask(
                                            title: titleController.text,
                                            notes: notesController.text,
                                            date: selectedDate,
                                            ownerUserId: currentProfile.id,
                                            participantIds: selectedParticipants
                                                .toList(),
                                            todos: drafts,
                                          );
                                          if (!mounted) {
                                            return;
                                          }
                                          navigator.pop();
                                          await _loadData();
                                        } catch (error) {
                                          _showError(error);
                                        }
                                      },
                                icon: const Icon(Icons.rocket_launch_outlined),
                                label: Text(S.of(context).createSharedTask),
                              ),
                            ),
                          ],
                        ),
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

  void _showError(Object error) {
    _showMessage('$error', isError: true);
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

  bool _canEditTask(RemoteTask task) {
    return _service.canEditTask(task: task, currentUserId: _currentProfile?.id);
  }

  bool _isOwner(RemoteTask task) {
    return task.ownerUserId == _currentProfile?.id;
  }

  Future<void> _handleTaskLongPress(RemoteTask task) async {
    HapticFeedback.mediumImpact();
    final l10n = S.of(context);

    if (!_isOwner(task)) {
      await _leaveTask(task);
      return;
    }

    final shouldDelete = await showCupertinoDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return CupertinoAlertDialog(
          title: Text(l10n.deleteSharedTask),
          content: Text(l10n.deleteSharedTaskConfirmation(task.title)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(
                l10n.delete,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) {
      return;
    }

    try {
      await _service.deleteTask(taskId: task.id);
      _showMessage(l10n.sharedTaskDeleted);
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _leaveTask(RemoteTask task) async {
    final l10n = S.of(context);
    final shouldLeave = await showCupertinoDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return CupertinoAlertDialog(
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
                style: const TextStyle(color: Colors.red),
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
      _showMessage(l10n.sharedTaskLeft);
    } catch (error) {
      _showError(error);
    }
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

  Widget _buildAvatar(RemoteProfile? profile, {double radius = 15}) {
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
        style: TextStyle(fontSize: radius * 0.72, fontWeight: FontWeight.w800),
      ),
    );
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

  Widget _buildTaskMetaChip({
    required IconData icon,
    required String label,
    required Color backgroundColor,
    required Color foregroundColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foregroundColor),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: foregroundColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskRoleChip(RemoteTask task) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    late final String label;
    late final IconData icon;
    late final Color foregroundColor;
    late final Color backgroundColor;

    if (task.ownerUserId == _currentProfile?.id) {
      label = S.of(context).owner;
      icon = Icons.workspace_premium_outlined;
      foregroundColor = scheme.primary;
      backgroundColor = _tintedSurface(
        theme,
        tint: scheme.primary,
        tintOpacity: theme.brightness == Brightness.dark ? 0.24 : 0.12,
      );
    } else if (_canEditTask(task)) {
      label = S.of(context).canEdit;
      icon = Icons.edit_note_outlined;
      foregroundColor = scheme.secondary;
      backgroundColor = _tintedSurface(
        theme,
        tint: scheme.secondary,
        tintOpacity: theme.brightness == Brightness.dark ? 0.24 : 0.12,
      );
    } else {
      label = S.of(context).viewOnly;
      icon = Icons.visibility_outlined;
      foregroundColor = scheme.tertiary;
      backgroundColor = _tintedSurface(
        theme,
        tint: scheme.tertiary,
        tintOpacity: theme.brightness == Brightness.dark ? 0.22 : 0.1,
      );
    }

    return _buildTaskMetaChip(
      icon: icon,
      label: label,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
    );
  }

  Widget _buildOverviewCard() {
    final theme = Theme.of(context);
    final activeTasks = _tasks
        .where((task) => !_service.isTaskCompleted(task))
        .length;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 22,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.68),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.groups_2_outlined),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.of(context).sharedWorkspace,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      S.of(context).sharedWorkspaceSub,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.72,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _buildOverviewChip(
                label: S.of(context).tasks,
                value: '${_tasks.length}',
                color: const Color(0xFF385DA6),
              ),
              _buildOverviewChip(
                label: S.of(context).activeLabel,
                value: '$activeTasks',
                color: const Color(0xFF9A6C1C),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewChip({
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.74),
        borderRadius: BorderRadius.circular(18),
      ),
      child: RichText(
        text: TextSpan(
          style: TextStyle(color: color),
          children: [
            TextSpan(
              text: '$value ',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
            ),
            TextSpan(
              text: label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyTasksCard() {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(
          alpha: 0.34,
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.assignment_turned_in_outlined,
              size: 36,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            S.of(context).noSharedTasksYet,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            S.of(context).noSharedTasksDescription,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(RemoteTask task) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final completedTodos = _completedTodoCount(task);
    final completionRatio = task.todos.isEmpty
        ? 0.0
        : completedTodos / task.todos.length;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: () => _openTaskDetails(task),
        onLongPress: () => _handleTaskLongPress(task),
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(26),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
            border: Border.all(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
            ),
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
                        Text(
                          task.title,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          task.notes.isEmpty
                              ? S.of(context).noNotes
                              : task.notes,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: _tintedSurface(
                            theme,
                            tint: scheme.secondary,
                            tintOpacity: theme.brightness == Brightness.dark
                                ? 0.22
                                : 0.1,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          _formatDateTime(task.date),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: scheme.secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _buildTaskRoleChip(task),
                  _buildTaskMetaChip(
                    icon: Icons.person_outline_rounded,
                    label: S
                        .of(context)
                        .ownerLabel(_nameForUser(task.ownerUserId)),
                    backgroundColor: theme.colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.26),
                    foregroundColor: scheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: completionRatio,
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(999),
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    S.of(context).todosDone(completedTodos, task.todos.length),
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        scrolledUnderElevation: 0,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              S.of(context).sharedTasks,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Container(
              width: 100,
              height: 3,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColorLight,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _requiresConnection
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.groups_2_outlined, size: 54),
                    const SizedBox(height: 16),
                    Text(
                      S.of(context).socialFeaturesProfileDisconnectedTitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      S.of(context).socialFeaturesSharedTasksDescription,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: _connectLocalProfile,
                      icon: const Icon(Icons.cloud_done_outlined),
                      label: Text(S.of(context).enableSocialFeatures),
                    ),
                  ],
                ),
              ),
            )
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(_error!, textAlign: TextAlign.center),
              ),
            )
          : RefreshIndicator(
              onRefresh: () => _loadData(forceRefresh: true),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                children: [
                  _buildOverviewCard(),
                  const SizedBox(height: 16),
                  if (_tasks.isEmpty) _buildEmptyTasksCard(),
                  ..._tasks.map(_buildTaskCard),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isLoading || _currentProfile == null
            ? null
            : _showCreateTaskSheet,
        icon: const Icon(Icons.add_task_rounded),
        label: Text(S.of(context).newSharedTask),
      ),
    );
  }
}
