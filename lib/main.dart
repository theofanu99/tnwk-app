import 'package:flutter/material.dart';

import 'core/app_theme.dart';
import 'pages/auth_gate.dart';

void main() {
  runApp(const EWSTNWKApp());
}

class EWSTNWKApp extends StatelessWidget {
  const EWSTNWKApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EWS TNWK',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AuthGate(),
    );
  }
}