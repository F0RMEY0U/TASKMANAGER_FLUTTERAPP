import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../classes/tasks/taskmanager.dart';
import '../generated/l10n.dart';
import '../services/image_utils.dart';
import '../services/profile_service.dart';
import '../services/remote_backend_service.dart';
import '../widgets/design_dialog.dart';
import 'friends_page.dart';
import 'settings.dart';

class _PT {
  static const Color accent = Color(0xFF7C62C7);
  static const double cardRadius = 24;

  static const Color completedColor = Color(0xFF1D9E75);
  static const Color activeColor = Color(0xFF7F77DD);
  static const Color efficiencyColor = Color(0xFFBA7517);
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final RemoteBackendService _remoteService = RemoteBackendService.instance;
  static const Color _profileAccent = Color(0xFF7C62C7);
  static const Color _noColor = Color(0x00000000);
  static const List<Color> _profileStylePalette = <Color>[
    Colors.blue,
    Colors.pink,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.teal,
    Colors.red,
  ];
  ProfileData? _profile;
  RemoteProfile? _remoteCurrentProfile;
  List<RemoteTask> _remoteTasks = const <RemoteTask>[];
  int _incomingRequestCount = 0;
  StreamSubscription<bool>? _taskSubscription;
  StreamSubscription<bool>? _eventSubscription;
  bool _isAnalyticsLoading = true;
  String? _analyticsError;

  @override
  void initState() {
    super.initState();
    _remoteService.revision.addListener(_handleRemoteRevision);
    _taskSubscription = TaskManager().onChange.listen((_) {
      if (mounted) {
        setState(() {});
      }
    });
    _loadProfile();
    _loadRemoteSocialData();
    _loadRemoteTasks();
  }

  @override
  void dispose() {
    _remoteService.revision.removeListener(_handleRemoteRevision);
    _taskSubscription?.cancel();
    _eventSubscription?.cancel();
    super.dispose();
  }

  void _handleRemoteRevision() {
    _loadRemoteSocialData();
    _loadRemoteTasks();
  }

  Future<void> _loadProfile() async {
    final profile = await ProfileService.loadProfile();
    if (!mounted) return;
    setState(() {
      _profile = profile;
    });
  }

  Future<void> _loadRemoteSocialData() async {
    try {
      final currentProfile = await _remoteService.loadCurrentProfile();
      if (currentProfile == null) {
        if (!mounted) return;
        setState(() {
          _remoteCurrentProfile = null;
          _incomingRequestCount = 0;
        });
        return;
      }

      var incomingRequestCount = 0;
      try {
        incomingRequestCount =
            (await _remoteService.fetchIncomingFriendRequests()).length;
      } catch (_) {
        incomingRequestCount = 0;
      }

      if (!mounted) return;
      setState(() {
        _remoteCurrentProfile = currentProfile;
        _incomingRequestCount = incomingRequestCount;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _remoteCurrentProfile = null;
        _incomingRequestCount = 0;
      });
    }
  }

  String weekdayShortLabel(int weekday) {
    final s = S.of(context);

    return switch (weekday) {
      DateTime.monday => s.monday,
      DateTime.tuesday => s.tuesday,
      DateTime.wednesday => s.wednesday,
      DateTime.thursday => s.thursday,
      DateTime.friday => s.friday,
      DateTime.saturday => s.saturday,
      DateTime.sunday => s.sunday,
      _ => '',
    };
  }

  Future<void> _loadRemoteTasks() async {
    setState(() {
      _isAnalyticsLoading = true;
      _analyticsError = null;
    });

    try {
      final currentProfile = await _remoteService.loadCurrentProfile();
      if (currentProfile == null) {
        if (!mounted) return;
        setState(() {
          _remoteTasks = const <RemoteTask>[];
          _analyticsError = null;
          _isAnalyticsLoading = false;
        });
        return;
      }

      final tasks = await _remoteService.fetchTasks(currentProfile.id);
      if (!mounted) return;
      setState(() {
        _remoteTasks = tasks;
        _isAnalyticsLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _remoteTasks = const <RemoteTask>[];
        _analyticsError = '$error';
        _isAnalyticsLoading = false;
      });
    }
  }

  Future<void> _openSettings() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const SettingsPage()));
    if (mounted) setState(() {});
  }

  Future<void> _openFriendsPage() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const FriendsPage()));
    if (mounted) {
      _loadRemoteSocialData();
      _loadRemoteTasks();
    }
  }

  Future<void> _showProfileMenu() async {
    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                const SizedBox(height: 16),
                _ProfileActionTile(
                  icon: Icons.badge_outlined,
                  iconColor: _PT.activeColor,
                  title: S.of(context).editName,
                  onTap: () =>
                      _closeSheetAndRun(sheetContext, _showEditNameDialog),
                ),
                _ProfileActionTile(
                  icon: Icons.palette_outlined,
                  iconColor: _PT.completedColor,
                  title: S.of(context).profileStyle,
                  onTap: () =>
                      _closeSheetAndRun(sheetContext, _showProfileStylePicker),
                ),
                _ProfileActionTile(
                  icon: Icons.image_outlined,
                  iconColor: _PT.efficiencyColor,
                  title: S.of(context).changeAvatar,
                  onTap: () => _closeSheetAndRun(sheetContext, _changeAvatar),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _closeSheetAndRun(
    BuildContext sheetContext,
    Future<void> Function() action,
  ) async {
    Navigator.of(sheetContext).pop();
    await Future<void>.delayed(const Duration(milliseconds: 120));
    if (mounted) await action();
  }

  Future<void> _showEditNameDialog() async {
    final theme = Theme.of(context);
    final controller = TextEditingController(text: _displayName);
    String draftName = controller.text.trim();

    final String? nextName = await showDialog<String>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final canSave = draftName.isNotEmpty;

            return Dialog(
              backgroundColor: theme.cardColor,
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 24,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(32),
              ),
              child: Container(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: theme.primaryColor.withValues(alpha: 0.1),
                            border: Border.all(
                              color: theme.primaryColor.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              draftName.isNotEmpty
                                  ? draftName[0].toUpperCase()
                                  : _displayName[0].toUpperCase(),
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                S.of(context).editName,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                S.of(context).nameDialogSubtitle,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.textTheme.bodyMedium?.color
                                      ?.withValues(alpha: 0.72),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Container(
                      decoration: BoxDecoration(
                        color: theme.scaffoldBackgroundColor,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: theme.dividerColor.withValues(alpha: 0.1),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: theme.shadowColor.withValues(alpha: 0.05),
                            blurRadius: 16,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: controller,
                        autofocus: false,
                        textInputAction: TextInputAction.done,
                        style: theme.textTheme.bodyLarge,
                        onSubmitted: canSave
                            ? (_) => Navigator.of(dialogContext).pop(draftName)
                            : null,
                        decoration: InputDecoration(
                          prefixIcon: Icon(
                            Icons.badge_outlined,
                            color: theme.iconTheme.color,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 18,
                          ),
                        ),
                        onChanged: (value) => setDialogState(() {
                          draftName = value.trim();
                        }),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(dialogContext).pop(),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                color: theme.colorScheme.outline.withValues(
                                  alpha: 0.25,
                                ),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            child: Text(
                              S.of(context).cancel,
                              style: TextStyle(
                                color: theme.textTheme.bodyLarge?.color,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: canSave
                                ? () =>
                                      Navigator.of(dialogContext).pop(draftName)
                                : null,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            child: Text(S.of(context).save),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (nextName != null && nextName.trim().isNotEmpty) {
      await ProfileService.saveName(nextName);
      final remoteCurrentProfile = _remoteCurrentProfile;
      if (remoteCurrentProfile != null) {
        await _remoteService.updateProfileName(
          userId: remoteCurrentProfile.id,
          name: nextName,
        );
      }
      await _loadProfile();
      await _loadRemoteSocialData();
    }
  }

  Future<void> _showProfileStylePicker() async {
    final theme = Theme.of(context);
    final currentColor = _profile?.backgroundColor;
    final currentIsNoColor =
        currentColor == null || currentColor.toARGB32() == 0;
    var lastSavedArgb = currentIsNoColor ? 0 : currentColor.toARGB32();

    showDesignPanel(
      context,
      initialSettings: DesignSettings(
        backgroundImagePath: null,
        selectedColor: currentIsNoColor ? theme.cardColor : currentColor,
        noColorSelected: currentIsNoColor,
      ),
      colorOptions: List<Color>.from(_profileStylePalette),
      allowImagePicker: false,
      allowNoColor: true,
      onPaletteChanged: (_) {},
      onSettingsChanged: (settings) async {
        final nextColor = settings.noColorSelected
            ? _noColor
            : settings.selectedColor;
        final nextArgb = nextColor.toARGB32();

        if (nextArgb == lastSavedArgb) return;
        await ProfileService.saveBackgroundColor(nextColor);
        lastSavedArgb = nextArgb;
        final remoteCurrentProfile = _remoteCurrentProfile;
        if (remoteCurrentProfile != null) {
          await _remoteService.updateProfileAppearance(
            userId: remoteCurrentProfile.id,
            backgroundColorValue: nextArgb,
          );
        }
        await _loadProfile();
        await _loadRemoteSocialData();
      },
    );
  }

  Future<void> _changeAvatar() async {
    final avatarPath = await ImageUtils.pickAndResizeImage(
      context: context,
      maxWidth: 960,
      quality: 86,
    );
    if (avatarPath != null && avatarPath.isNotEmpty) {
      await ProfileService.saveAvatarPath(avatarPath);
      final remoteCurrentProfile = _remoteCurrentProfile;
      if (remoteCurrentProfile != null) {
        await _remoteService.updateProfileAppearance(
          userId: remoteCurrentProfile.id,
          avatarBase64: await ImageUtils.encodeFileToBase64(avatarPath),
        );
      }
      await _loadProfile();
      await _loadRemoteSocialData();
    }
  }

  String get _displayName {
    final remoteName = _remoteCurrentProfile?.name.trim() ?? '';
    if (remoteName.isNotEmpty) {
      return remoteName;
    }

    final localName = _profile?.name.trim() ?? '';
    if (localName.isNotEmpty) {
      return localName;
    }

    return S.of(context).defaultName;
  }

  String get _incomingRequestBadgeLabel {
    if (_incomingRequestCount > 9) {
      return '9+';
    }
    return '$_incomingRequestCount';
  }

  ({
    int completed,
    int active,
    int overdue,
    int total,
    int efficiency,
    List<int> weekdayValues,
  })
  _buildAnalyticsSnapshot() {
    final localStats = TaskManager().getAllTimeAnalytics();
    final remoteStats = _remoteService.buildAnalytics(_remoteTasks);
    final completed = localStats.completed + remoteStats.completed;
    final active = localStats.active + remoteStats.active;
    final overdue = localStats.overdue + remoteStats.overdue;
    final total = completed + active + overdue;

    return (
      completed: completed,
      active: active,
      overdue: overdue,
      total: total,
      efficiency: total == 0 ? 0 : ((completed / total) * 100).round(),
      weekdayValues: List<int>.generate(
        7,
        (index) =>
            localStats.weekdayValues[index] + remoteStats.weekdayValues[index],
      ),
    );
  }

  /// 0 — страница вверху, 1 — прокручена: AppBar плавно получает
  /// чуть затемнённый фон шапки, чтобы контент не просвечивал под заголовком.
  double _appBarShade = 0;

  bool _handleScroll(ScrollNotification notification) {
    if (notification.depth != 0) {
      return false;
    }
    final next = (notification.metrics.pixels / 48).clamp(0.0, 1.0);
    if ((next - _appBarShade).abs() > 0.01) {
      setState(() => _appBarShade = next);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final texts = S.of(context);
    final theme = Theme.of(context);
    final heroColors = _heroColors();
    final shadedHero = Color.alphaBlend(
      Colors.black.withValues(alpha: 0.12),
      heroColors.background,
    );

    return Scaffold(
      // Фон профиля уходит под AppBar до самого верха экрана.
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: shadedHero.withValues(alpha: _appBarShade),
        foregroundColor: heroColors.foreground,
        // iconTheme из темы приложения иначе перекрывает foregroundColor,
        // и на ярком фоне иконки остаются тёмно-серыми.
        iconTheme: IconThemeData(color: heroColors.foreground),
        actionsIconTheme: IconThemeData(color: heroColors.foreground),
        systemOverlayStyle:
            ThemeData.estimateBrightnessForColor(heroColors.background) ==
                Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              texts.profile,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: heroColors.foreground,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 100,
              height: 3,
              decoration: BoxDecoration(
                color: theme.primaryColorLight,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _openSettings,
            icon: const Icon(Icons.settings_outlined),
            tooltip: S.of(context).settings,
          ),
        ],
        leading: IconButton(
          onPressed: _openFriendsPage,
          icon: SizedBox(
            width: 28,
            height: 28,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Align(
                  alignment: Alignment.center,
                  child: Icon(Icons.group_rounded),
                ),
                if (_incomingRequestCount > 0)
                  Positioned(
                    top: -2,
                    right: -4,
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: Color(0xFFE53935),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _incomingRequestBadgeLabel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          tooltip: 'Friends',
        ),
      ),
      body: SafeArea(
        top: false,
        child: NotificationListener<ScrollNotification>(
          onNotification: _handleScroll,
          // Без оттягивания за край: иначе над шапкой открывается пустой фон.
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(
              context,
            ).copyWith(overscroll: false),
            child: ListView(
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 120),
              children: [
                _buildProfileHero(),
                Transform.translate(
                  offset: const Offset(0, -40),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _buildAnalyticsSection(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Цвет фона шапки профиля и текста на нём.
  ({Color background, Color foreground}) _heroColors() {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final rawColor = _profile?.backgroundColor;
    final isNoColor = rawColor == null || rawColor.toARGB32() == 0;

    if (isNoColor) {
      return (
        background: theme.brightness == Brightness.dark
            ? cs.surfaceContainerHigh
            : const Color(0xFFEFE8DF),
        foreground: cs.onSurface,
      );
    }
    return (
      background: rawColor,
      foreground:
          ThemeData.estimateBrightnessForColor(rawColor) == Brightness.dark
          ? Colors.white
          : const Color(0xFF2D2430),
    );
  }

  Widget _buildProfileHero() {
    final heroColors = _heroColors();
    final primaryTextColor = heroColors.foreground;

    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        MediaQuery.paddingOf(context).top + kToolbarHeight + 12,
        24,
        64,
      ),
      decoration: BoxDecoration(
        color: heroColors.background,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              _buildAvatar(primaryTextColor),
              Positioned(
                right: -2,
                bottom: -2,
                child: GestureDetector(
                  onTap: _showProfileMenu,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: _PT.accent,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _PT.accent.withValues(alpha: 0.35),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.edit_outlined,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _displayName,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w900,
              color: primaryTextColor,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsSection() {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final stats = _buildAnalyticsSnapshot();
    final showsConnectionHint =
        _remoteCurrentProfile == null &&
        _analyticsError == null &&
        stats.total == 0;

    final sectionLabel = Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            color: _PT.accent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Icon(Icons.bar_chart_rounded, size: 18, color: _PT.accent),
        const SizedBox(width: 6),
        Text(
          S.of(context).analyticsTitle.toUpperCase(),
          style: theme.textTheme.labelMedium?.copyWith(
            color: _PT.accent,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
          ),
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Карточка со статистикой наполовину заходит на шапку профиля,
        // подпись «Аналитика» стоит над диаграммой.
        Container(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(_PT.cardRadius),
            border: Border.all(
              color: cs.outlineVariant.withValues(alpha: 0.35),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: theme.brightness == Brightness.dark ? 0.3 : 0.12,
                ),
                blurRadius: 32,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: _isAnalyticsLoading
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  ),
                )
              : Column(
                  children: [
                    if (showsConnectionHint) ...[
                      Text(
                        S.of(context).sharedTaskAppear,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],
                    if (_analyticsError != null) ...[
                      Text(
                        _analyticsError!,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: cs.error,
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 24,
                      runSpacing: 20,
                      children: [
                        _buildStatItem(
                          S.of(context).completed,
                          "${stats.completed}",
                          Icons.check_circle_outline_rounded,
                        ),
                        _buildStatItem(
                          S.of(context).activeLabel,
                          "${stats.active}",
                          Icons.timelapse_rounded,
                        ),
                        _buildStatItem(
                          S.of(context).overdue,
                          "${stats.overdue}",
                          Icons.error_outline_rounded,
                        ),
                        _buildStatItem(
                          S.of(context).efficiency,
                          "${stats.efficiency}%",
                          Icons.bolt_rounded,
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Divider(height: 1),
                    ),
                    Text(
                      S
                          .of(context)
                          .reportHeadline(stats.completed, stats.total),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(
                          begin: 0,
                          end: stats.total == 0
                              ? 0
                              : stats.completed / stats.total,
                        ),
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) => LinearProgressIndicator(
                          value: value,
                          minHeight: 8,
                          backgroundColor: theme.brightness == Brightness.dark
                              ? cs.surfaceContainerHighest
                              : const Color(0xFFEFE8DF),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            _PT.completedColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 24),
        sectionLabel,
        const SizedBox(height: 16),
        if (!_isAnalyticsLoading)
          _buildCompletedTasksChart(weekdayValues: stats.weekdayValues),
      ],
    );
  }

  Widget _buildCompletedTasksChart({required List<int> weekdayValues}) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final maxCompleted = weekdayValues.fold<int>(0, (m, v) => math.max(m, v));

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(_PT.cardRadius),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 16,
                decoration: BoxDecoration(
                  color: _PT.accent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                S.of(context).completedChartTitle,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Text(
              S.of(context).completedChartHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < weekdayValues.length; i++)
                  Expanded(
                    child: _buildCompletedTasksBar(
                      label: weekdayShortLabel(i + 1),
                      value: weekdayValues[i],
                      maxValue: maxCompleted,
                      isHighlighted: i + 1 == DateTime.now().weekday,
                    ),
                  ),
              ],
            ),
          ),
          if (maxCompleted == 0) ...[
            const SizedBox(height: 12),
            Text(
              S.of(context).noCompletedTasks,
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCompletedTasksBar({
    required String label,
    required int value,
    required int maxValue,
    required bool isHighlighted,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final ratio = maxValue == 0 ? 0.0 : value / maxValue;
    final barHeight = value == 0 ? 12.0 : 24.0 + (ratio * 110);
    final valueColor = isHighlighted ? cs.onSurface : cs.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            style: (theme.textTheme.titleSmall ?? const TextStyle()).copyWith(
              fontWeight: FontWeight.w800,
              color: valueColor,
              fontSize: 12,
            ),
            child: Text('$value'),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                height: barHeight,
                width: 28,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: isHighlighted
                        ? [
                            _PT.accent,
                            Color.alphaBlend(
                              Colors.white.withValues(alpha: 0.2),
                              _PT.accent,
                            ),
                          ]
                        : [
                            _PT.accent.withValues(alpha: 0.22),
                            _PT.accent.withValues(alpha: 0.40),
                          ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isHighlighted
                        ? _PT.accent.withValues(alpha: 0.85)
                        : _PT.accent.withValues(alpha: 0.1),
                  ),
                  boxShadow: [
                    if (isHighlighted)
                      BoxShadow(
                        color: _PT.accent.withValues(alpha: 0.22),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: isHighlighted ? FontWeight.w700 : FontWeight.w500,
              color: isHighlighted ? cs.onSurface : cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, color: _profileAccent, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildAvatar(Color textColor) {
    final avatarPath = _profile?.avatarPath;
    final hasAvatar =
        avatarPath != null &&
        avatarPath.isNotEmpty &&
        File(avatarPath).existsSync();
    final displayInitial = _displayName.isNotEmpty
        ? _displayName[0].toUpperCase()
        : 'P';

    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.35),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.55),
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipOval(
        child: hasAvatar
            ? Image.file(File(avatarPath), fit: BoxFit.cover)
            : _AvatarFallback(initial: displayInitial, textColor: textColor),
      ),
    );
  }
}

class _ProfileActionTile extends StatelessWidget {
  const _ProfileActionTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Text(
              title,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _AvatarFallback extends StatelessWidget {
  const _AvatarFallback({required this.initial, required this.textColor});
  final String initial;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        initial,
        style: TextStyle(
          fontSize: 36,
          fontWeight: FontWeight.w900,
          color: textColor,
        ),
      ),
    );
  }
}
