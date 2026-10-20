import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../classes/events/eventmanager.dart';
import '../classes/tasks/taskmanager.dart';
import '../generated/l10n.dart';
import '../main.dart';
import '../notifications/notifications.dart';
import '../services/account_sync_service.dart';
import '../services/firebase_auth_service.dart';
import '../services/image_utils.dart';
import '../services/local_image_cleanup_service.dart';
import '../services/profile_service.dart';
import '../services/remote_backend_service.dart';
import '../theme/bloc/theme_bloc.dart';
import '../widgets/back_arrow_button.dart';
import '../widgets/lang_picker.dart';

class _ST {
  static const double cardRadius = 20;
  static const double tileRadius = 14;
  static const double chipRadius = 10;

  static const double sectionGap = 20;
  static const double innerPad = 16;

  static const double accentStripeW = 4;
  static const double accentStripeH = 22;
  static const double accentStripeR = 2;
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, this.showAccountSection = true});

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
  bool _isSettingPassword = false;
  bool _canSetPassword = false;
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

      _rewardedAd!.show(
        onUserEarnedReward: (ad, reward) {
          debugPrint('Reward earned: ${reward.amount}');
        },
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(S.of(context).adLoad)));
      if (!_isAdLoaded) _loadRewardedAd();
    }
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final currentUserId = await RemoteBackendService.instance
        .loadCurrentUserId();
    final normalizedProfileId = currentUserId?.trim();
    final canSetPassword =
        FirebaseAuthService.instance.currentUserCanSetPassword;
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
      _canSetPassword = canSetPassword;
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

  Future<void> _launchPrivacy() async {
    final Uri url = Uri.parse('https://taskmanger.digital/privacy');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint('Could not launch $url');
    }
  }

  Future<void> _launchTerms() async {
    final Uri url = Uri.parse('https://taskmanger.digital/terms');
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
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 24.0,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              title: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer.withValues(
                        alpha: 0.5,
                      ),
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
          width: 1,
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
                child: Icon(icon, color: color, size: 24),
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
                color: theme.colorScheme.onSurfaceVariant.withValues(
                  alpha: 0.5,
                ),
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
      barrierDismissible: true,
      builder: (BuildContext context) {
        final FixedExtentScrollController hourController =
            FixedExtentScrollController(initialItem: int.parse(_selectedHour));
        final FixedExtentScrollController minuteController =
            FixedExtentScrollController(
              initialItem: int.parse(_selectedMinute),
            );

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              child: Container(
                width: 340,
                decoration: BoxDecoration(
                  color: Theme.of(context).dialogBackgroundColor,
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
                            Theme.of(
                              context,
                            ).primaryColor.withValues(alpha: 0.1),
                            Theme.of(
                              context,
                            ).primaryColor.withValues(alpha: 0.05),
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
                              color: Theme.of(
                                context,
                              ).primaryColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.schedule_outlined,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  S.of(context).selectTime,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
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
                                      Theme.of(
                                        context,
                                      ).primaryColor.withValues(alpha: 0.08),
                                      Theme.of(
                                        context,
                                      ).primaryColor.withValues(alpha: 0.12),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Theme.of(
                                      context,
                                    ).primaryColor.withValues(alpha: 0.2),
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Theme.of(
                                        context,
                                      ).primaryColor.withValues(alpha: 0.1),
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
                                        _selectedHour = (index % 24)
                                            .toString()
                                            .padLeft(2, '0');
                                      });
                                    },
                                    childDelegate:
                                        ListWheelChildLoopingListDelegate(
                                          children: List.generate(24, (index) {
                                            final hour = index
                                                .toString()
                                                .padLeft(2, '0');
                                            final isSelected =
                                                hour == _selectedHour;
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
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      child: const Text(
                                        ':',
                                        style: TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.w600,
                                        ),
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
                                        _selectedMinute = (index % 60)
                                            .toString()
                                            .padLeft(2, '0');
                                      });
                                    },
                                    childDelegate:
                                        ListWheelChildLoopingListDelegate(
                                          children: List.generate(60, (index) {
                                            final minute = index
                                                .toString()
                                                .padLeft(2, '0');
                                            final isSelected =
                                                minute == _selectedMinute;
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
                    Container(
                      padding: const EdgeInsets.all(24),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton(
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              Navigator.pop(context);
                            },
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: Theme.of(
                                    context,
                                  ).dividerColor.withValues(alpha: 0.3),
                                ),
                              ),
                            ),
                            child: Text(
                              S.of(context).cancel,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.color
                                    ?.withValues(alpha: 0.8),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Theme.of(context).primaryColor,
                                  Theme.of(
                                    context,
                                  ).primaryColor.withValues(alpha: 0.8),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Theme.of(
                                    context,
                                  ).primaryColor.withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: () {
                                HapticFeedback.lightImpact();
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
                                      context.read<ThemeBloc>().add(
                                        LoadTheme(),
                                      );
                                    }
                                  });
                                });
                                Navigator.pop(context);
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

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(S.of(context).idCopied)));
  }

  Future<void> _showSetPasswordDialog() async {
    if (_isSettingPassword) {
      return;
    }

    final newPassword = await showSetPasswordDialog(context);

    if (!mounted || newPassword == null) {
      return;
    }

    setState(() {
      _isSettingPassword = true;
    });

    try {
      await FirebaseAuthService.instance.setPasswordForCurrentUser(
        password: newPassword,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _canSetPassword = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(S.of(context).addPass)));
    } on FirebaseAuthException catch (error) {
      if (!mounted) {
        return;
      }

      final message = _setPasswordErrorMessage(error);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red.shade600),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$error'), backgroundColor: Colors.red.shade600),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSettingPassword = false;
        });
      }
    }
  }

  String _setPasswordErrorMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'requires-recent-login':
        return S.of(context).securityPurpose;
      case 'operation-not-allowed':
        return S.of(context).notEnabled;
      case 'credential-already-in-use':
      case 'email-already-in-use':
        return S.of(context).alreadyInUse;
      case 'provider-already-linked':
        return S.of(context).passSet;
      case 'weak-password':
        return S.of(context).weakPass;
      default:
        return error.message ?? '$error';
    }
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
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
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

      await AccountSyncService.instance.signOut(clearLocalState: false);

      await TaskManager().clearAllTasks();
      await EventManager().clearAllEvents();
      await LocalNotifications.clearAllNotifications();
      await ProfileService.clearProfile();
      await LocalImageCleanupService.cleanupOrphanedImages(
        minimumAge: Duration.zero,
      );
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
        SnackBar(content: Text('$error'), backgroundColor: Colors.red.shade600),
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
        SnackBar(content: Text('$error'), backgroundColor: Colors.red.shade600),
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
    final cs = theme.colorScheme;
    final primary = cs.primary;

    return Scaffold(
      appBar: AppBar(
        leading: BackArrowButton.ifCanPop(context),
        title: Column(
          children: [
            Text(
              S.of(context).settings,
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
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Stack(
        children: [
          BlocBuilder<ThemeBloc, ThemeState>(
            builder: (context, state) {
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 140),
                children: [
                  _SectionHeader(
                    icon: Icons.palette_outlined,
                    label: S.of(context).appearance,
                    color: primary,
                  ),
                  const SizedBox(height: 10),
                  _SettingsCard(
                    children: [
                      _SettingsTile(
                        icon: Icons.brightness_4_outlined,
                        iconColor: primary,
                        title: S.of(context).darkTheme,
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
                      _Divider(),
                      _SettingsTile(
                        icon: Icons.schedule_outlined,
                        iconColor: primary,
                        title: S.of(context).autoThemeChange,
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
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeInOut,
                        child: _autoTheme
                            ? _AutoThemeSchedule(
                                startTime: _startTime,
                                endTime: _endTime,
                                onStartTap: () => _selectTime(context, true),
                                onEndTap: () => _selectTime(context, false),
                                primaryColor: primary,
                              )
                            : const SizedBox.shrink(),
                      ),
                      _Divider(),
                      _SettingsTile(
                        icon: Icons.language_outlined,
                        iconColor: primary,
                        title: S.of(context).language,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _getCurrentLanguageName(context),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: cs.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 20,
                              color: cs.onSurfaceVariant,
                            ),
                          ],
                        ),
                        onTap: () => showLanguageSelectionDialog(
                          context,
                          onLanguageSelected: (locale) =>
                              _changeLanguage(locale),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: _ST.sectionGap),
                  _SectionHeader(
                    icon: Icons.library_books_rounded,
                    label: S.of(context).legal,
                    color: primary,
                  ),
                  const SizedBox(height: 10),
                  _SettingsCard(
                    children: [
                      _SettingsTile(
                        icon: Icons.privacy_tip,
                        iconColor: primary,
                        title: S.of(context).privacy,
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          color: primary,
                        ),
                        onTap: _launchPrivacy,
                      ),
                      _Divider(),
                      _SettingsTile(
                        icon: Icons.verified_user,
                        iconColor: primary,
                        title: S.of(context).terms,
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          color: primary,
                        ),
                        onTap: _launchTerms,
                      ),
                    ],
                  ),
                  if (widget.showAccountSection) ...[
                    const SizedBox(height: _ST.sectionGap),
                    _SectionHeader(
                      icon: Icons.manage_accounts_outlined,
                      label: S.of(context).account,
                      color: primary,
                    ),
                    const SizedBox(height: 10),
                    _SettingsCard(
                      children: [
                        _SettingsTile(
                          icon: Icons.fingerprint_rounded,
                          iconColor: primary,
                          title: S.of(context).profileID,
                          subtitle: _profileId != null
                              ? _ObfuscatedId(id: _profileId!)
                              : null,
                          trailing: _profileId == null
                              ? null
                              : IconButton(
                                  onPressed: _copyProfileId,
                                  icon: Icon(
                                    Icons.copy_rounded,
                                    color: primary,
                                    size: 20,
                                  ),
                                ),
                        ),
                        if (_canSetPassword) ...[
                          _Divider(),
                          _SettingsTile(
                            icon: Icons.lock_reset_rounded,
                            iconColor: primary,
                            title: S.of(context).setPassword,
                            subtitle: Text(
                              S.of(context).passAndEmail,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            enabled:
                                !_isSettingPassword &&
                                !_isSigningOut &&
                                !_isDeletingProfile,
                            trailing: _isSettingPassword
                                ? _MiniSpinner()
                                : Icon(
                                    Icons.chevron_right_rounded,
                                    color: primary,
                                  ),
                            onTap: _showSetPasswordDialog,
                          ),
                        ],
                        _Divider(),
                        _SettingsTile(
                          icon: Icons.logout_rounded,
                          iconColor: primary,
                          title: S.of(context).signOut,
                          enabled: !_isSigningOut && !_isDeletingProfile,
                          trailing: _isSigningOut
                              ? _MiniSpinner()
                              : Icon(
                                  Icons.chevron_right_rounded,
                                  color: primary,
                                ),
                          onTap: _signOut,
                        ),
                        _Divider(),
                        _SettingsTile(
                          icon: Icons.delete_forever_outlined,
                          iconColor: Colors.red.shade600,
                          title: S.of(context).deleteProfile,
                          titleColor: Colors.red.shade700,
                          titleBold: true,
                          enabled: !_isDeletingProfile,
                          trailing: _isDeletingProfile
                              ? _MiniSpinner(color: Colors.red.shade400)
                              : Icon(
                                  Icons.chevron_right_rounded,
                                  color: Colors.red.shade300,
                                ),
                          onTap: _confirmDeleteProfile,
                        ),
                      ],
                    ),
                  ],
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
                          : Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Theme.of(
                            context,
                          ).shadowColor.withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.favorite_border,
                      color: Theme.of(context).colorScheme.primary,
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
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: _ST.accentStripeW,
          height: _ST.accentStripeH,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(_ST.accentStripeR),
          ),
        ),
        const SizedBox(width: 10),
        Icon(icon, size: 17, color: color),
        const SizedBox(width: 6),
        Text(
          label.toUpperCase(),
          style: theme.textTheme.labelMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
          ),
        ),
      ],
    );
  }
}

Future<String?> showSetPasswordDialog(BuildContext context) {
  return showGeneralDialog<String>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (context, animation, secondaryAnimation) {
      return const _SetPasswordDialog();
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeInCubic,
      );

      return FadeTransition(
        opacity: CurvedAnimation(
          parent: animation,
          curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
        ),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.85, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _SetPasswordDialog extends StatefulWidget {
  const _SetPasswordDialog();

  @override
  State<_SetPasswordDialog> createState() => _SetPasswordDialogState();
}

class _SetPasswordDialogState extends State<_SetPasswordDialog> {
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  bool _obscurePassword = true;
  bool _confirmTouched = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _passwordFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  String _strengthLabel(int score) {
    if (score <= 1) return S.of(context).weak;
    if (score == 2) return S.of(context).medium;
    if (score == 3) return S.of(context).good;
    return S.of(context).strong;
  }

  int _passwordScore(String password) {
    if (password.isEmpty) return 0;
    var score = 0;
    if (password.length >= 8) score++;
    if (password.length >= 12) score++;
    if (RegExp(r'[A-Z]').hasMatch(password) &&
        RegExp(r'[a-z]').hasMatch(password)) {
      score++;
    }
    if (RegExp(r'[0-9]').hasMatch(password) ||
        RegExp(r'[^A-Za-z0-9]').hasMatch(password)) {
      score++;
    }
    return score.clamp(0, 4);
  }

  Color _strengthColor(int score, ColorScheme scheme) {
    switch (score) {
      case 0:
      case 1:
        return scheme.error;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.amber.shade700;
      default:
        return Colors.green;
    }
  }

  void _trySubmit(bool canSubmit, String password) {
    if (canSubmit) Navigator.of(context).pop(password);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final password = _passwordController.text;
    final confirm = _confirmController.text;
    final score = _passwordScore(password);

    final confirmMismatch =
        _confirmTouched && confirm.isNotEmpty && confirm != password;
    final canSubmit = password.length >= 8 && password == confirm;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.lock_outline,
                  color: scheme.onPrimaryContainer,
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                S.of(context).setPassword,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                S.of(context).strongPass,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                autocorrect: false,
                enableSuggestions: false,
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.next,
                textAlign: TextAlign.start,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _confirmFocus.requestFocus(),
                decoration: InputDecoration(
                  labelText: S.of(context).password,
                  filled: true,
                  fillColor: scheme.surfaceContainerHighest.withValues(
                    alpha: .4,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: IconButton(
                    tooltip: _obscurePassword
                        ? S.of(context).show
                        : S.of(context).hide,
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              AnimatedOpacity(
                opacity: password.isEmpty ? 0 : 1,
                duration: const Duration(milliseconds: 150),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: score / 4,
                        minHeight: 5,
                        backgroundColor: scheme.surfaceContainerHighest,
                        valueColor: AlwaysStoppedAnimation(
                          _strengthColor(score, scheme),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _strengthLabel(score),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: _strengthColor(score, scheme),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _confirmController,
                focusNode: _confirmFocus,
                obscureText: true,
                autofocus: false,
                autocorrect: false,
                enableSuggestions: false,
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.done,
                textAlign: TextAlign.start,
                onChanged: (_) => setState(() => _confirmTouched = true),
                onSubmitted: (_) => _trySubmit(canSubmit, password),
                decoration: InputDecoration(
                  labelText: S.of(context).confirmPassword,
                  filled: true,
                  fillColor: scheme.surfaceContainerHighest.withValues(
                    alpha: .4,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  errorText: confirmMismatch
                      ? S.of(context).notMatchPass
                      : null,
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: canSubmit
                      ? () => _trySubmit(canSubmit, password)
                      : null,
                  child: Text(
                    S.of(context).save,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(S.of(context).cancel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(_ST.cardRadius),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withValues(alpha: 0.07),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_ST.cardRadius),
        child: Column(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
    this.titleColor,
    this.titleBold = false,
    this.trailing,
    this.onTap,
    this.enabled = true,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final Widget? subtitle;
  final Color? titleColor;
  final bool titleBold;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return InkWell(
      onTap: enabled ? onTap : null,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.45,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: _ST.innerPad,
            vertical: 14,
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(_ST.tileRadius),
                ),
                child: Icon(icon, size: 20, color: iconColor),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: titleColor ?? cs.onSurface,
                        fontWeight: titleBold
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      subtitle!,
                    ],
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 68,
      endIndent: 16,
      color: Theme.of(context).dividerColor.withValues(alpha: 0.5),
    );
  }
}

class _AutoThemeSchedule extends StatelessWidget {
  const _AutoThemeSchedule({
    required this.startTime,
    required this.endTime,
    required this.onStartTap,
    required this.onEndTap,
    required this.primaryColor,
  });

  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final VoidCallback onStartTap;
  final VoidCallback onEndTap;
  final Color primaryColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.fromLTRB(42, 0, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: primaryColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(_ST.chipRadius + 4),
        border: Border.all(color: primaryColor.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.nightlight_round,
            size: 15,
            color: primaryColor.withValues(alpha: 0.7),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              S.of(context).darkThemeOnTime,
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
          ),
          _TimeChip(
            time: startTime.format(context),
            color: primaryColor,
            onTap: onStartTap,
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.wb_sunny_outlined,
            size: 15,
            color: primaryColor.withValues(alpha: 0.7),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              S.of(context).darkThemeOffTime,
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
          ),
          _TimeChip(
            time: endTime.format(context),
            color: primaryColor,
            onTap: onEndTap,
          ),
        ],
      ),
    );
  }
}

class _TimeChip extends StatelessWidget {
  const _TimeChip({
    required this.time,
    required this.color,
    required this.onTap,
  });
  final String time;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(_ST.chipRadius),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Text(
          time,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ),
    );
  }
}

class _MiniSpinner extends StatelessWidget {
  const _MiniSpinner({this.color});
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 22,
      height: 22,
      child: CircularProgressIndicator(strokeWidth: 2.2, color: color),
    );
  }
}

class _ObfuscatedId extends StatelessWidget {
  const _ObfuscatedId({required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final short = id.length > 8 ? '••••••••${id.substring(id.length - 8)}' : id;
    return Text(
      short,
      style: TextStyle(
        fontSize: 12,
        fontFamily: 'monospace',
        color: cs.onSurfaceVariant.withValues(alpha: 0.7),
        letterSpacing: 1.2,
      ),
    );
  }
}
