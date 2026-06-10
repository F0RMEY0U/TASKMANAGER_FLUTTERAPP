import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../classes/eventmanager.dart';
import '../classes/taskmanager.dart';
import '../main.dart';
import '../notifications/notifications.dart';
import '../services/account_sync_service.dart';
import '../services/image_utils.dart';
import '../services/profile_service.dart';
import '../services/remote_backend_service.dart';
import '../theme/bloc/theme_bloc.dart';
import '../generated/l10n.dart';
import '../widgets/lang_picker.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    this.showAccountSection = true,
  });

  final bool showAccountSection;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _darkMode = false;
  bool _autoTheme = false;
  TimeOfDay _startTime = const TimeOfDay(hour: 22, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 7, minute: 0);
  String _selectedHour = '22';
  String _selectedMinute = '00';
  bool _isDeletingProfile = false;
  bool _isSigningOut = false;
  String? _profileId;

  RewardedAd? _rewardedAd;
  bool _isAdLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    if (!kIsWeb) {
      _loadRewardedAd();
    }
  }

  void _loadRewardedAd() {
    RewardedAd.load(
      adUnitId: 'ca-app-pub-6838387589622188/8725454515',
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          setState(() {
            _rewardedAd = ad;
            _isAdLoaded = true;
          });
        },
        onAdFailedToLoad: (error) {
          debugPrint('Ошибка загрузки рекламы: $error');
          _isAdLoaded = false;
        },
      ),
    );
  }

  void _showAd() {
    if (_isAdLoaded && _rewardedAd != null) {
      _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _isAdLoaded = false;
          _loadRewardedAd();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          _isAdLoaded = false;
          _loadRewardedAd();
        },
      );

      _rewardedAd!.show(onUserEarnedReward: (ad, reward) {
        debugPrint('Reward earned: ${reward.amount}');
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.of(context).adLoad)),
      );
      if (!_isAdLoaded) _loadRewardedAd();
    }
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final currentUserId = await RemoteBackendService.instance.loadCurrentUserId();
    final normalizedProfileId = currentUserId?.trim();
    if (!mounted) {
      return;
    }
    setState(() {
      _darkMode = prefs.getBool('darkMode') ?? false;
      _autoTheme = prefs.getBool('autoTheme') ?? false;
      _startTime = TimeOfDay(
        hour: prefs.getInt('startTimeHour') ?? 22,
        minute: prefs.getInt('startTimeMinute') ?? 0,
      );
      _endTime = TimeOfDay(
        hour: prefs.getInt('endTimeHour') ?? 7,
        minute: prefs.getInt('endTimeMinute') ?? 0,
      );
      _profileId = normalizedProfileId == null || normalizedProfileId.isEmpty
          ? null
          : normalizedProfileId;
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', _darkMode);
    await prefs.setBool('autoTheme', _autoTheme);
    await prefs.setInt('startTimeHour', _startTime.hour);
    await prefs.setInt('startTimeMinute', _startTime.minute);
    await prefs.setInt('endTimeHour', _endTime.hour);
    await prefs.setInt('endTimeMinute', _endTime.minute);
  }

  Future<void> _launchPatreon() async {
    final Uri url = Uri.parse('https://www.patreon.com/ABTManager');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint('Could not launch $url');
    }
  }

  void _showSupportMenu(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) => const SizedBox.shrink(),
      transitionBuilder: (context, anim1, anim2, child) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: anim1, curve: Curves.easeOutBack),
          child: FadeTransition(
            opacity: anim1,
            child: AlertDialog(
              backgroundColor: _darkMode
                  ? theme.dialogTheme.backgroundColor ??
                      theme.colorScheme.surface
                  : theme.cardColor,
              scrollable: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              title: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer.withValues(alpha: 0.5),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.favorite_rounded,
                      color: colorScheme.primary,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    S.of(context).supportMe.toUpperCase(),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildSupportTile(
                    context: context,
                    title: S.of(context).patreon,
                    subtitle: S.of(context).patreonSub,
                    icon: Icons.rocket_launch_rounded,
                    color: Colors.orange.shade700,
                    onTap: () {
                      Navigator.pop(context);
                      _launchPatreon();
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildSupportTile(
                    context: context,
                    title: S.of(context).watchAd,
                    subtitle: S.of(context).supportAd,
                    icon: Icons.play_circle_filled_rounded,
                    color: Colors.blue.shade600,
                    onTap: () {
                      Navigator.pop(context);
                      _showAd();
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSupportTile({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
            color: theme.dividerColor.withValues(alpha: 0.1),
            width: 1
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectTime(BuildContext context, bool isStartTime) async {
    TimeOfDay currentTime = isStartTime ? _startTime : _endTime;
    _selectedHour = currentTime.hour.toString().padLeft(2, '0');
    _selectedMinute = currentTime.minute.toString().padLeft(2, '0');

    showDialog(
      context: context,
      builder: (BuildContext context) {
        final FixedExtentScrollController hourController =
        FixedExtentScrollController(initialItem: int.parse(_selectedHour));
        final FixedExtentScrollController minuteController =
        FixedExtentScrollController(
          initialItem: int.parse(_selectedMinute),
        );

        return AlertDialog(
          contentPadding: EdgeInsets.zero,
          content: Container(
            width: 300,
            height: 300,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: ListWheelScrollView.useDelegate(
                    controller: hourController,
                    itemExtent: 50,
                    useMagnifier: true,
                    magnification: 1.5,
                    onSelectedItemChanged: (index) {
                      _selectedHour = (index % 24).toString().padLeft(2, '0');
                    },
                    childDelegate: ListWheelChildLoopingListDelegate(
                      children: List.generate(24, (index) {
                        return Center(
                          child: Text(
                            index.toString().padLeft(2, '0'),
                            style: const TextStyle(fontSize: 20),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
                const Text(':', style: TextStyle(fontSize: 30)),
                Expanded(
                  child: ListWheelScrollView.useDelegate(
                    controller: minuteController,
                    itemExtent: 50,
                    useMagnifier: true,
                    magnification: 1.5,
                    onSelectedItemChanged: (index) {
                      _selectedMinute = (index % 60).toString().padLeft(2, '0');
                    },
                    childDelegate: ListWheelChildLoopingListDelegate(
                      children: List.generate(60, (index) {
                        return Center(
                          child: Text(
                            index.toString().padLeft(2, '0'),
                            style: const TextStyle(fontSize: 20),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(S.of(context).cancel),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  final newTime = TimeOfDay(
                    hour: int.parse(_selectedHour),
                    minute: int.parse(_selectedMinute),
                  );
                  if (isStartTime) {
                    _startTime = newTime;
                  } else {
                    _endTime = newTime;
                  }
                  _saveSettings().then((_) {
                    if (_autoTheme && context.mounted) {
                      context.read<ThemeBloc>().add(LoadTheme());
                    }
                  });
                });
                Navigator.pop(context);
              },
              child: Text(S.of(context).done),
            ),
          ],
        );
      },
    );
  }

  Future<void> _changeLanguage(Locale locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('languageCode', locale.languageCode);
    if (mounted) {
      MyApp.setLocale(context, locale);
    }
  }

  String _getCurrentLanguageName(BuildContext context) {
    final locale = Localizations.localeOf(context);
    switch (locale.languageCode) {
      case 'en':
        return S.of(context).english.toUpperCase();
      case 'ru':
        return S.of(context).russian.toUpperCase();
      case 'uk':
        return S.of(context).ukrainian.toUpperCase();
      default:
        return '';
    }
  }

  Future<void> _copyProfileId() async {
    final profileId = _profileId;
    if (profileId == null || profileId.isEmpty) {
      return;
    }

    await Clipboard.setData(ClipboardData(text: profileId));
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(S.of(context).idCopied)),
    );
  }

  Future<void> _confirmDeleteProfile() async {
    if (_isDeletingProfile) {
      return;
    }

    final theme = Theme.of(context);

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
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
                        color: theme.colorScheme.error.withValues(alpha: 0.1),
                        border: Border.all(
                          color: theme.colorScheme.error.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.delete_outline_rounded,
                          color: theme.colorScheme.error,
                          size: 26,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            S.of(context).deleteProfile,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            S.of(context).unDone,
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
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.error.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: theme.colorScheme.error.withValues(alpha: 0.1),
                    ),
                  ),
                  child: Text(
                    S.of(context).deleteSubtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(dialogContext).pop(false),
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
                        onPressed: () => Navigator.of(dialogContext).pop(true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.error,
                          foregroundColor: theme.colorScheme.onError,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: Text(S.of(context).delete),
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

    if (shouldDelete != true) {
      return;
    }

    await _deleteProfile();
  }

  Future<void> _deleteProfile() async {
    setState(() {
      _isDeletingProfile = true;
    });

    try {
      final remoteService = RemoteBackendService.instance;
      final currentRemoteUserId = await remoteService.loadCurrentUserId();
      if (currentRemoteUserId != null && currentRemoteUserId.isNotEmpty) {
        await remoteService.deleteCurrentProfile();
      } else {
        await remoteService.clearLocalAuthState();
      }

      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await user.delete();
      }

      await AccountSyncService.instance.signOut(
        clearLocalState: false,
      );

      await TaskManager().clearAllTasks();
      await EventManager().clearAllEvents();
      await LocalNotifications.clearAllNotifications();
      await ProfileService.clearProfile();
      ImageUtils.clearImageCache();

      if (!mounted) {
        return;
      }

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AppEntryPage()),
            (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String errorMessage = S.of(context).errorDelete;
      if (e.code == 'requires-recent-login') {
        errorMessage = S.of(context).securityPurpose;
      } else {
        errorMessage = e.message ?? errorMessage;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.red.shade600,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$error'),
          backgroundColor: Colors.red.shade600,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isDeletingProfile = false;
        });
      }
    }
  }

  Future<void> _signOut() async {
    if (_isSigningOut || _isDeletingProfile) {
      return;
    }

    setState(() {
      _isSigningOut = true;
    });

    try {
      await AccountSyncService.instance.signOut();
      await LocalNotifications.clearAllNotifications();
      ImageUtils.clearImageCache();

      if (!mounted) {
        return;
      }

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AppEntryPage()),
        (route) => false,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$error'),
          backgroundColor: Colors.red.shade600,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSigningOut = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final cardColor = theme.cardColor;
    final shadowColor = theme.shadowColor.withValues(alpha: 0.1);
    final textColor = theme.colorScheme.onSurfaceVariant;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(S.of(context).settings,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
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
        centerTitle: true,
        elevation: 0,
      ),
      body: Stack(
        children: [
          BlocBuilder<ThemeBloc, ThemeState>(
            builder: (context, state) {
              return ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  _buildSettingsSection(
                    context,
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(
                            Icons.brightness_4_outlined,
                            color: primaryColor,
                          ),
                          title: Text(S.of(context).darkTheme),
                          trailing: Switch(
                            value: state.isDarkMode,
                            onChanged: !_autoTheme
                                ? (bool value) {
                              context.read<ThemeBloc>().add(
                                ToggleTheme(isDarkMode: value),
                              );
                              setState(() {
                                _darkMode = value;
                                _saveSettings();
                              });
                            }
                                : null,
                          ),
                        ),
                        const Divider(height: 1, indent: 16, endIndent: 16),
                        ListTile(
                          leading: Icon(
                            Icons.watch_later_outlined,
                            color: primaryColor,
                          ),
                          title: Text(S.of(context).autoThemeChange),
                          trailing: Switch(
                            value: _autoTheme,
                            onChanged: (bool value) {
                              setState(() {
                                _autoTheme = value;
                                _saveSettings().then((_) {
                                  if (context.mounted) {
                                    context.read<ThemeBloc>().add(LoadTheme());
                                  }
                                });
                              });
                            },
                          ),
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          child: _autoTheme
                              ? Column(
                            children: [
                              ListTile(
                                contentPadding: const EdgeInsets.only(
                                  left: 64,
                                  right: 16,
                                ),
                                title:
                                Text(S.of(context).darkThemeOnTime),
                                trailing: TextButton(
                                  onPressed: () =>
                                      _selectTime(context, true),
                                  child: Text(_startTime.format(context)),
                                ),
                              ),
                              ListTile(
                                contentPadding: const EdgeInsets.only(
                                  left: 64,
                                  right: 16,
                                ),
                                title:
                                Text(S.of(context).darkThemeOffTime),
                                trailing: TextButton(
                                  onPressed: () =>
                                      _selectTime(context, false),
                                  child: Text(_endTime.format(context)),
                                ),
                              ),
                            ],
                          )
                              : const SizedBox.shrink(),
                        ),
                        const Divider(height: 1, indent: 16, endIndent: 16),
                        ListTile(
                          leading: Icon(
                            Icons.language_outlined,
                            color: primaryColor,
                          ),
                          title: Text(S.of(context).language),
                          trailing: Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: Text(
                              _getCurrentLanguageName(context),
                              style: TextStyle(
                                color: textColor,
                              ),
                            ),
                          ),
                          onTap: () => showLanguageSelectionDialog(
                            context,
                            onLanguageSelected: (locale) =>
                                _changeLanguage(locale),
                          ),
                        ),
                        const Divider(height: 1, indent: 16, endIndent: 16),
                      ],
                    ),
                  ),
                  if (widget.showAccountSection) ...[
                    const SizedBox(height: 16),
                    _buildSettingsSection(
                      context,
                      child: Column(
                        children: [
                          ListTile(
                            leading: Icon(
                              Icons.fingerprint_rounded,
                              color: primaryColor,
                            ),
                            title: Text(S.of(context).profileID),
                            trailing: _profileId == null
                                ? null
                                : IconButton(
                                    onPressed: _copyProfileId,
                                    icon: Icon(
                                      Icons.copy_rounded,
                                      color: primaryColor,
                                    ),
                                  ),
                          ),
                          const Divider(height: 1, indent: 16, endIndent: 16),
                          ListTile(
                            enabled: !_isSigningOut && !_isDeletingProfile,
                            leading: Icon(
                              Icons.logout_rounded,
                              color: primaryColor,
                            ),
                            title: Text(S.of(context).signOut),
                            trailing: _isSigningOut
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                    ),
                                  )
                                : Icon(
                                    Icons.chevron_right_rounded,
                                    color: primaryColor,
                                  ),
                            onTap: _signOut,
                          ),
                          const Divider(height: 1, indent: 16, endIndent: 16),
                          ListTile(
                            enabled: !_isDeletingProfile,
                            leading: Icon(
                              Icons.delete_forever_outlined,
                              color: Colors.red.shade600,
                            ),
                            title: Text(
                              S.of(context).deleteProfile,
                              style: TextStyle(
                                color: Colors.red.shade700,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            trailing: _isDeletingProfile
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                    ),
                                  )
                                : Icon(
                                    Icons.chevron_right_rounded,
                                    color: Colors.red.shade300,
                                  ),
                            onTap: _confirmDeleteProfile,
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 120),
                ],
              );
            },
          ),
          Positioned(
            bottom: 50,
            right: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: () => _showSupportMenu(context),
                  child: Container(
                    clipBehavior: Clip.antiAlias,
                    width: 65,
                    height: 65,
                    decoration: BoxDecoration(
                      color: _darkMode
                          ? Theme.of(context).primaryColor.withAlpha(25)
                          : cardColor,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: shadowColor,
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.favorite_border,
                      color: primaryColor,
                      size: 32,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(BuildContext context, {required Widget child}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}
