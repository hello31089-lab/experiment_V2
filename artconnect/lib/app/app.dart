import 'package:flutter/material.dart';

import '../core/network/art_connect_api_client.dart';
import '../features/auth/presentation/auth_gate.dart';
import '../features/home/presentation/pages/event_details_page.dart';
import 'presentation/pages/app_shell_page.dart';
import 'presentation/pages/event_route_page.dart';
import 'theme/app_theme.dart';

class ArtConnectApp extends StatelessWidget {
  const ArtConnectApp({
    this.apiClient,
    this.skipAuth = false,
    this.initialEventId,
    super.key,
  });

  final ArtConnectApiClient? apiClient;
  final bool skipAuth;
  final String? initialEventId;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Art Connect',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: _buildInitialPage(),
      onGenerateRoute: _onGenerateRoute,
      onUnknownRoute: (_) => MaterialPageRoute<void>(
        builder: (_) => _buildRootPage(),
      ),
    );
  }

  Widget _buildInitialPage() {
    final eventId = initialEventId?.trim();
    if (eventId == null || eventId.isEmpty) {
      return _buildRootPage();
    }

    return skipAuth && apiClient != null
        ? EventDetailsPage(eventId: eventId, apiClient: apiClient!)
        : EventRoutePage(eventId: eventId, apiClient: apiClient);
  }

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    final routeName = settings.name ?? '/';
    final eventId = _eventIdFromRoute(routeName);

    if (eventId != null) {
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => skipAuth && apiClient != null
            ? EventDetailsPage(
                eventId: eventId,
                apiClient: apiClient!,
              )
            : EventRoutePage(eventId: eventId, apiClient: apiClient),
      );
    }

    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => _buildRootPage(),
    );
  }

  Widget _buildRootPage() {
    return skipAuth && apiClient != null
        ? AppShellPage(apiClient: apiClient!)
        : AuthGate(apiClient: apiClient);
  }

  String? _eventIdFromRoute(String routeName) {
    final uri = Uri.tryParse(routeName);
    if (uri == null || uri.pathSegments.length != 2) {
      return null;
    }
    if (uri.pathSegments.first != 'event') {
      return null;
    }
    final eventId = uri.pathSegments.last.trim();
    return eventId.isEmpty ? null : eventId;
  }
}
