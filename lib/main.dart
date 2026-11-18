
import 'package:flutter/material.dart';
import 'admin/auth/admin_login_page.dart';

void main() {
  runApp(const ShareTripAdminApp());
}

class ShareTripAdminApp extends StatelessWidget {
  const ShareTripAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ShareTrip Admin',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const AdminWelcomePage(),
    );
  }
}
