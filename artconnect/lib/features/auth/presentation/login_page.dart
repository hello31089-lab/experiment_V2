import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/layout/adaptive_page.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/art_connect_api_client.dart';
import '../domain/auth_session.dart';
import 'onboarding_interests_page.dart';

enum _AuthMode { welcome, login, register, interests, success }

class LoginPage extends StatefulWidget {
  const LoginPage({
    required this.apiClient,
    required this.onAuthenticated,
    super.key,
  });

  final ArtConnectApiClient apiClient;
  final ValueChanged<AuthSession> onAuthenticated;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _loginFormKey = GlobalKey<FormState>();
  final _registerFormKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  _AuthMode _mode = _AuthMode.welcome;
  bool _submitting = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isRegistrationJourney = false;
  AuthSession? _pendingSession;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _showWelcome() {
    setState(() {
      _mode = _AuthMode.welcome;
    });
  }

  void _showLogin() {
    setState(() {
      _mode = _AuthMode.login;
      _isRegistrationJourney = false;
    });
  }

  void _showRegister() {
    setState(() {
      _mode = _AuthMode.register;
      _isRegistrationJourney = true;
    });
  }

  Future<void> _submitLogin() async {
    if (!(_loginFormKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _submitting = true;
    });

    try {
      final session = await widget.apiClient.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      TextInput.finishAutofillContext(shouldSave: true);
      if (session.needsOnboarding) {
        if (!mounted) {
          return;
        }
        setState(() {
          _pendingSession = session;
          _isRegistrationJourney = false;
          _mode = _AuthMode.interests;
        });
      } else {
        widget.onAuthenticated(session);
      }
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
        });
      }
    }
  }

  Future<void> _submitRegister() async {
    if (!(_registerFormKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _submitting = true;
    });

    try {
      final session = await widget.apiClient.register(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        name: _nameController.text.trim(),
      );
      TextInput.finishAutofillContext(shouldSave: true);
      if (!mounted) {
        return;
      }
      setState(() {
        _pendingSession = session;
        _isRegistrationJourney = true;
        _mode = _AuthMode.interests;
      });
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
        });
      }
    }
  }

  Future<void> _handleInterestsCompleted(AuthSession session) async {
    if (!mounted) {
      return;
    }

    setState(() {
      _pendingSession = session;
    });

    if (_isRegistrationJourney) {
      setState(() {
        _mode = _AuthMode.success;
      });
      return;
    }

    widget.onAuthenticated(session);
  }

  void _finishRegistrationJourney() {
    final session = _pendingSession;
    if (session == null) {
      return;
    }
    widget.onAuthenticated(session);
  }

  @override
  Widget build(BuildContext context) {
    final screen = switch (_mode) {
      _AuthMode.welcome => _AuthWelcomePage(
        onLogin: _showLogin,
        onRegister: _showRegister,
      ),
      _AuthMode.login => _AuthCredentialsPage(
        key: const ValueKey('login'),
        mode: _CredentialsMode.login,
        formKey: _loginFormKey,
        emailController: _emailController,
        passwordController: _passwordController,
        confirmPasswordController: _confirmPasswordController,
        nameController: _nameController,
        phoneController: _phoneController,
        obscurePassword: _obscurePassword,
        obscureConfirmPassword: _obscureConfirmPassword,
        submitting: _submitting,
        onBack: _showWelcome,
        onTogglePasswordVisibility: () {
          setState(() {
            _obscurePassword = !_obscurePassword;
          });
        },
        onToggleConfirmPasswordVisibility: () {
          setState(() {
            _obscureConfirmPassword = !_obscureConfirmPassword;
          });
        },
        onSubmit: _submitLogin,
        onSwitchToRegister: _showRegister,
      ),
      _AuthMode.register => _AuthCredentialsPage(
        key: const ValueKey('register'),
        mode: _CredentialsMode.register,
        formKey: _registerFormKey,
        emailController: _emailController,
        passwordController: _passwordController,
        confirmPasswordController: _confirmPasswordController,
        nameController: _nameController,
        phoneController: _phoneController,
        obscurePassword: _obscurePassword,
        obscureConfirmPassword: _obscureConfirmPassword,
        submitting: _submitting,
        onBack: _showWelcome,
        onTogglePasswordVisibility: () {
          setState(() {
            _obscurePassword = !_obscurePassword;
          });
        },
        onToggleConfirmPasswordVisibility: () {
          setState(() {
            _obscureConfirmPassword = !_obscureConfirmPassword;
          });
        },
        onSubmit: _submitRegister,
        onSwitchToLogin: _showLogin,
      ),
      _AuthMode.interests => OnboardingInterestsPage(
        apiClient: widget.apiClient,
        onCompleted: _handleInterestsCompleted,
        onBack: _isRegistrationJourney ? _showRegister : _showLogin,
      ),
      _AuthMode.success => _AuthSuccessPage(
        onContinue: _finishRegistrationJourney,
      ),
    };

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: KeyedSubtree(key: ValueKey(_mode), child: screen),
    );
  }
}

enum _CredentialsMode { login, register }

class _AuthWelcomePage extends StatelessWidget {
  const _AuthWelcomePage({required this.onLogin, required this.onRegister});

  final VoidCallback onLogin;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(color: Colors.white),
        child: SafeArea(
          child: AdaptivePage(
            maxWidth: 920,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
                  Text(
                    'ArtConnect',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontSize: 44,
                      fontWeight: FontWeight.w500,
                      height: 1.0,
                      color: const Color(0xFFE31818),
                      fontFamily: 'Georgia',
                      letterSpacing: -0.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Культурные события.\nОсмысленные знакомства.',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      height: 1.35,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  _WelcomeIllustration(colorScheme: colorScheme),
                  const SizedBox(height: 12),
                  Row(
                    children: const [
                      Expanded(
                        child: Center(
                          child: _MiniSceneCard(
                            icon: Icons.account_balance_outlined,
                            label: 'Открывайте\nкультуру',
                          ),
                        ),
                      ),
                      _VerticalDivider(),
                      Expanded(
                        child: Center(
                          child: _MiniSceneCard(
                            icon: Icons.groups_outlined,
                            label: 'Находите\nединомышленников',
                          ),
                        ),
                      ),
                      _VerticalDivider(),
                      Expanded(
                        child: Center(
                          child: _MiniSceneCard(
                            icon: Icons.confirmation_num_outlined,
                            label: 'Посещайте\nмероприятия',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  _SecondaryActionButton(
                    label: 'У меня есть аккаунт',
                    onPressed: onLogin,
                    borderColor: const Color(0xFFE31818),
                    textColor: const Color(0xFFE31818),
                  ),
                  const SizedBox(height: 12),
                  _PrimaryActionButton(
                    label: 'Регистрация',
                    onPressed: onRegister,
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF2D2D), Color(0xFFDD0E19)],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Продолжая, вы соглашаетесь с Условиями и Политикой конфиденциальности.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthCredentialsPage extends StatelessWidget {
  const _AuthCredentialsPage({
    required super.key,
    required this.mode,
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.nameController,
    required this.phoneController,
    required this.obscurePassword,
    required this.obscureConfirmPassword,
    required this.submitting,
    required this.onBack,
    required this.onTogglePasswordVisibility,
    required this.onToggleConfirmPasswordVisibility,
    required this.onSubmit,
    this.onSwitchToLogin,
    this.onSwitchToRegister,
  });

  final _CredentialsMode mode;
  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final TextEditingController nameController;
  final TextEditingController phoneController;
  final bool obscurePassword;
  final bool obscureConfirmPassword;
  final bool submitting;
  final VoidCallback onBack;
  final VoidCallback onTogglePasswordVisibility;
  final VoidCallback onToggleConfirmPasswordVisibility;
  final VoidCallback onSubmit;
  final VoidCallback? onSwitchToLogin;
  final VoidCallback? onSwitchToRegister;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isRegister = mode == _CredentialsMode.register;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colorScheme.surface,
              const Color(0xFFFFF7F4),
              colorScheme.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: AdaptivePage(
            maxWidth: 560,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: onBack,
                        icon: const Icon(Icons.arrow_back_ios_new_rounded),
                      ),
                      const Spacer(),
                      _StepChip(label: isRegister ? 'Регистрация' : 'Вход'),
                      const Spacer(flex: 2),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _BrandHeader(
                    title: 'ArtConnect',
                    subtitle: isRegister
                        ? 'Создайте аккаунт и получите персональную ленту.'
                        : 'Войдите, чтобы продолжить подборки и события.',
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: colorScheme.outlineVariant),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x12000000),
                          blurRadius: 24,
                          offset: Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Form(
                      key: formKey,
                      child: AutofillGroup(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (isRegister) ...[
                              _AuthTextField(
                                controller: nameController,
                                label: 'Имя',
                                hintText: 'Введите ваше имя',
                                prefixIcon: Icons.person_outline,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.name],
                                validator: (value) {
                                  if ((value ?? '').trim().isEmpty) {
                                    return 'Введите имя';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              _AuthTextField(
                                controller: emailController,
                                label: 'Email',
                                hintText: 'Введите email',
                                prefixIcon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.email],
                                validator: (value) {
                                  final email = (value ?? '').trim();
                                  if (email.isEmpty) {
                                    return 'Введите email';
                                  }
                                  if (!email.contains('@')) {
                                    return 'Проверьте email';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              _AuthTextField(
                                controller: phoneController,
                                label: 'Телефон',
                                hintText: 'Введите телефон',
                                prefixIcon: Icons.phone_outlined,
                                keyboardType: TextInputType.phone,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [
                                  AutofillHints.telephoneNumber,
                                ],
                                validator: (value) {
                                  final phone = (value ?? '').trim();
                                  if (phone.isEmpty) {
                                    return null;
                                  }
                                  if (phone.length < 7) {
                                    return 'Проверьте номер телефона';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                            ] else ...[
                              _AuthTextField(
                                controller: emailController,
                                label: 'Email',
                                hintText: 'Введите email',
                                prefixIcon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [
                                  AutofillHints.username,
                                  AutofillHints.email,
                                ],
                                validator: (value) {
                                  final email = (value ?? '').trim();
                                  if (email.isEmpty) {
                                    return 'Введите email';
                                  }
                                  if (!email.contains('@')) {
                                    return 'Проверьте email';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                            ],
                            _AuthTextField(
                              controller: passwordController,
                              label: 'Пароль',
                              hintText: isRegister
                                  ? 'Придумайте пароль'
                                  : 'Введите пароль',
                              prefixIcon: Icons.lock_outline,
                              obscureText: obscurePassword,
                              textInputAction: isRegister
                                  ? TextInputAction.next
                                  : TextInputAction.done,
                              autofillHints: isRegister
                                  ? const [AutofillHints.newPassword]
                                  : const [AutofillHints.password],
                              onSubmitted: isRegister ? null : onSubmit,
                              suffix: IconButton(
                                onPressed: onTogglePasswordVisibility,
                                icon: Icon(
                                  obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                              validator: (value) {
                                if ((value ?? '').length < 8) {
                                  return 'Минимум 8 символов';
                                }
                                return null;
                              },
                            ),
                            if (isRegister) ...[
                              const SizedBox(height: 12),
                              _AuthTextField(
                                controller: confirmPasswordController,
                                label: 'Повторите пароль',
                                hintText: 'Повторите пароль',
                                prefixIcon: Icons.lock_reset_outlined,
                                obscureText: obscureConfirmPassword,
                                textInputAction: TextInputAction.done,
                                autofillHints: const [
                                  AutofillHints.newPassword,
                                ],
                                onSubmitted: onSubmit,
                                suffix: IconButton(
                                  onPressed: onToggleConfirmPasswordVisibility,
                                  icon: Icon(
                                    obscureConfirmPassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                                validator: (value) {
                                  if (value != passwordController.text) {
                                    return 'Пароли не совпадают';
                                  }
                                  return null;
                                },
                              ),
                            ],
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: submitting ? null : onSubmit,
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(52),
                              ),
                              child: submitting
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      isRegister ? 'Создать аккаунт' : 'Войти',
                                    ),
                            ),
                            if (isRegister) ...[
                              const SizedBox(height: 12),
                              Text(
                                'Продолжая, вы соглашаетесь с условиями сервиса и политикой конфиденциальности.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ] else ...[
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () {},
                                  child: const Text('Забыли пароль?'),
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: submitting
                                  ? null
                                  : isRegister
                                  ? onSwitchToLogin
                                  : onSwitchToRegister,
                              child: Text(
                                isRegister
                                    ? 'Уже есть аккаунт? Войти'
                                    : 'Нет аккаунта? Регистрация',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _MiniInfoCard(
                    title: 'Почему это удобно',
                    items: const [
                      'Подборки по вашим интересам',
                      'Мероприятия рядом и по цене',
                      'Можно искать компанию для похода',
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthSuccessPage extends StatelessWidget {
  const _AuthSuccessPage({required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colorScheme.surface,
              const Color(0xFFFFF7F2),
              colorScheme.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: AdaptivePage(
            maxWidth: 540,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 10),
                  Center(
                    child: Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE5DF),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFFFC8BE)),
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: Color(0xFFCA2C2C),
                        size: 38,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Вы успешно зарегистрировались! 🎉',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Добро пожаловать в ArtConnect — теперь мы можем подбирать события и людей по вашим интересам.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      height: 1.35,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 22),
                  _SuccessIllustration(colorScheme: colorScheme),
                  const SizedBox(height: 22),
                  _MiniInfoCard(
                    title: 'Что будет дальше?',
                    items: const [
                      'Мы покажем вам подходящие мероприятия',
                      'Можно искать компанию для похода',
                      'Настройки и интересы всегда можно изменить в профиле',
                    ],
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: onContinue,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    child: const Text('Перейти к мероприятиям'),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Никаких лишних шагов — сразу к интересным событиям.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthTextField extends StatelessWidget {
  const _AuthTextField({
    required this.controller,
    required this.label,
    required this.hintText,
    required this.prefixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.suffix,
    this.onSubmitted,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final String hintText;
  final IconData prefixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<String>? autofillHints;
  final Widget? suffix;
  final VoidCallback? onSubmitted;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      onFieldSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        prefixIcon: Icon(prefixIcon),
        suffixIcon: suffix,
        filled: true,
        fillColor: colorScheme.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.4),
        ),
      ),
    );
  }
}

class _PrimaryActionButton extends StatelessWidget {
  const _PrimaryActionButton({
    required this.label,
    required this.onPressed,
    required this.gradient,
  });

  final String label;
  final VoidCallback onPressed;
  final Gradient gradient;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(18),
      ),
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: Text(label),
      ),
    );
  }
}

class _SecondaryActionButton extends StatelessWidget {
  const _SecondaryActionButton({
    required this.label,
    required this.onPressed,
    this.borderColor,
    this.textColor,
  });

  final String label;
  final VoidCallback onPressed;
  final Color? borderColor;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        foregroundColor: textColor,
        side: BorderSide(
          color: borderColor ?? Theme.of(context).colorScheme.outlineVariant,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      child: Text(label),
    );
  }
}

class _MiniInfoCard extends StatelessWidget {
  const _MiniInfoCard({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    size: 18,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(item, style: theme.textTheme.bodyMedium),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepChip extends StatelessWidget {
  const _StepChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: colorScheme.onPrimaryContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Column(
      children: [
        Text(
          title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w900,
            letterSpacing: -0.2,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
            height: 1.35,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _WelcomeIllustration extends StatelessWidget {
  const _WelcomeIllustration({required this.colorScheme});

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF2ED),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: colorScheme.outlineVariant),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 26,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: AspectRatio(
        aspectRatio: 0.92,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Image.asset(
            'assets/main_illustration.png',
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
          ),
        ),
      ),
    );
  }
}

class _SuccessIllustration extends StatelessWidget {
  const _SuccessIllustration({required this.colorScheme});

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 250,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(34),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFFFF4EF),
            colorScheme.surfaceContainerLowest,
            const Color(0xFFFFE5DC),
          ],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 24,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            left: 18,
            top: 18,
            child: _AssetSvg(
              assetPath: 'assets/tree.svg',
              width: 100,
              height: 100,
            ),
          ),
          Positioned(
            right: 16,
            top: 14,
            child: _AssetSvg(
              assetPath: 'assets/balalaika.svg',
              width: 82,
              height: 82,
            ),
          ),
          Positioned.fill(
            child: Center(
              child: Container(
                width: 168,
                height: 168,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colorScheme.surfaceContainerLowest,
                  border: Border.all(color: colorScheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: SvgPicture.asset(
                    'assets/main_people.svg',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 28,
            bottom: 20,
            child: _SceneLabel(icon: Icons.favorite_outline, text: 'Вкус'),
          ),
          Positioned(
            right: 28,
            bottom: 20,
            child: _SceneLabel(
              icon: Icons.event_available_outlined,
              text: 'Мероприятия',
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniSceneCard extends StatelessWidget {
  const _MiniSceneCard({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: 102,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(icon, color: colorScheme.primary, size: 30),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w700),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  const _VerticalDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 72,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      color: Theme.of(context).colorScheme.outlineVariant,
    );
  }
}

class _SceneLabel extends StatelessWidget {
  const _SceneLabel({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: colorScheme.primary),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _AssetSvg extends StatelessWidget {
  const _AssetSvg({required this.assetPath, this.width, this.height});

  final String assetPath;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      assetPath,
      width: width,
      height: height,
      fit: BoxFit.contain,
    );
  }
}
