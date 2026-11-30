
import 'package:flutter/material.dart';

const Color primaryPurple = Color(0xFF6935DC);
const Color pageBackground = Color(0xFFF7F6FC);

// ==========================================
// USER MODEL
// ==========================================

class ManagedUser {
  final String id;
  final String name;
  final String email;
  final String role;
  final String phone;
  final String joinedDate;
  final int completedRides;

  bool isActive;

  ManagedUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.phone,
    required this.joinedDate,
    required this.completedRides,
    this.isActive = true,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));

    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }

    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

// ==========================================
// USER MANAGEMENT PAGE
// ==========================================

class UserManagementPage extends StatefulWidget {
  const UserManagementPage({super.key});

  @override
  State<UserManagementPage> createState() =>
      _UserManagementPageState();
}

class _UserManagementPageState
    extends State<UserManagementPage> {

  final TextEditingController _searchController =
      TextEditingController();

  String selectedRole = 'Student';
  String selectedStatus = 'All';
  String searchQuery = '';

  // DEMO USERS
  // Replace with Firestore records later.

  final List<ManagedUser> users = [
    ManagedUser(
      id: 'STU-001',
      name: 'Juan Dela Cruz',
      email: 'juan@example.com',
      role: 'Student',
      phone: '09123456789',
      joinedDate: 'November 10, 2026',
      completedRides: 12,
    ),
    ManagedUser(
      id: 'STU-002',
      name: 'Maria Reyes',
      email: 'maria@example.com',
      role: 'Student',
      phone: '09123456780',
      joinedDate: 'November 11, 2026',
      completedRides: 8,
    ),
    ManagedUser(
      id: 'STU-003',
      name: 'Ana Santos',
      email: 'ana@example.com',
      role: 'Student',
      phone: '09123456781',
      joinedDate: 'November 12, 2026',
      completedRides: 5,
      isActive: false,
    ),
    ManagedUser(
      id: 'DRV-001',
      name: 'Mark Santos',
      email: 'mark@example.com',
      role: 'Driver',
      phone: '09123456782',
      joinedDate: 'November 08, 2026',
      completedRides: 25,
    ),
    ManagedUser(
      id: 'DRV-002',
      name: 'Carlo Mendoza',
      email: 'carlo@example.com',
      role: 'Driver',
      phone: '09123456783',
      joinedDate: 'November 09, 2026',
      completedRides: 18,
    ),
    ManagedUser(
      id: 'DRV-003',
      name: 'James Garcia',
      email: 'james@example.com',
      role: 'Driver',
      phone: '09123456784',
      joinedDate: 'November 13, 2026',
      completedRides: 10,
      isActive: false,
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ==========================================
  // USER COUNTS
  // ==========================================

  int get totalStudents =>
      users.where((u) => u.role == 'Student').length;

  int get totalDrivers =>
      users.where((u) => u.role == 'Driver').length;

  int get totalUsers => users.length;

  // ==========================================
  // FILTER USERS
  // ==========================================

  List<ManagedUser> get filteredUsers {
    return users.where((user) {
      final matchesRole = user.role == selectedRole;

      final matchesSearch =
          user.name.toLowerCase().contains(
                searchQuery.toLowerCase(),
              ) ||
          user.email.toLowerCase().contains(
                searchQuery.toLowerCase(),
              ) ||
          user.id.toLowerCase().contains(
                searchQuery.toLowerCase(),
              );

      final matchesStatus =
          selectedStatus == 'All' ||
          (selectedStatus == 'Active' && user.isActive) ||
          (selectedStatus == 'Inactive' && !user.isActive);

      return matchesRole && matchesSearch && matchesStatus;
    }).toList();
  }

  // ==========================================
  // USER DETAILS
  // ==========================================

  void showUserDetails(ManagedUser user) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),

              title: const Text(
                'User Details',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 35,
                      backgroundColor: const Color(0xFFF0EAFF),
                      child: Text(
                        user.initials,
                        style: const TextStyle(
                          fontSize: 23,
                          color: primaryPurple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      user.name,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 5),

                    Text(
                      user.email,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Divider(),

                    _DetailRow(
                      label: 'User ID',
                      value: user.id,
                    ),

                    _DetailRow(
                      label: 'Account Type',
                      value: user.role,
                    ),

                    _DetailRow(
                      label: 'Phone Number',
                      value: user.phone,
                    ),

                    _DetailRow(
                      label: 'Date Joined',
                      value: user.joinedDate,
                    ),

                    _DetailRow(
                      label: 'Completed Rides',
                      value: user.completedRides.toString(),
                    ),

                    _DetailRow(
                      label: 'Account Status',
                      value: user.isActive
                          ? 'Active'
                          : 'Inactive',
                      valueColor: user.isActive
                          ? Colors.green
                          : Colors.orange,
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

                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      user.isActive = !user.isActive;
                    });

                    setDialogState(() {});

                    Navigator.pop(dialogContext);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          user.isActive
                              ? 'Account activated successfully.'
                              : 'Account deactivated successfully.',
                        ),
                      ),
                    );
                  },

                  icon: Icon(
                    user.isActive
                        ? Icons.block
                        : Icons.check_circle,
                    size: 18,
                  ),

                  label: Text(
                    user.isActive
                        ? 'Deactivate'
                        : 'Activate',
                  ),

                  style: ElevatedButton.styleFrom(
                    backgroundColor: user.isActive
                        ? Colors.red
                        : Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ==========================================
  // BUILD PAGE
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,

      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,

        title: const Text(
          'User Management',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),

      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(18),

            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 1100,
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    const Text(
                      'Manage Users',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      'View and manage registered students and drivers.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(height: 22),

                    // SUMMARY CARDS

                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _SummaryCard(
                          title: 'Total Users',
                          value: totalUsers.toString(),
                          icon: Icons.people_outline,
                          width: 170,
                        ),

                        _SummaryCard(
                          title: 'Students',
                          value: totalStudents.toString(),
                          icon: Icons.school_outlined,
                          width: 170,
                        ),

                        _SummaryCard(
                          title: 'Drivers',
                          value: totalDrivers.toString(),
                          icon: Icons.directions_car_outlined,
                          width: 170,
                        ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    // STUDENT / DRIVER SELECTOR

                    const Text(
                      'Account Type',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 12),

                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: 'Student',
                          label: Text('Students'),
                          icon: Icon(Icons.school_outlined),
                        ),
                        ButtonSegment(
                          value: 'Driver',
                          label: Text('Drivers'),
                          icon: Icon(Icons.directions_car_outlined),
                        ),
                      ],

                      selected: {selectedRole},

                      onSelectionChanged: (value) {
                        setState(() {
                          selectedRole = value.first;
                        });
                      },
                    ),

                    const SizedBox(height: 22),

                    // SEARCH FIELD

                    TextField(
                      controller: _searchController,

                      onChanged: (value) {
                        setState(() {
                          searchQuery = value;
                        });
                      },

                      decoration: InputDecoration(
                        hintText: 'Search name, email or user ID...',
                        prefixIcon: const Icon(
                          Icons.search,
                          color: primaryPurple,
                        ),
                        suffixIcon:
                            searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear),
                                    onPressed: () {
                                      _searchController.clear();

                                      setState(() {
                                        searchQuery = '';
                                      });
                                    },
                                  )
                                : null,
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding:
                            const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFECEAF2),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFECEAF2),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: primaryPurple,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // STATUS FILTER

                    const Text(
                      'Account Status',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Wrap(
                      spacing: 8,
                      children: [
                        _statusChip('All'),
                        _statusChip('Active'),
                        _statusChip('Inactive'),
                      ],
                    ),

                    const SizedBox(height: 22),

                    // USER LIST HEADER

                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Registered Users',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        Text(
                          '${filteredUsers.length} users found',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 13),

                    // USER LIST

                    if (filteredUsers.isEmpty)
                      _emptyState()
                    else
                      ...filteredUsers.map(
                        (user) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: 10,
                          ),
                          child: _UserCard(
                            user: user,
                            onTap: () {
                              showUserDetails(user);
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ==========================================
  // STATUS FILTER CHIP
  // ==========================================

  Widget _statusChip(String status) {
    final isSelected = selectedStatus == status;

    return ChoiceChip(
      label: Text(status),
      selected: isSelected,

      selectedColor: const Color(0xFFECE4FF),

      backgroundColor: Colors.white,

      labelStyle: TextStyle(
        color: isSelected ? primaryPurple : Colors.black54,
        fontWeight: isSelected
            ? FontWeight.bold
            : FontWeight.normal,
        fontSize: 12,
      ),

      onSelected: (_) {
        setState(() {
          selectedStatus = status;
        });
      },
    );
  }

  // ==========================================
  // EMPTY STATE
  // ==========================================

  Widget _emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(35),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFECEAF2),
        ),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.people_outline,
            size: 48,
            color: Colors.grey,
          ),

          SizedBox(height: 12),

          Text(
            'No users found',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),

          SizedBox(height: 5),

          Text(
            'Try changing your search or filter.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// SUMMARY CARD
// ==========================================

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final double width;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(13),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: const Color(0xFFECEAF2),
        ),
      ),

      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFF0EAFF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: primaryPurple,
              size: 21,
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 11,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// USER CARD
// ==========================================

class _UserCard extends StatelessWidget {
  final ManagedUser user;
  final VoidCallback onTap;

  const _UserCard({
    required this.user,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor =
        user.isActive ? Colors.green : Colors.orange;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),

      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),

        child: Container(
          padding: const EdgeInsets.all(13),

          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: const Color(0xFFECEAF2),
            ),
          ),

          child: Row(
            children: [
              CircleAvatar(
                radius: 23,
                backgroundColor: const Color(0xFFF0EAFF),

                child: Text(
                  user.initials,
                  style: const TextStyle(
                    color: primaryPurple,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      user.email,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Wrap(
                      spacing: 6,
                      runSpacing: 5,
                      children: [
                        _SmallTag(
                          label: user.role,
                          color: primaryPurple,
                        ),

                        _SmallTag(
                          label: user.isActive
                              ? 'Active'
                              : 'Inactive',
                          color: statusColor,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 5),

              const Icon(
                Icons.chevron_right,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// SMALL TAG
// ==========================================

class _SmallTag extends StatelessWidget {
  final String label;
  final Color color;

  const _SmallTag({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),

      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(20),
      ),

      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ==========================================
// USER DETAIL ROW
// ==========================================

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: valueColor ?? Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
