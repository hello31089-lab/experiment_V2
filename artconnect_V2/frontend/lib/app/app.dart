import 'package:flutter/material.dart';

import '../core/network/art_connect_api_client.dart';
import '../features/auth/presentation/auth_gate.dart';
import 'presentation/pages/app_shell_page.dart';
import 'theme/app_theme.dart';

class ArtConnectApp extends StatelessWidget {
  const ArtConnectApp({this.apiClient, this.skipAuth = false, super.key});

  final ArtConnectApiClient? apiClient;
  final bool skipAuth;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Art Connect',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: skipAuth && apiClient != null
          ? AppShellPage(apiClient: apiClient!)
          : AuthGate(apiClient: apiClient),
    );
  }
}
