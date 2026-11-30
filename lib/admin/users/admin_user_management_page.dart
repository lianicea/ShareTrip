import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'user_details_page.dart';

const Color _usersPurple = Color(0xFF6935DC);
const Color _usersNavy = Color(0xFF101027);
const Color _usersBackground = Color(0xFFF7F6FC);
const Color _usersMuted = Color(0xFF77758A);

class AdminUserManagementPage extends StatefulWidget {
  final String initialRole;

  const AdminUserManagementPage({
    super.key,
    this.initialRole = 'all',
  });

  @override
  State<AdminUserManagementPage> createState() =>
      _AdminUserManagementPageState();
}

class _AdminUserManagementPageState extends State<AdminUserManagementPage> {
  final SupabaseClient _supabase = Supabase.instance.client;
  final TextEditingController _searchController = TextEditingController();

  String _selectedRole = 'all';
  String _search = '';
  List<Map<String, dynamic>> _users = <Map<String, dynamic>>[];
  int _total = 0;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.initialRole;
    _loadUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final response = await _supabase.rpc(
        'admin_list_users',
        params: <String, dynamic>{
          'p_role': _selectedRole,
          'p_search': _search,
          'p_limit': 100,
          'p_offset': 0,
        },
      );

      if (response is! Map) {
        throw Exception('Unexpected response from the user directory.');
      }

      final data = Map<String, dynamic>.from(response);
      final rawUsers = data['users'];
      final loadedUsers = rawUsers is List
          ? rawUsers
              .whereType<Map>()
              .map((row) => Map<String, dynamic>.from(row))
              .toList()
          : <Map<String, dynamic>>[];
      final count = (data['total'] as num?)?.toInt() ?? loadedUsers.length;

      if (!mounted) return;
      setState(() {
        _users = loadedUsers;
        _total = count;
        _loading = false;
      });
    } on PostgrestException catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = _friendlyError(error);
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  String _friendlyError(PostgrestException error) {
    final message = error.message.toLowerCase();
    if (message.contains('admin_list_users') || message.contains('schema cache')) {
      return 'User Management setup is not installed. Run admin_users_setup.sql in Supabase SQL Editor.';
    }
    if (message.contains('admin access') || error.code == '42501') {
      return 'Access denied. Sign in with an account whose public.profiles.role is admin.';
    }
    return error.message;
  }

  void _onSearchChanged(String value) {
    setState(() => _search = value.trim());
    _loadUsers();
  }

  void _selectRole(String role) {
    if (_selectedRole == role) return;
    setState(() => _selectedRole = role);
    _loadUsers();
  }

  void _openDetails(Map<String, dynamic> user) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => UserDetailsPage(user: user),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final studentCount =
    _users.where((user) => user['role'] == 'student').length;

final driverCount =
    _users.where((user) => user['role'] == 'driver').length;

    return Scaffold(
      backgroundColor: _usersBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _usersNavy,
        elevation: 0,
        title: const Text(
          'User Management',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh users',
            onPressed: _loading ? null : _loadUsers,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: _usersPurple,
        onRefresh: _loadUsers,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(18),
          children: [
            const Text(
              'Students & Drivers',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: _usersNavy),
            ),
            const SizedBox(height: 5),
            const Text(
              'View registered ShareTrip accounts from the shared database.',
              style: TextStyle(color: _usersMuted, fontSize: 12),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    title: 'Matching Users',
                    value: _total.toString(),
                    icon: Icons.people_alt_outlined,
                    color: _usersPurple,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SummaryCard(
                    title: 'On This Page',
                    value: _users.length.toString(),
                    icon: Icons.view_list_outlined,
                    color: const Color(0xFF168B78),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 17),
            TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search name, email, or contact number...',
                prefixIcon: const Icon(Icons.search, color: _usersPurple),
                suffixIcon: _search.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                        icon: const Icon(Icons.close),
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE9E6F1)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE9E6F1)),
                ),
              ),
            ),
            const SizedBox(height: 15),
            Wrap(
              spacing: 8,
              children: [
                _RoleChip(label: 'All Users', selected: _selectedRole == 'all', onTap: () => _selectRole('all')),
                _RoleChip(label: 'Students', selected: _selectedRole == 'student', onTap: () => _selectRole('student')),
                _RoleChip(label: 'Drivers', selected: _selectedRole == 'driver', onTap: () => _selectRole('driver')),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _selectedRole == 'all'
                        ? 'All Registered Users'
                        : _selectedRole == 'student'
                            ? 'Student Accounts'
                            : 'Driver Accounts',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: _usersNavy),
                  ),
                ),
                Text('$_total found', style: const TextStyle(fontSize: 10, color: _usersMuted)),
              ],
            ),
            const SizedBox(height: 10),
            if (_loading && _users.isEmpty)
              const Padding(
                padding: EdgeInsets.all(35),
                child: Center(child: CircularProgressIndicator(color: _usersPurple)),
              )
            else if (_error != null && _users.isEmpty)
              _ErrorPanel(message: _error!, onRetry: _loadUsers)
            else if (_users.isEmpty)
              const _EmptyPanel()
            else
              ..._users.map((user) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _UserCard(user: user, onTap: () => _openDetails(user)),
                  )),
            if (_error != null && _users.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 11)),
            ],
            if (_total > _users.length)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Text(
                  'Showing the latest 100 matching accounts. Refine the search to find older accounts.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 10, color: _usersMuted),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE9E6F1)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: color.withAlpha(24), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 19),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _usersNavy)),
                Text(title, style: const TextStyle(fontSize: 10, color: _usersMuted), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RoleChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: const Color(0xFFECE4FF),
      backgroundColor: Colors.white,
      labelStyle: TextStyle(color: selected ? _usersPurple : Colors.black54, fontSize: 11, fontWeight: selected ? FontWeight.bold : FontWeight.normal),
      onSelected: (_) => onTap(),
    );
  }
}

class _UserCard extends StatelessWidget {
  final Map<String, dynamic> user;
  final VoidCallback onTap;

  const _UserCard({required this.user, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final name = (user['full_name'] ?? '').toString().trim();
    final email = (user['email'] ?? '').toString();
    final role = (user['role'] ?? '').toString();
    final phone = (user['contact_number'] ?? '').toString();
    final avatarUrl = (user['avatar_url'] ?? '').toString();
    final isDriver = role == 'driver';
    final initial = name.isEmpty ? (email.isEmpty ? 'U' : email[0].toUpperCase()) : name[0].toUpperCase();

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE9E6F1))),
          child: Row(
            children: [
              CircleAvatar(
                radius: 23,
                backgroundColor: const Color(0xFFEDE7FF),
                backgroundImage: avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : null,
                child: avatarUrl.isEmpty ? Text(initial, style: const TextStyle(color: _usersPurple, fontWeight: FontWeight.bold)) : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name.isEmpty ? 'No name provided' : name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: _usersNavy)),
                    const SizedBox(height: 3),
                    Text(email, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: _usersMuted)),
                    if (phone.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(phone, style: const TextStyle(fontSize: 10, color: _usersMuted)),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    decoration: BoxDecoration(color: isDriver ? const Color(0xFFE6F4F1) : const Color(0xFFECE7FF), borderRadius: BorderRadius.circular(20)),
                    child: Text(isDriver ? 'DRIVER' : 'STUDENT', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: isDriver ? const Color(0xFF168B78) : _usersPurple)),
                  ),
                  if (isDriver) ...[
                    const SizedBox(height: 5),
                    Text('${user['vehicle_count'] ?? 0} vehicles', style: const TextStyle(fontSize: 9, color: _usersMuted)),
                  ],
                ],
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, color: _usersMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE9E6F1))),
      child: const Column(
        children: [
          Icon(Icons.person_search_outlined, size: 43, color: Colors.grey),
          SizedBox(height: 10),
          Text('No users found', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          SizedBox(height: 5),
          Text('Try another search or select a different role.', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: _usersMuted)),
        ],
      ),
    );
  }
}

class _ErrorPanel extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorPanel({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE9E6F1))),
      child: Column(
        children: [
          const Icon(Icons.cloud_off_outlined, color: Colors.redAccent, size: 38),
          const SizedBox(height: 9),
          Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: _usersMuted)),
          const SizedBox(height: 10),
          OutlinedButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: const Text('Retry')),
        ],
      ),
    );
  }
}

