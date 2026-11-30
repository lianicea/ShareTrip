import 'package:flutter/material.dart';

import 'admin_user_management_page.dart';

class DriversPage extends StatelessWidget {
  const DriversPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AdminUserManagementPage(initialRole: 'driver');
  }
}
