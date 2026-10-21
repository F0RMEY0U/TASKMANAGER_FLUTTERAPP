import 'dart:async';
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../generated/l10n.dart';
import '../services/image_utils.dart';
import '../services/profile_service.dart';
import '../services/remote_backend_service.dart';
import '../widgets/back_arrow_button.dart';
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
    final l10n = S.of(context);
    try {
      await _service.declineFriendRequest(requesterId: request.profile.id);
      _showMessage(l10n.friendRequestDeclined(request.profile.name));
    } catch (error) {
      _showMessage('$error', isError: true);
    }
  }

  Future<void> _cancelRequest(RemoteFriendRequest request) async {
    final l10n = S.of(context);
    try {
      await _service.cancelFriendRequest(friendId: request.profile.id);
      _showMessage(l10n.friendRequestCancelled(request.profile.name));
    } catch (error) {
      _showMessage('$error', isError: true);
    }
  }

  Future<void> _removeFriend(RemoteProfile profile) async {
    final l10n = S.of(context);
    final shouldRemove = await showCupertinoDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return CupertinoAlertDialog(
          title: Text(l10n.removeFriend),
          content: Text(l10n.removeFriendDesc(profile.name)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.delete),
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
      _showMessage(l10n.friendRemoved(profile.name));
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

    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const FriendSearchPage()));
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

  Widget _buildAvatar(RemoteProfile profile, {double size = 44}) {
    final radius = size / 2;
    final provider = _avatarProvider(profile.avatarBase64);
    if (provider != null) {
      return CircleAvatar(radius: radius, backgroundImage: provider);
    }

    return CircleAvatar(
      radius: radius,
      child: Text(
        profile.name.isEmpty ? '?' : profile.name[0].toUpperCase(),
        style: TextStyle(fontWeight: FontWeight.w900, fontSize: radius * 0.75),
      ),
    );
  }

  TextStyle _ui(double size, FontWeight weight, Color color) {
    return GoogleFonts.manrope(
      fontSize: size,
      fontWeight: weight,
      color: color,
    );
  }

  Widget _sectionHeader(String title, _FriendsPalette p, {Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
      child: Row(
        children: [
          Text(
            title.toUpperCase(),
            style: _ui(
              12,
              FontWeight.w800,
              p.muted,
            ).copyWith(letterSpacing: 1.2),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing],
        ],
      ),
    );
  }

  /// Белая карточка со строками, разделёнными тонкими линиями.
  Widget _groupCard(_FriendsPalette p, List<Widget> rows) {
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(22),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: p.divider),
            rows[i],
          ],
        ],
      ),
    );
  }

  Widget _buildFriendTile(RemoteProfile profile, _FriendsPalette p) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openRemoteProfile(profile),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
          child: Row(
            children: [
              _buildAvatar(profile),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  profile.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _ui(15, FontWeight.w700, p.ink),
                ),
              ),
              IconButton(
                tooltip: S.of(context).remove,
                onPressed: () => _removeFriend(profile),
                color: p.danger,
                icon: const Icon(Icons.person_remove_outlined, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRequestTile(RemoteFriendRequest request, _FriendsPalette p) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: p.isDark ? 0.2 : 0.06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => _openRemoteProfile(request.profile),
            child: Row(
              children: [
                _buildAvatar(request.profile, size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    request.profile.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _ui(16, FontWeight.w800, p.ink),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _pillButton(
                  label: S.of(context).decline,
                  background: p.secondary,
                  foreground: p.onSecondary,
                  onTap: () => _declineRequest(request),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _pillButton(
                  label: S.of(context).accept,
                  icon: Icons.check_rounded,
                  background: p.action,
                  foreground: p.onAction,
                  onTap: () => _acceptRequest(request),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOutgoingTile(RemoteFriendRequest request, _FriendsPalette p) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openRemoteProfile(request.profile),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
          child: Row(
            children: [
              Opacity(opacity: 0.7, child: _buildAvatar(request.profile)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  request.profile.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _ui(15, FontWeight.w700, p.muted),
                ),
              ),
              _pillButton(
                label: S.of(context).cancel,
                background: p.secondary,
                foreground: p.onSecondary,
                height: 36,
                onTap: () => _cancelRequest(request),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pillButton({
    required String label,
    required Color background,
    required Color foreground,
    required VoidCallback onTap,
    IconData? icon,
    double height = 44,
  }) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(height == 44 ? 14 : 999),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: foreground),
                const SizedBox(width: 6),
              ],
              Text(label, style: _ui(14, FontWeight.w800, foreground)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = _FriendsPalette.of(context);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        leading: BackArrowButton.ifCanPop(context),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              S.of(context).friends,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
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
            tooltip: S.of(context).addFriend,
            onPressed: _currentProfile == null || _isLoading
                ? null
                : _openSearchPage,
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
                      S.of(context).socialFeaturesDisabledTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      S.of(context).socialFeaturesFriendsDescription,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: _connectCurrentProfileToBackend,
                      icon: const Icon(Icons.cloud_done_outlined),
                      label: Text(S.of(context).enableSocialFeatures),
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
                  if (_incomingRequests.isNotEmpty) ...[
                    _sectionHeader(
                      S.of(context).incomingRequests,
                      palette,
                      trailing: Container(
                        constraints: const BoxConstraints(minWidth: 22),
                        height: 22,
                        padding: const EdgeInsets.symmetric(horizontal: 7),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD27A),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${_incomingRequests.length}',
                          style: _ui(
                            12,
                            FontWeight.w800,
                            const Color(0xFF3A2400),
                          ),
                        ),
                      ),
                    ),
                    ..._incomingRequests.map(
                      (request) => _buildRequestTile(request, palette),
                    ),
                    const SizedBox(height: 14),
                  ],
                  _sectionHeader(
                    S.of(context).friends,
                    palette,
                    trailing: _friends.isEmpty
                        ? null
                        : Text(
                            '${_friends.length}',
                            style: _ui(12, FontWeight.w800, palette.muted),
                          ),
                  ),
                  if (_friends.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.26),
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
                    _groupCard(palette, [
                      for (final profile in _friends)
                        _buildFriendTile(profile, palette),
                    ]),
                  if (_outgoingRequests.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _sectionHeader(S.of(context).outgoingRequests, palette),
                    _groupCard(palette, [
                      for (final request in _outgoingRequests)
                        _buildOutgoingTile(request, palette),
                    ]),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }
}

/// Цвета списка друзей и запросов для светлой и тёмной темы.
class _FriendsPalette {
  const _FriendsPalette({
    required this.isDark,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.divider,
    required this.danger,
    required this.secondary,
    required this.onSecondary,
    required this.action,
    required this.onAction,
  });

  final bool isDark;
  final Color surface;
  final Color ink;
  final Color muted;
  final Color divider;
  final Color danger;
  final Color secondary;
  final Color onSecondary;
  final Color action;
  final Color onAction;

  factory _FriendsPalette.of(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (theme.brightness == Brightness.dark) {
      return _FriendsPalette(
        isDark: true,
        surface: scheme.surfaceContainerHigh,
        ink: scheme.onSurface,
        muted: scheme.onSurfaceVariant,
        divider: scheme.outlineVariant.withValues(alpha: 0.4),
        danger: const Color(0xFFFF8A80),
        secondary: scheme.surfaceContainerHighest,
        onSecondary: scheme.onSurface,
        action: scheme.inverseSurface,
        onAction: scheme.onInverseSurface,
      );
    }
    return const _FriendsPalette(
      isDark: false,
      surface: Colors.white,
      ink: Color(0xFF221C17),
      muted: Color(0xFF6F6357),
      divider: Color(0xFFF1EBE3),
      danger: Color(0xFFA33A2F),
      secondary: Color(0xFFEFE8DF),
      onSecondary: Color(0xFF4D4135),
      action: Color(0xFF221C17),
      onAction: Colors.white,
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
  List<RemoteProfile> _searchResults = const <RemoteProfile>[];
  String _searchedQuery = '';
  Set<String> _friendIds = <String>{};
  Set<String> _incomingIds = <String>{};
  Set<String> _outgoingIds = <String>{};
  bool _isLoading = true;
  bool _isSending = false;
  String? _error;
  Timer? _searchDebounce;

  String get _query => _searchController.text.trim().toLowerCase();

  /// Ответ на текущий текст поиска ещё не пришёл.
  bool get _isSearching =>
      _currentProfile != null && _query.isNotEmpty && _searchedQuery != _query;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_handleSearchChanged);
    _loadData();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.removeListener(_handleSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _handleSearchChanged() {
    setState(() {});
    // Сервер ищет только по точному имени или id, поэтому запрос уходит,
    // когда пользователь перестал печатать.
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), _search);
  }

  Future<void> _search() async {
    final query = _query;
    if (query.isEmpty || _currentProfile == null) {
      return;
    }

    try {
      final results = await _service.searchProfiles(query);
      if (!mounted || query != _query) {
        return;
      }
      setState(() {
        _searchResults = results;
        _searchedQuery = query;
      });
    } catch (error) {
      if (!mounted || query != _query) {
        return;
      }
      setState(() {
        _searchResults = const <RemoteProfile>[];
        _searchedQuery = query;
      });
      _showMessage('$error', isError: true);
    }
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
          _searchResults = const <RemoteProfile>[];
          _friendIds = <String>{};
          _incomingIds = <String>{};
          _outgoingIds = <String>{};
          _isLoading = false;
        });
        return;
      }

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
        _friendIds = friends.map((friend) => friend.id).toSet();
        _incomingIds = incoming.map((request) => request.profile.id).toSet();
        _outgoingIds = outgoing.map((request) => request.profile.id).toSet();
        _isLoading = false;
        _searchedQuery = '';
      });
      unawaited(_search());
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

    if (query.isEmpty || query != _searchedQuery) {
      return const <RemoteProfile>[];
    }

    final profiles = _searchResults.where((profile) {
      if (currentProfile != null && profile.id == currentProfile.id) {
        return false;
      }
      if (_friendIds.contains(profile.id)) {
        return false;
      }
      if (_incomingIds.contains(profile.id) ||
          _outgoingIds.contains(profile.id)) {
        return false;
      }
      return profile.name.trim().toLowerCase() == query ||
          profile.id.trim().toLowerCase() == query;
    }).toList();

    profiles.sort(
      (left, right) =>
          left.name.toLowerCase().compareTo(right.name.toLowerCase()),
    );
    return profiles;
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

  Future<void> _sendFriendRequest(RemoteProfile profile) async {
    if (_isSending) {
      return;
    }

    setState(() {
      _isSending = true;
    });

    final l10n = S.of(context);
    try {
      await _service.sendFriendRequest(friendId: profile.id);
      if (!mounted) {
        return;
      }
      setState(() {
        _outgoingIds = {..._outgoingIds, profile.id};
      });
      _showMessage(l10n.friendRequestSent(profile.name));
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
      child: Text(profile.name.isEmpty ? '?' : profile.name[0].toUpperCase()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filteredProfiles = _filteredProfiles;

    return Scaffold(
      appBar: AppBar(
        leading: BackArrowButton.ifCanPop(context),
        title: Text(S.of(context).addFriends),
        actions: [
          IconButton(
            tooltip: S.of(context).refresh,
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
                hintText: S.of(context).searchProfileHint,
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
                S.of(context).searchProfileDescription,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _isLoading || _isSearching
                ? const Center(child: CircularProgressIndicator())
                : _currentProfile == null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        S.of(context).enableSocialFeaturesToSearch,
                        textAlign: TextAlign.center,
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
                : filteredProfiles.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        _query.isEmpty
                            ? S.of(context).searchProfileDescription
                            : S.of(context).noProfilesFound,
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
                            onPressed: _isSending
                                ? null
                                : () => _sendFriendRequest(profile),
                            child: Text(S.of(context).request),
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
