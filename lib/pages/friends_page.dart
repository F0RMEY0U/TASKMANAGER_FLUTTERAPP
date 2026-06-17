import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../generated/l10n.dart';
import '../services/image_utils.dart';
import '../services/profile_service.dart';
import '../services/remote_backend_service.dart';
import 'remote_profile_page.dart';

class FriendsPage extends StatefulWidget {
  const FriendsPage({super.key});

  @override
  State<FriendsPage> createState() => _FriendsPageState();
}

class _FriendsPageState extends State<FriendsPage> {
  final RemoteBackendService _service = RemoteBackendService.instance;

  RemoteProfile? _currentProfile;
  List<RemoteProfile> _friends = const <RemoteProfile>[];
  List<RemoteFriendRequest> _incomingRequests = const <RemoteFriendRequest>[];
  List<RemoteFriendRequest> _outgoingRequests = const <RemoteFriendRequest>[];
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
          _friends = const <RemoteProfile>[];
          _incomingRequests = const <RemoteFriendRequest>[];
          _outgoingRequests = const <RemoteFriendRequest>[];
          _isLoading = false;
        });
        return;
      }

      final friends = await _service.fetchFriends(
        currentProfile.id,
        forceRefresh: forceRefresh,
      );
      final incomingRequests = await _service.fetchIncomingFriendRequests(
        forceRefresh: forceRefresh,
      );
      final outgoingRequests = await _service.fetchOutgoingFriendRequests(
        forceRefresh: forceRefresh,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _currentProfile = currentProfile;
        _friends = friends;
        _incomingRequests = incomingRequests;
        _outgoingRequests = outgoingRequests;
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

  void _showMessage(
    String message, {
    bool isError = false,
  }) {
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

  Future<void> _connectCurrentProfileToBackend() async {
    try {
      final profile = await ProfileService.loadProfile();
      final name = profile.name.trim();
      if (name.isEmpty) {
        throw Exception(S.of(context).createFirst);
      }

      await _service.createProfile(
        name,
        avatarBase64: await ImageUtils.encodeFileToBase64(profile.avatarPath),
        backgroundColorValue: profile.backgroundColorValue,
      );
      await _loadData();
    } catch (error) {
      _showMessage('$error', isError: true);
    }
  }

  Future<void> _acceptRequest(RemoteFriendRequest request) async {
    try {
        await _service.acceptFriendRequest(requesterId: request.profile.id);
        _showMessage(S.of(context).snackFriend(request.profile.name));
    } catch (error) {
      _showMessage('$error', isError: true);
    }
  }

  Future<void> _declineRequest(RemoteFriendRequest request) async {
    try {
      await _service.declineFriendRequest(requesterId: request.profile.id);
      _showMessage('Request from ${request.profile.name} declined.');
    } catch (error) {
      _showMessage('$error', isError: true);
    }
  }

  Future<void> _cancelRequest(RemoteFriendRequest request) async {
    try {
      await _service.cancelFriendRequest(friendId: request.profile.id);
      _showMessage('Friend request to ${request.profile.name} cancelled.');
    } catch (error) {
      _showMessage('$error', isError: true);
    }
  }

  Future<void> _removeFriend(RemoteProfile profile) async {
    final shouldRemove = await showCupertinoDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return CupertinoAlertDialog(
          title: Text(S.of(context).removeFriend),
          content: Text(S.of(context).removeFriendDesc(profile.name)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(S.of(context).cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(S.of(context).delete),
            ),
          ],
        );
      },
    );

    if (shouldRemove != true) {
      return;
    }

    try {
      await _service.removeFriend(friendId: profile.id);
      _showMessage('${profile.name} removed from friends.');
    } catch (error) {
      _showMessage('$error', isError: true);
    }
  }

  Future<void> _openRemoteProfile(RemoteProfile profile) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => RemoteProfilePage(profileId: profile.id),
      ),
    );
  }

  Future<void> _openSearchPage() async {
    if (_currentProfile == null) {
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const FriendSearchPage()),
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

  Widget _buildAvatar(RemoteProfile profile, {double radius = 22}) {
    final provider = _avatarProvider(profile.avatarBase64);
    if (provider != null) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: provider,
      );
    }

    return CircleAvatar(
      radius: radius,
      child: Text(
        profile.name.isEmpty ? '?' : profile.name[0].toUpperCase(),
      ),
    );
  }

  Widget _buildFriendTile(RemoteProfile profile) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: () => _openRemoteProfile(profile),
        leading: _buildAvatar(profile),
        title: Text(profile.name),
        trailing: Wrap(
          spacing: 6,
          children: [
            TextButton(
              onPressed: () => _removeFriend(profile),
              child: Text(S.of(context).remove),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestTile(RemoteFriendRequest request) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: () => _openRemoteProfile(request.profile),
        leading: _buildAvatar(request.profile),
        title: Text(request.profile.name),
        trailing: Wrap(
          spacing: 6,
          children: [
            TextButton(
              onPressed: () => _declineRequest(request),
              child: const Text('Decline'),
            ),
            FilledButton.tonal(
              onPressed: () => _acceptRequest(request),
              child: const Text('Accept'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOutgoingTile(RemoteFriendRequest request) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: () => _openRemoteProfile(request.profile),
        leading: _buildAvatar(request.profile),
        title: Text(request.profile.name),
        trailing: TextButton(
          onPressed: () => _cancelRequest(request),
          child: Text(S.of(context).cancel),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(S.of(context).friends,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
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
            tooltip: 'Add friend',
            onPressed: _currentProfile == null || _isLoading ? null : _openSearchPage,
            icon: const Icon(Icons.person_add_alt_1_outlined),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _currentProfile == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.groups_2_outlined, size: 56),
                    const SizedBox(height: 16),
                    Text(
                      'Social features are not enabled yet.',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Enable them once to add friends, receive requests, and collaborate on shared tasks.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: _connectCurrentProfileToBackend,
                      icon: const Icon(Icons.cloud_done_outlined),
                      label: const Text('Enable social features'),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: () => _loadData(forceRefresh: true),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      _error!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ],
                  if (_friends.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest.withValues(
                          alpha: 0.26,
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Text(
                        S.of(context).noFriends,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    )
                    else
                    ..._friends.map(_buildFriendTile),
                  const SizedBox(height: 12),
                  if (_incomingRequests.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(
                      'Incoming requests',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._incomingRequests.map(_buildRequestTile),
                  ],
                  if (_outgoingRequests.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(
                      'Requests',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._outgoingRequests.map(_buildOutgoingTile),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }
}

class FriendSearchPage extends StatefulWidget {
  const FriendSearchPage({super.key});

  @override
  State<FriendSearchPage> createState() => _FriendSearchPageState();
}

class _FriendSearchPageState extends State<FriendSearchPage> {
  final RemoteBackendService _service = RemoteBackendService.instance;
  final TextEditingController _searchController = TextEditingController();

  RemoteProfile? _currentProfile;
  List<RemoteProfile> _profiles = const <RemoteProfile>[];
  Set<String> _friendIds = <String>{};
  Set<String> _incomingIds = <String>{};
  Set<String> _outgoingIds = <String>{};
  bool _isLoading = true;
  bool _isSending = false;
  String? _error;

  String get _query => _searchController.text.trim().toLowerCase();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_handleSearchChanged);
    _loadData();
  }

  @override
  void dispose() {
    _searchController.removeListener(_handleSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _handleSearchChanged() {
    setState(() {});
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
          _profiles = const <RemoteProfile>[];
          _friendIds = <String>{};
          _incomingIds = <String>{};
          _outgoingIds = <String>{};
          _isLoading = false;
        });
        return;
      }

      final profiles = await _service.fetchProfiles(
        forceRefresh: forceRefresh,
      );
      final friends = await _service.fetchFriends(
        currentProfile.id,
        forceRefresh: forceRefresh,
      );
      final incoming = await _service.fetchIncomingFriendRequests(
        forceRefresh: forceRefresh,
      );
      final outgoing = await _service.fetchOutgoingFriendRequests(
        forceRefresh: forceRefresh,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _currentProfile = currentProfile;
        _profiles = profiles;
        _friendIds = friends.map((friend) => friend.id).toSet();
        _incomingIds = incoming.map((request) => request.profile.id).toSet();
        _outgoingIds = outgoing.map((request) => request.profile.id).toSet();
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

  List<RemoteProfile> get _filteredProfiles {
    final query = _query;
    final currentProfile = _currentProfile;

    final profiles = _profiles.where((profile) {
      if (currentProfile != null && profile.id == currentProfile.id) {
        return false;
      }
      if (_friendIds.contains(profile.id)) {
        return false;
      }
      if (_incomingIds.contains(profile.id) || _outgoingIds.contains(profile.id)) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return profile.name.toLowerCase().contains(query) ||
          profile.id.toLowerCase().contains(query);
    }).toList();

    profiles.sort(
      (left, right) => left.name.toLowerCase().compareTo(right.name.toLowerCase()),
    );
    return profiles;
  }

  void _showMessage(
    String message, {
    bool isError = false,
  }) {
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

  Future<void> _sendFriendRequest(RemoteProfile profile) async {
    if (_isSending) {
      return;
    }

    setState(() {
      _isSending = true;
    });

    try {
      await _service.sendFriendRequest(friendId: profile.id);
      if (!mounted) {
        return;
      }
      setState(() {
        _outgoingIds = {..._outgoingIds, profile.id};
      });
      _showMessage('Friend request sent to ${profile.name}.');
    } catch (error) {
      _showMessage('$error', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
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

  Widget _buildAvatar(RemoteProfile profile) {
    final provider = _avatarProvider(profile.avatarBase64);
    if (provider != null) {
      return CircleAvatar(backgroundImage: provider);
    }

    return CircleAvatar(
      child: Text(
        profile.name.isEmpty ? '?' : profile.name[0].toUpperCase(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filteredProfiles = _filteredProfiles;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add friends'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _isLoading ? null : () => _loadData(forceRefresh: true),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: TextField(
              controller: _searchController,
              autofocus: false,
              decoration: InputDecoration(
                hintText: 'Search by name or profile ID',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.34,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Find profiles by name or exact profile ID.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _currentProfile == null
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Enable social features first to search for friends.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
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
                : filteredProfiles.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        _query.isEmpty
                            ? 'No available profiles to add right now.'
                            : 'No profiles found for your query.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: filteredProfiles.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final profile = filteredProfiles[index];
                      return Card(
                        child: ListTile(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  RemoteProfilePage(profileId: profile.id),
                            ),
                          ),
                          leading: _buildAvatar(profile),
                          title: Text(profile.name),
                          trailing: FilledButton.tonal(
                            onPressed:
                                _isSending ? null : () => _sendFriendRequest(profile),
                            child: const Text('Request'),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
