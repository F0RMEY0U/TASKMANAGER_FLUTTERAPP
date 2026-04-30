import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../generated/l10n.dart';
import '../services/account_sync_service.dart';
import '../services/profile_service.dart';
import 'settings.dart';

class ProfileSetupPage extends StatefulWidget {
  const ProfileSetupPage({
    super.key,
    required this.onCompleted,
    this.firebaseInitializationError,
  });

  final VoidCallback onCompleted;
  final String? firebaseInitializationError;

  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _isRegisterMode = true;
  bool _isBusy = false;

  bool get _firebaseReady => widget.firebaseInitializationError == null;
  String get _name => _nameController.text.trim();
  String get _email => _emailController.text.trim();
  String get _password => _passwordController.text;
  String get _confirmPassword => _confirmPasswordController.text;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_handleChanged);
    _emailController.addListener(_handleChanged);
    _passwordController.addListener(_handleChanged);
    _confirmPasswordController.addListener(_handleChanged);
    _prefillLocalData();
  }

  @override
  void dispose() {
    _nameController.removeListener(_handleChanged);
    _emailController.removeListener(_handleChanged);
    _passwordController.removeListener(_handleChanged);
    _confirmPasswordController.removeListener(_handleChanged);
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleChanged() {
    setState(() {});
  }

  Future<void> _prefillLocalData() async {
    final profile = await ProfileService.loadProfile();
    if (!mounted) {
      return;
    }
    if (profile.name.trim().isNotEmpty) {
      _nameController.text = profile.name.trim();
    }
  }

  bool get _canSubmitEmailAuth {
    if (!_firebaseReady || _isBusy || _email.isEmpty || _password.isEmpty) {
      return false;
    }
    if (_isRegisterMode) {
      return _name.isNotEmpty &&
          _password.length >= 8 &&
          _password == _confirmPassword;
    }
    return true;
  }

  Future<void> _openSettings() async {
    await Navigator.of(
      context,
    ).push(
      MaterialPageRoute(
        builder: (_) => const SettingsPage(showAccountSection: false),
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _submitEmailAuth() async {
    if (!_canSubmitEmailAuth) {
      return;
    }

    setState(() {
      _isBusy = true;
    });

    try {
      if (_isRegisterMode) {
        await AccountSyncService.instance.registerAccount(
          context,
          name: _name,
          email: _email,
          password: _password,
        );
      } else {
        await AccountSyncService.instance.loginAccount(
          context,
          email: _email,
          password: _password,
        );
      }

      if (!mounted) {
        return;
      }
      widget.onCompleted();
    } catch (error) {
      _showError(_friendlyAuthError(error));
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  Future<void> _submitGoogleAuth() async {
    if (!_firebaseReady || _isBusy) {
      return;
    }

    setState(() {
      _isBusy = true;
    });

    try {
      await AccountSyncService.instance.signInWithGoogle(context);
      if (!mounted) {
        return;
      }
      widget.onCompleted();
    } catch (error) {
      _showError(_friendlyAuthError(error));
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  void _showError(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade600,
      ),
    );
  }

  String _friendlyAuthError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'email-already-in-use':
          return 'This email is already used by another account.';
        case 'invalid-email':
          return 'Enter a valid email address.';
        case 'weak-password':
          return 'Password is too weak. Use at least 8 characters.';
        case 'wrong-password':
        case 'invalid-credential':
          return 'Incorrect email or password.';
        case 'user-not-found':
          return 'No account was found for this email.';
        case 'aborted-by-user':
          return 'Sign-in was cancelled.';
        default:
          return error.message?.trim().isNotEmpty == true
              ? error.message!.trim()
              : 'Authentication failed.';
      }
    }
    return '$error';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.primaryColorLight.withValues(alpha: 0.7),
              theme.scaffoldBackgroundColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton (
                    onPressed: _openSettings,
                    tooltip: S.of(context).settings,
                    icon: const Icon(Icons.settings_outlined),
                  ),
                ),
                Text(
                  S.of(context).profileSetup,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    letterSpacing: 2,
                    fontWeight: FontWeight.w800,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(height: 18),
                if (!_firebaseReady)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Text(
                      'Firebase is not configured yet on this machine.\n\nAdd `google-services.json` for Android and `GoogleService-Info.plist` for iOS, then restart the app.\n\nDetails: ${widget.firebaseInitializationError}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.red.shade900,
                        height: 1.35,
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        physics: NeverScrollableScrollPhysics(),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutCubic,
                            alignment: _isRegisterMode
                                ? Alignment.bottomCenter
                                : Alignment.topCenter,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surface,
                                borderRadius: BorderRadius.circular(28),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.08),
                                    blurRadius: 24,
                                    offset: const Offset(0, 12),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SegmentedButton<bool>(
                                    segments: [
                                      ButtonSegment<bool>(
                                        value: true,
                                        label: Text(S.of(context).createProfile),
                                        icon: Icon(
                                          Icons.person_add_alt_1_outlined,
                                        ),
                                      ),
                                      ButtonSegment<bool>(
                                        value: false,
                                        label: Text(S.of(context).signIn),
                                        icon: Icon(Icons.login_rounded),
                                      ),
                                    ],
                                    selected: {_isRegisterMode},
                                    onSelectionChanged: _isBusy
                                        ? null
                                        : (selection) {
                                            setState(() {
                                              _isRegisterMode = selection.first;
                                            });
                                          },
                                  ),
                                  const SizedBox(height: 18),
                                  if (_isRegisterMode) ...[
                                    TextField(
                                      controller: _nameController,
                                      textInputAction: TextInputAction.next,
                                      decoration: InputDecoration(
                                        hintText: S.of(context).enterName,
                                        prefixIcon: const Icon(
                                          Icons.person_outline_rounded,
                                        ),
                                        filled: true,
                                        fillColor: scheme
                                            .surfaceContainerHighest
                                            .withValues(alpha: 0.45),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                          borderSide: BorderSide.none,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                  ],
                                  TextField(
                                    controller: _emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    decoration: InputDecoration(
                                      hintText: S.of(context).email,
                                      prefixIcon: const Icon(
                                        Icons.alternate_email_rounded,
                                      ),
                                      filled: true,
                                      fillColor: scheme.surfaceContainerHighest
                                          .withValues(alpha: 0.45),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(18),
                                        borderSide: BorderSide.none,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  TextField(
                                    controller: _passwordController,
                                    obscureText: true,
                                    textInputAction: _isRegisterMode
                                        ? TextInputAction.next
                                        : TextInputAction.done,
                                    onSubmitted: (_) {
                                      if (!_isRegisterMode) {
                                        _submitEmailAuth();
                                      }
                                    },
                                    decoration: InputDecoration(
                                      hintText: S.of(context).password,
                                      prefixIcon: const Icon(
                                        Icons.lock_outline_rounded,
                                      ),
                                      filled: true,
                                      fillColor: scheme.surfaceContainerHighest
                                          .withValues(alpha: 0.45),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(18),
                                        borderSide: BorderSide.none,
                                      ),
                                    ),
                                  ),
                                  if (_isRegisterMode) ...[
                                    const SizedBox(height: 12),
                                    TextField(
                                      controller: _confirmPasswordController,
                                      obscureText: true,
                                      textInputAction: TextInputAction.done,
                                      onSubmitted: (_) => _submitEmailAuth(),
                                      decoration: InputDecoration(
                                        hintText: S.of(context).confirmPassword,
                                        prefixIcon: const Icon(
                                          Icons.verified_user_outlined,
                                        ),
                                        filled: true,
                                        fillColor: scheme
                                            .surfaceContainerHighest
                                            .withValues(alpha: 0.45),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                          borderSide: BorderSide.none,
                                        ),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 14),
                                  Text(
                                    _isRegisterMode
                                        ? S.of(context).createAccountSubtitle
                                        : S.of(context).signInSubtitle,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                      height: 1.35,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  SizedBox(
                                    width: double.infinity,
                                    child: FilledButton(
                                      onPressed: _canSubmitEmailAuth
                                          ? _submitEmailAuth
                                          : null,
                                      style: FilledButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 18,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                        ),
                                      ),
                                      child: _isBusy
                                          ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.4,
                                                color: Colors.white,
                                              ),
                                            )
                                          : Text(
                                              _isRegisterMode
                                                  ? S.of(context).createAccount
                                                  : S.of(context).signInAccount,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Divider(
                                          color: scheme.outlineVariant,
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                        child: Text(
                                          S.of(context).or,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                color: scheme.onSurfaceVariant,
                                              ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Divider(
                                          color: scheme.outlineVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton.icon(
                                      onPressed: !_firebaseReady || _isBusy
                                          ? null
                                          : _submitGoogleAuth,
                                      icon: const Icon(
                                        Icons.g_mobiledata_rounded,
                                        size: 28,
                                      ),
                                      label: Text(
                                        S.of(context).continueGoogle,
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 16,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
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
