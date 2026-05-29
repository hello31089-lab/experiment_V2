import 'package:flutter/material.dart';

import 'presentation/pages/app_shell_page.dart';
import 'theme/app_theme.dart';

class ArtConnectApp extends StatelessWidget {
  const ArtConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Art Connect',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const AppShellPage(),
    );
  }
}
