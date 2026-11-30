import 'package:flutter/material.dart';

import 'admin_user_management_page.dart';

class StudentsPage extends StatelessWidget {
  const StudentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AdminUserManagementPage(initialRole: 'student');
  }
}
