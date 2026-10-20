import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../generated/l10n.dart';
import '../services/remote_backend_service.dart';

class RemoteProfilePage extends StatefulWidget {
  const RemoteProfilePage({super.key, required this.profileId});

  final String profileId;

  @override
  State<RemoteProfilePage> createState() => _RemoteProfilePageState();
}

class _RemoteProfilePageState extends State<RemoteProfilePage> {
  final RemoteBackendService _service = RemoteBackendService.instance;

  RemoteProfile? _profile;
  List<RemoteProfile> _friends = const <RemoteProfile>[];
  List<RemoteTask> _tasks = const <RemoteTask>[];
  bool _isLoading = true;
  bool _isRefreshing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _service.revision.addListener(_handleRevision);
    _load();
  }

  @override
  void dispose() {
    _service.revision.removeListener(_handleRevision);
    super.dispose();
  }

  void _handleRevision() {
    _load();
  }

  Future<void> _load({bool forceRefresh = false}) async {
    // Пока профиль уже показан, обновление идёт в фоне: страница остаётся
    // как есть, крутится только значок обновления в шапке.
    setState(() {
      if (_profile == null) {
        _isLoading = true;
      } else {
        _isRefreshing = true;
      }
      _error = null;
    });

    try {
      final profile = await _service.fetchProfile(
        widget.profileId,
        forceRefresh: forceRefresh,
      );
      final friends = await _service.fetchFriends(
        widget.profileId,
        forceRefresh: forceRefresh,
      );
      final tasks = await _service.fetchTasks(
        widget.profileId,
        forceRefresh: forceRefresh,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _profile = profile;
        _friends = friends;
        _tasks = tasks;
        _isLoading = false;
        _isRefreshing = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      final hasProfile = _profile != null;
      setState(() {
        if (!hasProfile) {
          _error = '$error';
        }
        _isLoading = false;
        _isRefreshing = false;
      });
      if (hasProfile) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$error')));
      }
    }
  }

  ImageProvider? _buildAvatarProvider(String? avatarBase64) {
    if (avatarBase64 == null || avatarBase64.trim().isEmpty) {
      return null;
    }

    try {
      return MemoryImage(base64Decode(avatarBase64.trim()));
    } catch (_) {
      return null;
    }
  }

  Widget _buildAvatar({
    required RemoteProfile? profile,
    required double radius,
  }) {
    final avatarProvider = _buildAvatarProvider(profile?.avatarBase64);
    final initial = (profile?.name.isNotEmpty == true ? profile!.name[0] : '?')
        .toUpperCase();

    if (avatarProvider != null) {
      return CircleAvatar(radius: radius, backgroundImage: avatarProvider);
    }

    return CircleAvatar(
      radius: radius,
      child: Text(
        initial,
        style: TextStyle(fontWeight: FontWeight.w900, fontSize: radius * 0.75),
      ),
    );
  }

  TextStyle _ui(
    double size,
    FontWeight weight,
    Color color, {
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.manrope(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  TextStyle _display(double size, FontWeight weight, Color color) {
    return GoogleFonts.unbounded(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: -0.3,
    );
  }

  /// Цвет шапки — цвет профиля; без цвета — бежевый фон с тёмным текстом.
  ({Color background, Color foreground, bool isLight}) _heroColors(
    _RemotePalette p,
  ) {
    final value = _profile?.backgroundColorValue ?? 0;
    if (value == 0) {
      return (background: p.noColorHero, foreground: p.ink, isLight: true);
    }
    final color = Color(value);
    final isLight = color.computeLuminance() > 0.5;
    return (
      background: color,
      foreground: isLight ? const Color(0xFF221C17) : Colors.white,
      isLight: isLight,
    );
  }

  Widget _heroButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
    required Color foreground,
    double iconSize = 20,
    bool busy = false,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        type: MaterialType.transparency,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: busy ? null : onPressed,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: busy
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: foreground,
                      ),
                    )
                  : Icon(icon, size: iconSize, color: foreground),
            ),
          ),
        ),
      ),
    );
  }

  /// Верхняя строка шапки: «Назад», заголовок с линией и «Обновить».
  Widget _buildHeaderRow(Color fg) {
    return SizedBox(
      height: 64,
      child: Row(
        children: [
          _heroButton(
            icon: Icons.arrow_back_ios_new_rounded,
            iconSize: 18,
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => Navigator.of(context).maybePop(),
            foreground: fg,
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  S.of(context).profile,
                  textAlign: TextAlign.center,
                  // Тот же стиль, что у заголовка своего профиля.
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: fg,
                  ),
                ),
                const SizedBox(height: 4),
                // Линия под заголовком, как на странице своего профиля.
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
          _heroButton(
            icon: Icons.refresh_rounded,
            tooltip: MaterialLocalizations.of(
              context,
            ).refreshIndicatorSemanticLabel,
            onPressed: () => _load(forceRefresh: true),
            foreground: fg,
            busy: _isRefreshing || _isLoading,
          ),
        ],
      ),
    );
  }

  Widget _buildHero(_RemotePalette p) {
    final colors = _heroColors(p);
    final fg = colors.foreground;

    return Container(
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      padding: EdgeInsets.fromLTRB(8, MediaQuery.paddingOf(context).top, 8, 64),
      child: Column(
        children: [
          _buildHeaderRow(fg),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.isLight
                  ? p.track
                  : Colors.white.withValues(alpha: 0.6),
            ),
            child: _buildAvatar(profile: _profile, radius: 49),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              _profile?.name ?? S.of(context).unknownUser,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
                color: fg,
                letterSpacing: -0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStat({
    required IconData icon,
    required Color tint,
    required Color iconColor,
    required String value,
    required String label,
    required _RemotePalette p,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: tint,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, size: 20, color: iconColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: _display(22, FontWeight.w700, p.ink)),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _ui(12, FontWeight.w700, p.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatsCard(_RemotePalette p) {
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
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: _buildStat(
                icon: Icons.group_outlined,
                tint: p.friendsTint,
                iconColor: p.friendsIcon,
                value: '${_friends.length}',
                label: S.of(context).friends,
                p: p,
              ),
            ),
            VerticalDivider(width: 24, thickness: 1, color: p.divider),
            Expanded(
              child: _buildStat(
                icon: Icons.checklist_rtl_rounded,
                tint: p.tasksTint,
                iconColor: p.tasksIcon,
                value: '${_tasks.length}',
                label: S.of(context).sharedTasks,
                p: p,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text, _RemotePalette p) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        text.toUpperCase(),
        style: _ui(12, FontWeight.w800, p.muted, letterSpacing: 1.4),
      ),
    );
  }

  Widget _emptyBox(IconData icon, String text, _RemotePalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
      decoration: BoxDecoration(
        border: Border.all(color: p.dashed, width: 1.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(icon, size: 28, color: p.muted),
          const SizedBox(height: 8),
          Text(
            text,
            textAlign: TextAlign.center,
            style: _ui(13, FontWeight.w700, p.muted),
          ),
        ],
      ),
    );
  }

  Widget _buildFriends(_RemotePalette p) {
    if (_friends.isEmpty) {
      return _emptyBox(Icons.group_outlined, S.of(context).noFriendsRemote, p);
    }

    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          for (var i = 0; i < _friends.length; i++) ...[
            if (i > 0)
              Divider(height: 1, thickness: 1, indent: 16, color: p.divider),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    _buildAvatar(profile: _friends[i], radius: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _friends[i].name,
                        style: _ui(15, FontWeight.w800, p.ink),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTaskTile(RemoteTask task, _RemotePalette p, Color accent) {
    final done = task.todos.where((todo) => todo.isCompleted).length;
    final total = task.todos.length;
    final complete = total > 0 && done == total;
    final ratio = total == 0 ? 0.0 : done / total;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  task.title,
                  style: _ui(15, FontWeight.w800, p.ink, height: 1.35),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: complete ? p.successTint : p.chip,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$done/$total',
                  style: _display(
                    12,
                    FontWeight.w700,
                    complete ? p.successText : p.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 8,
                    backgroundColor: p.chip,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      complete ? p.success : accent,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                S.of(context).remoteTodo,
                style: _ui(12, FontWeight.w700, p.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = _RemotePalette.of(context);

    final heroColors = _heroColors(p);

    // Первая загрузка или ошибка: та же шапка в новом стиле, без старого AppBar.
    if (_profile == null) {
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: heroColors.isLight
            ? SystemUiOverlayStyle.dark
            : SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: p.background,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: heroColors.background,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(36),
                  ),
                ),
                padding: EdgeInsets.fromLTRB(
                  8,
                  MediaQuery.paddingOf(context).top,
                  8,
                  16,
                ),
                child: _buildHeaderRow(heroColors.foreground),
              ),
              Expanded(
                child: Center(
                  child: _error == null
                      ? const CircularProgressIndicator()
                      : Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            _error!,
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
    // Полоски прогресса окрашены в цвет профиля; светлый цвет плохо виден
    // на бежевом фоне, поэтому для него берётся синий.
    final accent = heroColors.isLight
        ? const Color(0xFF2B44A8)
        : heroColors.background;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: heroColors.isLight
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: p.background,
        body: RefreshIndicator(
          onRefresh: () => _load(forceRefresh: true),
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
                _buildHero(p),
                // Карточка со счётчиками наполовину заходит на шапку.
                Transform.translate(
                  offset: const Offset(0, -40),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildStatsCard(p),
                        const SizedBox(height: 24),
                        _sectionLabel(S.of(context).friends, p),
                        const SizedBox(height: 10),
                        _buildFriends(p),
                        const SizedBox(height: 24),
                        _sectionLabel(S.of(context).visibleShared, p),
                        const SizedBox(height: 10),
                        if (_tasks.isEmpty)
                          _emptyBox(
                            Icons.checklist_rtl_rounded,
                            S.of(context).noShared,
                            p,
                          )
                        else
                          for (final task in _tasks)
                            _buildTaskTile(task, p, accent),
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

/// Цвета страницы чужого профиля для светлой и тёмной темы.
class _RemotePalette {
  const _RemotePalette({
    required this.isDark,
    required this.background,
    required this.surface,
    required this.chip,
    required this.track,
    required this.divider,
    required this.dashed,
    required this.ink,
    required this.muted,
    required this.noColorHero,
    required this.friendsTint,
    required this.friendsIcon,
    required this.tasksTint,
    required this.tasksIcon,
    required this.success,
    required this.successTint,
    required this.successText,
  });

  final bool isDark;
  final Color background;
  final Color surface;
  final Color chip;
  final Color track;
  final Color divider;
  final Color dashed;
  final Color ink;
  final Color muted;
  final Color noColorHero;
  final Color friendsTint;
  final Color friendsIcon;
  final Color tasksTint;
  final Color tasksIcon;
  final Color success;
  final Color successTint;
  final Color successText;

  factory _RemotePalette.of(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (theme.brightness == Brightness.dark) {
      return _RemotePalette(
        isDark: true,
        background: theme.scaffoldBackgroundColor,
        surface: scheme.surfaceContainerHigh,
        chip: scheme.surfaceContainerHighest,
        track: scheme.outlineVariant,
        divider: scheme.outlineVariant.withValues(alpha: 0.5),
        dashed: scheme.outlineVariant,
        ink: scheme.onSurface,
        muted: scheme.onSurfaceVariant,
        noColorHero: scheme.surfaceContainerHigh,
        friendsTint: const Color(0xFF5A52B8).withValues(alpha: 0.24),
        friendsIcon: const Color(0xFFB9B3F2),
        tasksTint: const Color(0xFF8F5A10).withValues(alpha: 0.28),
        tasksIcon: const Color(0xFFF1C27D),
        success: const Color(0xFF7BC88A),
        successTint: const Color(0xFF2F7A45).withValues(alpha: 0.3),
        successText: const Color(0xFFA8E0B2),
      );
    }
    return _RemotePalette(
      isDark: false,
      background: theme.scaffoldBackgroundColor,
      surface: Colors.white,
      chip: const Color(0xFFEFE8DF),
      track: const Color(0xFFE2D9CD),
      divider: const Color(0xFFF1EBE3),
      dashed: const Color(0xFFCFC3B5),
      ink: const Color(0xFF221C17),
      muted: const Color(0xFF6F6357),
      noColorHero: const Color(0xFFEFE8DF),
      friendsTint: const Color(0xFFE6E4F8),
      friendsIcon: const Color(0xFF5A52B8),
      tasksTint: const Color(0xFFF6E8D2),
      tasksIcon: const Color(0xFF8F5A10),
      success: const Color(0xFF2F7A45),
      successTint: const Color(0xFFDDF0E2),
      successText: const Color(0xFF24502C),
    );
  }
}
