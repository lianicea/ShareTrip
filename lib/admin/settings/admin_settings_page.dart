
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const Color settingsPurple = Color(0xFF6935DC);
const Color settingsBackground = Color(0xFFF7F6FC);

// ==========================================
// ADMIN SETTINGS PAGE
// ==========================================

class AdminSettingsPage extends StatefulWidget {
  const AdminSettingsPage({super.key});

  @override
  State<AdminSettingsPage> createState() =>
      _AdminSettingsPageState();
}

class _AdminSettingsPageState extends State<AdminSettingsPage> {
  String adminName = 'Loading administrator...';
  String adminEmail = '';
  String adminPhone = '';
  bool _profileLoading = true;

  @override
  void initState() { super.initState(); _loadProfile(); }

  Future<void> _loadProfile() async {
    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;
      if (user == null) throw Exception('Not signed in');
      final row = await client.from('profiles').select('full_name,email,details').eq('id', user.id).single();
      final details = (row['details'] as Map?)?.cast<String,dynamic>() ?? {};
      if (!mounted) return;
      setState(() { adminName = '${row['full_name'] ?? ''}'; adminEmail = '${row['email'] ?? user.email ?? ''}'; adminPhone = '${details['phone'] ?? ''}'; pushNotifications = details['admin_push_notifications'] as bool? ?? true; emailNotifications = details['admin_email_notifications'] as bool? ?? false; soundAlerts = details['admin_sound_alerts'] as bool? ?? true; _profileLoading = false; });
    } catch (e) { if (mounted) setState(() { _profileLoading = false; }); }
  }

  // ACCOUNT PREFERENCES

  bool pushNotifications = true;
  bool emailNotifications = false;
  bool soundAlerts = true;

  Future<void> _savePreference(String key, bool value) async {
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null) return;
    try {
      final row = await client.from('profiles').select('details').eq('id', user.id).single();
      final details = (row['details'] as Map?)?.cast<String, dynamic>() ?? {};
      await client.from('profiles').update({'details': {...details, key: value}, 'updated_at': DateTime.now().toUtc().toIso8601String()}).eq('id', user.id);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not save preference: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: settingsBackground,

      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        title: const Text(
          'Settings',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),

        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 750,
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Account Settings',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  'Manage your administrator profile and preferences.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 22),

                // ADMIN PROFILE HEADER

                profileHeader(),

                // ACCOUNT SECTION

                sectionTitle('ACCOUNT'),

                Container(
                  decoration: cardDecoration(),
                  child: Column(
                    children: [
                      settingsTile(
                        icon: Icons.person_outline,
                        title: 'Admin Profile',
                        subtitle:
                            'View and edit personal information',
                        onTap: editProfile,
                      ),

                      const Divider(height: 1, indent: 65),

                      settingsTile(
                        icon: Icons.lock_outline,
                        title: 'Change Password',
                        subtitle: 'Update your account password',
                        onTap: changePassword,
                      ),
                    ],
                  ),
                ),

                // PREFERENCES SECTION

                sectionTitle('PREFERENCES'),

                Container(
                  decoration: cardDecoration(),
                  child: Column(
                    children: [
                      preferenceSwitch(
                        icon: Icons.notifications_outlined,
                        title: 'Push Notifications',
                        subtitle:
                            'Receive system notification alerts',
                        value: pushNotifications,
                        onChanged: (value) {
                          setState(() { pushNotifications = value; });
                          _savePreference('admin_push_notifications', value);
                        },
                      ),

                      const Divider(height: 1, indent: 65),

                      preferenceSwitch(
                        icon: Icons.email_outlined,
                        title: 'Email Notifications',
                        subtitle:
                            'Receive announcements through email',
                        value: emailNotifications,
                        onChanged: (value) {
                          setState(() { emailNotifications = value; });
                          _savePreference('admin_email_notifications', value);
                        },
                      ),

                      const Divider(height: 1, indent: 65),

                      preferenceSwitch(
                        icon: Icons.volume_up_outlined,
                        title: 'Sound Alerts',
                        subtitle:
                            'Enable notification sounds',
                        value: soundAlerts,
                        onChanged: (value) {
                          setState(() { soundAlerts = value; });
                          _savePreference('admin_sound_alerts', value);
                        },
                      ),
                    ],
                  ),
                ),

                // OTHER SECTION

                sectionTitle('OTHER'),

                Container(
                  decoration: cardDecoration(),
                  child: settingsTile(
                    icon: Icons.history,
                    title: 'Admin Activity Logs',
                    subtitle:
                        'View recent administrator activities',
                    onTap: showActivityLogs,
                  ),
                ),

                const SizedBox(height: 24),

                // LOGOUT BUTTON

                SizedBox(
                  width: double.infinity,
                  height: 49,

                  child: OutlinedButton.icon(
                    onPressed: logout,

                    icon: const Icon(
                      Icons.logout,
                      color: Colors.red,
                    ),

                    label: const Text(
                      'Logout',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                        color: Color(0xFFF0CCCC),
                      ),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // FOOTER

                const Center(
                  child: Column(
                    children: [
                      Text(
                        'ShareTrip Administrator Portal',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 11,
                        ),
                      ),

                      SizedBox(height: 5),

                      Text(
                        'Campus Mobility, Simplified.',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 10,
                        ),
                      ),

                      SizedBox(height: 5),

                      Text(
                        'CMDI Main Campus · Bay, Laguna',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // ADMIN PROFILE HEADER
  // ==========================================

  Widget profileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF17132F),
            Color(0xFF45228F),
          ],
        ),
        borderRadius: BorderRadius.circular(15),
      ),

      child: Row(
        children: [
          CircleAvatar(
            radius: 29,
            backgroundColor: settingsPurple,

            child: Text(
              initials,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 19,
              ),
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  adminName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  adminEmail,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 8),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),

                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: const Text(
                    'ADMINISTRATOR',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String get initials {
    final parts = adminName.trim().split(RegExp(r'\s+'));

    if (parts.length == 1) {
      return parts.first.isEmpty
          ? 'A'
          : parts.first[0].toUpperCase();
    }

    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  // ==========================================
  // EDIT ADMIN PROFILE
  // ==========================================

  Future<void> editProfile() async {
    final nameController =
        TextEditingController(text: adminName);

    final emailController =
        TextEditingController(text: adminEmail);

    final phoneController =
        TextEditingController(text: adminPhone);

    final result = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),

          title: const Text(
            'Edit Admin Profile',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 19,
            ),
          ),

          content: SizedBox(
            width: 400,

            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Full Name'),

                  const SizedBox(height: 7),

                  TextField(
                    controller: nameController,
                    decoration: inputDecoration(
                      'Enter full name',
                      Icons.person_outline,
                    ),
                  ),

                  const SizedBox(height: 15),

                  const Text('Email Address'),

                  const SizedBox(height: 7),

                  TextField(
                    controller: emailController,
                    keyboardType:
                        TextInputType.emailAddress,
                    decoration: inputDecoration(
                      'Enter email address',
                      Icons.email_outlined,
                    ),
                  ),

                  const SizedBox(height: 15),

                  const Text('Phone Number'),

                  const SizedBox(height: 7),

                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: inputDecoration(
                      'Enter phone number',
                      Icons.phone_outlined,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Profile changes are saved to your ShareTrip account.',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () {
                final name = nameController.text.trim();
                final email = emailController.text.trim();
                final phone = phoneController.text.trim();

                final validEmail = RegExp(
                  r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                ).hasMatch(email);

                if (name.isEmpty ||
                    !validEmail ||
                    phone.isEmpty) {
                  ScaffoldMessenger.of(dialogContext)
                      .showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Please enter valid profile information.',
                      ),
                    ),
                  );
                  return;
                }

                Navigator.pop(dialogContext, true);
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: settingsPurple,
                foregroundColor: Colors.white,
              ),

              child: const Text('Save Changes'),
            ),
          ],
        );
      },
    );

    if (result == true && mounted) {
      try {
        final client = Supabase.instance.client;
        final user = client.auth.currentUser;
        if (user == null) throw Exception('Not signed in');
        final existing = await client.from('profiles').select('details').eq('id', user.id).single();
        final details = (existing['details'] as Map?)?.cast<String, dynamic>() ?? {};
        final nextEmail = emailController.text.trim();
        if (nextEmail != (user.email ?? '')) {
          await client.auth.updateUser(UserAttributes(email: nextEmail));
        }
        await client.from('profiles').update({'full_name': nameController.text.trim(), 'email': nextEmail, 'details': {...details, 'phone': phoneController.text.trim()}, 'updated_at': DateTime.now().toUtc().toIso8601String()}).eq('id', user.id);
        setState(() { adminName = nameController.text.trim(); adminEmail = nextEmail; adminPhone = phoneController.text.trim(); });
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Profile save failed: $e')));
        nameController.dispose(); emailController.dispose(); phoneController.dispose(); return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully.'),
        ),
      );
    }

    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
  }

  // ==========================================
  // CHANGE PASSWORD
  // ==========================================

  Future<void> changePassword() async {
    final currentPasswordController =
        TextEditingController();

    final newPasswordController =
        TextEditingController();

    final confirmPasswordController =
        TextEditingController();

    // FIX: Declare visibility variables outside
    // StatefulBuilder so their values are preserved.

    bool obscureCurrent = true;
    bool obscureNew = true;
    bool obscureConfirm = true;

    final result = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),

              title: const Text(
                'Change Password',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              content: SizedBox(
                width: 400,

                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Current Password',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),

                      const SizedBox(height: 7),

                      TextField(
                        controller: currentPasswordController,
                        obscureText: obscureCurrent,

                        decoration: inputDecoration(
                          'Enter current password',
                          Icons.lock_outline,
                        ).copyWith(
                          suffixIcon: IconButton(
                            onPressed: () {
                              setDialogState(() {
                                obscureCurrent = !obscureCurrent;
                              });
                            },

                            icon: Icon(
                              obscureCurrent
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      const Text(
                        'New Password',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),

                      const SizedBox(height: 7),

                      TextField(
                        controller: newPasswordController,
                        obscureText: obscureNew,

                        decoration: inputDecoration(
                          'Enter new password',
                          Icons.lock_outline,
                        ).copyWith(
                          suffixIcon: IconButton(
                            onPressed: () {
                              setDialogState(() {
                                obscureNew = !obscureNew;
                              });
                            },

                            icon: Icon(
                              obscureNew
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      const Text(
                        'Confirm New Password',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),

                      const SizedBox(height: 7),

                      TextField(
                        controller: confirmPasswordController,
                        obscureText: obscureConfirm,

                        decoration: inputDecoration(
                          'Confirm new password',
                          Icons.lock_outline,
                        ).copyWith(
                          suffixIcon: IconButton(
                            onPressed: () {
                              setDialogState(() {
                                obscureConfirm =
                                    !obscureConfirm;
                              });
                            },

                            icon: Icon(
                              obscureConfirm
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      const Text(
                        'Password must contain at least 6 characters.',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 10,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text('Password updates are secured by Supabase Authentication.', style: TextStyle(color: Colors.grey, fontSize: 10)),
                    ],
                  ),
                ),
              ),

              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  child: const Text('Cancel'),
                ),

                ElevatedButton(
                  onPressed: () {
                    if (currentPasswordController.text.isEmpty ||
                        newPasswordController.text.isEmpty ||
                        confirmPasswordController.text.isEmpty) {
                      ScaffoldMessenger.of(dialogContext)
                          .showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Please complete all password fields.',
                          ),
                        ),
                      );
                      return;
                    }

                    if (newPasswordController.text.length < 6) {
                      ScaffoldMessenger.of(dialogContext)
                          .showSnackBar(
                        const SnackBar(
                          content: Text(
                            'New password must be at least 6 characters.',
                          ),
                        ),
                      );
                      return;
                    }

                    if (newPasswordController.text !=
                        confirmPasswordController.text) {
                      ScaffoldMessenger.of(dialogContext)
                          .showSnackBar(
                        const SnackBar(
                          content: Text(
                            'New passwords do not match.',
                          ),
                        ),
                      );
                      return;
                    }

                    Navigator.pop(dialogContext, true);
                  },

                  style: ElevatedButton.styleFrom(
                    backgroundColor: settingsPurple,
                    foregroundColor: Colors.white,
                  ),

                  child: const Text('Save Password'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == true && mounted) {
      try {
        final client = Supabase.instance.client;
        final user = client.auth.currentUser;
        if (user == null || user.email == null) throw Exception('No authenticated account');
        await client.auth.signInWithPassword(email: user.email!, password: currentPasswordController.text);
        await client.auth.updateUser(UserAttributes(password: newPasswordController.text));
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password updated successfully.')));
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Password update failed: $e')));
      }
    }

    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
  }

  // ==========================================
  // ADMIN ACTIVITY LOGS
  // ==========================================

  void showActivityLogs() {
    const activities = <Map<String, Object>>[];

    showDialog(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),

          title: const Text(
            'Admin Activity Logs',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),

          content: SizedBox(
            width: 420,
            height: 360,

            child: Column(
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Recent administrator activities',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                Expanded(
                  child: ListView.separated(
                    itemCount: activities.length,

                    separatorBuilder: (context, index) {
                      return const Divider(height: 18);
                    },

                    itemBuilder: (context, index) {
                      final activity = activities[index];

                      return Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 36,
                            height: 36,

                            decoration: BoxDecoration(
                              color: const Color(0xFFF0EAFF),
                              borderRadius:
                                  BorderRadius.circular(10),
                            ),

                            child: Icon(
                              activity['icon'] as IconData,
                              color: settingsPurple,
                              size: 19,
                            ),
                          ),

                          const SizedBox(width: 10),

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  activity['title'] as String,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),

                                const SizedBox(height: 5),

                                Text(
                                  activity['date'] as String,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'No audit-log table is configured in this Supabase project yet.',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  // ==========================================
  // LOGOUT
  // ==========================================

  Future<void> logout() async {
    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,

          title: const Text(
            'Logout Confirmation',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          content: const Text(
            'Are you sure you want to log out of your Admin account?',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),

              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    // End the authenticated Supabase session.
    await Supabase.instance.client.auth.signOut();
    if (!mounted) return;
    Navigator.of(context).popUntil(
      (route) => route.isFirst,
    );
  }

  // ==========================================
  // SECTION TITLE
  // ==========================================

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 23,
        bottom: 10,
      ),

      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Color(0xFF77738A),
        ),
      ),
    );
  }

  // ==========================================
  // SETTINGS TILE
  // ==========================================

  Widget settingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color iconColor = settingsPurple,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 3,
      ),

      leading: Container(
        width: 39,
        height: 39,

        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.09),
          borderRadius: BorderRadius.circular(10),
        ),

        child: Icon(
          icon,
          color: iconColor,
          size: 20,
        ),
      ),

      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),

      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 10,
          color: Colors.grey,
        ),
      ),

      trailing: const Icon(
        Icons.chevron_right,
        color: Colors.grey,
        size: 21,
      ),

      onTap: onTap,
    );
  }

  // ==========================================
  // PREFERENCE SWITCH
  // ==========================================

  Widget preferenceSwitch({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      secondary: Container(
        width: 39,
        height: 39,

        decoration: BoxDecoration(
          color: const Color(0xFFF0EAFF),
          borderRadius: BorderRadius.circular(10),
        ),

        child: Icon(
          icon,
          color: settingsPurple,
          size: 20,
        ),
      ),

      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),

      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 10,
          color: Colors.grey,
        ),
      ),

      value: value,

      // Compatible with the Flutter version
      // used on your school computer.
      activeThumbColor: settingsPurple,

      onChanged: onChanged,
    );
  }

  // ==========================================
  // INPUT DECORATION
  // ==========================================

  InputDecoration inputDecoration(
    String hint,
    IconData icon,
  ) {
    return InputDecoration(
      hintText: hint,

      prefixIcon: Icon(
        icon,
        color: settingsPurple,
        size: 19,
      ),

      filled: true,
      fillColor: settingsBackground,

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: Color(0xFFECEAF2),
        ),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: settingsPurple,
        ),
      ),
    );
  }

  // ==========================================
  // CARD DECORATION
  // ==========================================

  BoxDecoration cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      border: Border.all(
        color: const Color(0xFFECEAF2),
      ),
    );
  }
}
