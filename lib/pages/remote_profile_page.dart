import 'dart:convert';

import 'package:flutter/material.dart';

import '../services/remote_backend_service.dart';

class RemoteProfilePage extends StatefulWidget {
  const RemoteProfilePage({
    super.key,
    required this.profileId,
  });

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
      return CircleAvatar(
        radius: radius,
        backgroundImage: avatarProvider,
      );
    }

    return CircleAvatar(
      radius: radius,
      child: Text(
        initial,
        style: TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: radius * 0.75,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = Color(
      _profile?.backgroundColorValue ?? 0xFFE9E1F6,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Profile'),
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
                child: Text(
                  _error!,
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: LinearGradient(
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
                        _profile?.name ?? 'Unknown user',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Friends: ${_friends.length} - Shared tasks: ${_tasks.length}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Friends',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 12),
                if (_friends.isEmpty)
                  const Text('No friends yet.')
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
                  'Visible Shared Tasks',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 12),
                if (_tasks.isEmpty)
                  const Text('No shared tasks for this user.')
                else
                  ..._tasks.map(
                    (task) => Card(
                      child: ListTile(
                        title: Text(task.title),
                        subtitle: Text(
                          '${task.todos.where((todo) => todo.isCompleted).length}/${task.todos.length} todo completed',
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
