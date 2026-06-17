import 'dart:convert';

import 'package:flutter/material.dart';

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
    setState(() {
      _isLoading = true;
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
      });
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

  ImageProvider? _buildAvatarProvider(String? avatarBase64) {
    if (avatarBase64 == null || avatarBase64
        .trim()
        .isEmpty) {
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    // Дефолтный фоновый цвет, если у пользователя не выбран стиль (noColor)
    final int profileColorValue = _profile?.backgroundColorValue ?? 0;

    // isNoColor: значение 0 — это sentinel «без цвета» (Color(0x00000000)).
    // Сравнение с theme.cardColor убрано — оно давало ложный результат
    // при смене темы, так как cardColor меняется вместе с темой.
    final bool isNoColor = profileColorValue == 0;

    // Базовый цвет для градиента (если цвет есть)
    final backgroundColor = Color(isNoColor ? 0xFFE9E1F6 : profileColorValue);

    // Определяем цвет текста в зависимости от режима
    final textColor = isNoColor
        ? cs.onSurface
        : (backgroundColor.computeLuminance() > 0.5 ? Colors.black87 : Colors.white);

    return Scaffold(
      appBar: AppBar(
        title: Text(_profile?.name ?? S.of(context).profile),
        actions: [
          IconButton(
            onPressed: () => _load(forceRefresh: true),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_error!, textAlign: TextAlign.center),
        ),
      )
          : ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              // Если цвета нет — используем цвет карточки, иначе null (для работы градиента)
              color: isNoColor ? theme.cardColor : null,
              // Добавляем рамку в режиме noColor, как в карточках аналитики
              border: isNoColor
                  ? Border.all(color: cs.outlineVariant.withValues(alpha: 0.35))
                  : null,
              gradient: isNoColor
                  ? null
                  : LinearGradient(
                colors: [
                  backgroundColor,
                  Color.alphaBlend(
                    Colors.white.withValues(alpha: 0.7),
                    backgroundColor,
                  ),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              children: [
                _buildAvatar(profile: _profile, radius: 38),
                const SizedBox(height: 12),
                Text(
                  _profile?.name ?? S.of(context).unknownUser,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  S.of(context).remoteFTNum(_friends.length, _tasks.length),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: textColor.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            S.of(context).friends,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          if (_friends.isEmpty)
            Text(S.of(context).noFriendsRemote)
          else
            ..._friends.map(
                  (friend) => Card(
                child: ListTile(
                  leading: _buildAvatar(profile: friend, radius: 20),
                  title: Text(friend.name),
                ),
              ),
            ),
          const SizedBox(height: 20),
          Text(
            S.of(context).visibleShared,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          if (_tasks.isEmpty)
            Text(S.of(context).noShared)
          else
            ..._tasks.map(
                  (task) => Card(
                child: ListTile(
                  title: Text(task.title),
                  subtitle: Text(
                    '${task.todos.where((todo) => todo.isCompleted).length}/${task.todos.length} ${S.of(context).remoteTodo}',
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}