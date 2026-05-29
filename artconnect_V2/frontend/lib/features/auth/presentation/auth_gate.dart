import 'package:flutter/material.dart';

import '../../../core/network/art_connect_api_client.dart';
import '../../../core/network/http_api_client.dart';
import '../../../app/presentation/pages/app_shell_page.dart';
import '../domain/auth_session.dart';
import 'login_page.dart';
import 'onboarding_interests_page.dart';

/// Boots the app: restores session or shows auth/onboarding flow.
class AuthGate extends StatefulWidget {
  const AuthGate({this.apiClient, super.key});

  final ArtConnectApiClient? apiClient;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final ArtConnectApiClient _apiClient;
  AuthSession? _session;
  Object? _bootstrapError;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _apiClient = widget.apiClient ?? HttpApiClient();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    if (!_loading && mounted) {
      setState(() {
        _loading = true;
        _bootstrapError = null;
      });
    }

    AuthSession? session;
    Object? error;
    try {
      session = await _apiClient.restoreSession();
    } catch (caught) {
      error = caught;
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _session = session;
      _bootstrapError = error;
      _loading = false;
    });
  }

  void _handleAuthenticated(AuthSession session) {
    setState(() {
      _session = session;
    });
  }

  Future<void> _handleLogout() async {
    setState(() {
      _session = null;
      _bootstrapError = null;
    });
    try {
      await _apiClient.logout();
    } catch (_) {
      // The local session is already cleared; network logout errors should not
      // keep the user on a broken authenticated screen.
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_bootstrapError != null) {
      return _AuthUnavailablePage(
        details: '$_bootstrapError',
        onRetry: _bootstrap,
      );
    }

    if (_session == null) {
      return LoginPage(
        apiClient: _apiClient,
        onAuthenticated: _handleAuthenticated,
      );
    }

    if (_session!.needsOnboarding) {
      return OnboardingInterestsPage(
        apiClient: _apiClient,
        onCompleted: _handleAuthenticated,
      );
    }

    return AppShellPage(apiClient: _apiClient, onLogout: _handleLogout);
  }
}

class _AuthUnavailablePage extends StatelessWidget {
  const _AuthUnavailablePage({required this.details, required this.onRetry});

  final String details;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x12000000),
                      blurRadius: 18,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.cloud_off_outlined,
                      size: 34,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Сервис временно недоступен',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      details,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: () {
                        onRetry();
                      },
                      child: const Text('Повторить'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
