import 'package:flutter/material.dart';

const Color _detailPurple = Color(0xFF6935DC);
const Color _detailNavy = Color(0xFF101027);
const Color _detailMuted = Color(0xFF77758A);

class UserDetailsPage extends StatelessWidget {
  final Map<String, dynamic> user;

  const UserDetailsPage({super.key, required this.user});

  String _dateLabel(dynamic raw) {
    final date = DateTime.tryParse(raw?.toString() ?? '')?.toLocal();
    if (date == null) return 'Not available';
    const months = <String>[
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: _detailPurple, size: 19),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 10, color: _detailMuted)),
                const SizedBox(height: 4),
                SelectableText(value.isEmpty ? 'Not provided' : value, style: const TextStyle(fontSize: 13, color: _detailNavy, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = (user['full_name'] ?? '').toString().trim();
    final email = (user['email'] ?? '').toString();
    final role = (user['role'] ?? '').toString();
    final phone = (user['contact_number'] ?? '').toString();
    final avatarUrl = (user['avatar_url'] ?? '').toString();
    final isDriver = role == 'driver';
    final initial = name.isEmpty ? (email.isEmpty ? 'U' : email[0].toUpperCase()) : name[0].toUpperCase();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _detailNavy,
        elevation: 0,
        title: const Text('User Details', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [_detailNavy, Color(0xFF392276), _detailPurple]),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 38,
                  backgroundColor: Colors.white,
                  backgroundImage: avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : null,
                  child: avatarUrl.isEmpty ? Text(initial, style: const TextStyle(color: _detailPurple, fontSize: 27, fontWeight: FontWeight.bold)) : null,
                ),
                const SizedBox(height: 12),
                Text(name.isEmpty ? 'No name provided' : name, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                Text(email, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 11)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                  decoration: BoxDecoration(color: Colors.white.withAlpha(32), borderRadius: BorderRadius.circular(20)),
                  child: Text(role.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: const Color(0xFFE9E6F1))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ACCOUNT INFORMATION', style: TextStyle(fontSize: 10, letterSpacing: 1, fontWeight: FontWeight.bold, color: _detailMuted)),
                const SizedBox(height: 10),
                _detailRow(Icons.person_outline, 'Full name', name),
                const Divider(height: 1),
                _detailRow(Icons.email_outlined, 'Email address', email),
                const Divider(height: 1),
                _detailRow(Icons.phone_outlined, 'Contact number', phone),
                const Divider(height: 1),
                _detailRow(Icons.badge_outlined, 'Account role', role == 'driver' ? 'Driver' : 'Student'),
                const Divider(height: 1),
                _detailRow(Icons.calendar_today_outlined, 'Date joined', _dateLabel(user['created_at'])),
                if (isDriver) ...[
                  const Divider(height: 1),
                  _detailRow(Icons.directions_car_outlined, 'Registered vehicles', (user['vehicle_count'] ?? 0).toString()),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(color: const Color(0xFFFFF5E6), borderRadius: BorderRadius.circular(12)),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: Colors.orange, size: 18),
                SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'This page is currently read-only. Account suspension and role changes are not enabled because the current profiles schema has no account status field and role changes must remain restricted to trusted database administration.',
                    style: TextStyle(fontSize: 10, height: 1.45),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
