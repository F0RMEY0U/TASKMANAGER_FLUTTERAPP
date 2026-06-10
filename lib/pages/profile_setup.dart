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
      // Используем чистый фон из тем без градиента
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Кнопка настроек
                    Align(
                      alignment: Alignment.topRight,
                      child: IconButton.filledTonal(
                        onPressed: _openSettings,
                        tooltip: S.of(context).settings,
                        icon: const Icon(Icons.settings_outlined),
                        style: IconButton.styleFrom(
                          // Адаптивный фон: в светлой теме будет легкий коричневый, в темной - синеватый
                          backgroundColor: scheme.primary.withValues(alpha: 0.1),
                          foregroundColor: scheme.primary,
                        ),
                      ),
                    ),

                    // Заголовок
                    Text(
                      S.of(context).profileSetup,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                        // В AppThemes для titleLarge уже задан 0xFF4D4135
                        // В темной теме он автоматически станет светлым.
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isRegisterMode
                          ? S.of(context).createAccountSubtitle
                          : S.of(context).signInSubtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        // Смягчаем цвет текста через прозрачность
                        color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Ошибка Firebase
                    if (!_firebaseReady)
                      _buildFirebaseError(theme, scheme),

                    // Основная форма
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        // cardColor: в светлой 0xFFFFFFFF, в темной - темный графит
                        color: theme.cardColor,
                        borderRadius: BorderRadius.circular(32),
                        border: Border.all(color: Colors.white),
                        boxShadow: [
                          BoxShadow(
                            // Используем системный shadowColor вместо фиксированного коричневого
                            color: theme.shadowColor.withValues(alpha: 0.08),
                            blurRadius: 30,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // Переключатель Регистрация/Вход
                          SegmentedButton<bool>(
                            style: SegmentedButton.styleFrom(
                              selectedBackgroundColor: scheme.primary,
                              selectedForegroundColor: scheme.onPrimary,
                              side: BorderSide(color: scheme.outlineVariant),
                            ),
                            segments: [
                              ButtonSegment(
                                value: true,
                                label: Text(S.of(context).createProfile),
                                icon: const Icon(Icons.person_add_alt_1_outlined),
                              ),
                              ButtonSegment(
                                value: false,
                                label: Text(S.of(context).signIn),
                                icon: const Icon(Icons.login_rounded),
                              ),
                            ],
                            selected: {_isRegisterMode},
                            onSelectionChanged: (val) => setState(() => _isRegisterMode = val.first),
                          ),
                          const SizedBox(height: 24),

                          // Поля ввода
                          if (_isRegisterMode) ...[
                            _buildField(
                              controller: _nameController,
                              hint: S.of(context).enterName,
                              icon: Icons.person_outline_rounded,
                              theme: theme,
                              scheme: scheme,
                            ),
                            const SizedBox(height: 12),
                          ],
                          _buildField(
                            controller: _emailController,
                            hint: S.of(context).email,
                            icon: Icons.alternate_email_rounded,
                            theme: theme,
                            scheme: scheme,
                            type: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 12),
                          _buildField(
                            controller: _passwordController,
                            hint: !_isRegisterMode
                                ? S.of(context).passwordSignIn
                                : S.of(context).password,
                            icon: Icons.lock_outline_rounded,
                            theme: theme,
                            scheme: scheme,
                            obscure: true,
                          ),
                          if (_isRegisterMode) ...[
                            const SizedBox(height: 12),
                            _buildField(
                              controller: _confirmPasswordController,
                              hint: S.of(context).confirmPassword,
                              icon: Icons.verified_user_outlined,
                              theme: theme,
                              scheme: scheme,
                              obscure: true,
                            ),
                          ],

                          const SizedBox(height: 24),

                          // Кнопка подтверждения
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: _canSubmitEmailAuth ? _submitEmailAuth : null,
                              style: theme.elevatedButtonTheme.style?.copyWith(
                                shape: WidgetStateProperty.all(
                                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                ),
                              ),
                              child: _isBusy
                                  ? SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: scheme.onPrimary,
                                ),
                              )
                                  : Text(
                                _isRegisterMode ? S.of(context).createAccount : S.of(context).signInAccount,
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),
                          _buildDivider(theme, scheme, S.of(context).or),
                          const SizedBox(height: 20),

                          // Google Auth
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: OutlinedButton.icon(
                              onPressed: _submitGoogleAuth,
                              icon: const Icon(Icons.g_mobiledata_rounded, size: 30),
                              label: Text(S.of(context).continueGoogle),
                              style: OutlinedButton.styleFrom(
                                // Используем outline для границ (адаптивный серый)
                                side: BorderSide(color: scheme.outline.withValues(alpha: 0.3)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                foregroundColor: theme.textTheme.bodyLarge?.color,
                              ),
                            ),
                          ),
                        ],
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
  }

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required ThemeData theme,
    required ColorScheme scheme,
    bool obscure = false,
    TextInputType type = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: type,
      style: theme.textTheme.bodyLarge,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: scheme.primary, size: 22),
        filled: true,
        // В темной теме фон поля будет чуть светлее карточки, в светлой - нежно-бежевый
        fillColor: scheme.primary.withValues(alpha: 0.06),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildDivider(ThemeData theme, ColorScheme scheme, String text) {
    return Row(
      children: [
        Expanded(child: Divider(color: scheme.outlineVariant)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
        Expanded(child: Divider(color: scheme.outlineVariant)),
      ],
    );
  }

  Widget _buildFirebaseError(ThemeData theme, ColorScheme scheme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.errorContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.error.withValues(alpha: 0.2)),
      ),
      child: Text(
        'Firebase is not configured. Check your google-services files.',
        style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
      ),
    );
  }
}
