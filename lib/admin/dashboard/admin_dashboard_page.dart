import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';


const Color _navy = Color(0xFF101027);
const Color _purple = Color(0xFF6935DC);
const Color _lightPurple = Color(0xFF8555F5);
const Color _pageBackground = Color(0xFFF6F5FA);
const Color _textMuted = Color(0xFF77758A);

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  final SupabaseClient _supabase = Supabase.instance.client;

  Map<String, dynamic> _summary = <String, dynamic>{};
  bool _loading = true;
  bool _loggingOut = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        throw Exception('No active admin session. Please sign in again.');
      }

      final response = await _supabase.rpc('admin_dashboard_summary');
      if (response is! Map) {
        throw Exception('The dashboard summary returned an unexpected response.');
      }

      final data = Map<String, dynamic>.from(response);
      if (!mounted) return;
      setState(() {
        _summary = data;
        _loading = false;
      });
    } on PostgrestException catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = _friendlyRpcError(error);
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  String _friendlyRpcError(PostgrestException error) {
    final message = error.message.toLowerCase();
    if (message.contains('admin_dashboard_summary') ||
        message.contains('function') && message.contains('schema cache')) {
      return 'Dashboard database function is not installed yet. Run admin_dashboard_setup.sql in the Supabase SQL Editor.';
    }
    if (message.contains('admin access') ||
        message.contains('permission denied') ||
        error.code == '42501') {
      return 'Your account does not have Admin access. Check that public.profiles.role is set to admin.';
    }
    if (message.contains('driver_documents')) {
      return 'The driver_documents table is missing. Run driver_documents_setup.sql first, then refresh this dashboard.';
    }
    return error.message;
  }

  int _intValue(String key) {
    final value = _summary[key];
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  double _doubleValue(String key) {
    final value = _summary[key];
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  List<Map<String, dynamic>> _listValue(String key) {
    final value = _summary[key];
    if (value is! List) return <Map<String, dynamic>>[];
    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  String _formatDate(dynamic rawValue) {
    final parsed = DateTime.tryParse(rawValue?.toString() ?? '');
    if (parsed == null) return 'Date unavailable';
    final local = parsed.toLocal();
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final suffix = local.hour >= 12 ? 'PM' : 'AM';
    return '${_monthName(local.month)} ${local.day}, ${local.year} · $hour:$minute $suffix';
  }

  String _monthName(int month) {
    const names = <String>[
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return names[month - 1];
  }

  String get _todayLabel {
    final now = DateTime.now();
    return '${_monthName(now.month)} ${now.day}, ${now.year}';
  }

  Future<void> _logout() async {
    if (_loggingOut) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You will be returned to the Admin welcome screen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    setState(() => _loggingOut = true);
    try {
      await _supabase.auth.signOut();
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to sign out: $error')),
      );
    } finally {
      if (mounted) setState(() => _loggingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userEmail = _supabase.auth.currentUser?.email ?? 'Admin account';

    return Scaffold(
      backgroundColor: _pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        titleSpacing: 20,
        title: const Row(
          children: [
            Icon(Icons.route_rounded, color: _purple, size: 25),
            SizedBox(width: 9),
            Text(
              'ShareTrip Admin',
              style: TextStyle(
                color: _navy,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh dashboard',
            onPressed: _loading ? null : _loadDashboard,
            icon: const Icon(Icons.refresh_rounded, color: _navy),
          ),
          PopupMenuButton<String>(
            tooltip: 'Admin account',
            icon: const CircleAvatar(
              radius: 16,
              backgroundColor: Color(0xFFEDE6FF),
              child: Icon(Icons.admin_panel_settings_outlined, color: _purple, size: 19),
            ),
            onSelected: (value) {
              if (value == 'logout') _logout();
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'account',
                enabled: false,
                child: SizedBox(
                  width: 190,
                  child: Text(userEmail, maxLines: 2, overflow: TextOverflow.ellipsis),
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 18, color: Colors.redAccent),
                    SizedBox(width: 9),
                    Text('Sign Out'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        color: _purple,
        onRefresh: _loadDashboard,
        child: _loading && _summary.isEmpty
            ? const ListView(
                physics: AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(height: 240),
                  Center(child: CircularProgressIndicator(color: _purple)),
                  SizedBox(height: 16),
                  Center(child: Text('Loading ShareTrip data...')),
                ],
              )
            : _error != null && _summary.isEmpty
                ? _buildErrorState()
                : _buildDashboard(userEmail),
      ),
    );
  }

  Widget _buildErrorState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(22),
      children: [
        const SizedBox(height: 95),
        const Icon(Icons.cloud_off_outlined, size: 58, color: Colors.redAccent),
        const SizedBox(height: 16),
        const Text(
          'Unable to load dashboard',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _navy),
        ),
        const SizedBox(height: 9),
        Text(
          _error ?? 'Something went wrong while loading dashboard data.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, color: _textMuted, height: 1.5),
        ),
        const SizedBox(height: 18),
        Center(
          child: FilledButton.icon(
            onPressed: _loadDashboard,
            icon: const Icon(Icons.refresh),
            label: const Text('Try Again'),
          ),
        ),
      ],
    );
  }

  Widget _buildDashboard(String userEmail) {
    final recentRides = _listValue('recent_rides');
    final recentReports = _listValue('recent_reports');

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 30),
      children: [
        Container(
          padding: const EdgeInsets.all(21),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_navy, Color(0xFF392276), _purple],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: _purple.withValues(alpha: 0.15),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.waving_hand_rounded, color: Color(0xFFFFD27D), size: 21),
                  SizedBox(width: 8),
                  Text(
                    'Welcome back, Admin',
                    style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              Text(
                userEmail,
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  const Icon(Icons.calendar_today_outlined, color: Colors.white70, size: 14),
                  const SizedBox(width: 7),
                  Text(_todayLabel, style: const TextStyle(color: Colors.white70, fontSize: 11)),
                  const Spacer(),
                  if (_loading)
                    const SizedBox(
                      width: 13,
                      height: 13,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  else
                    const Icon(Icons.cloud_done_outlined, color: Color(0xFF82E6B2), size: 16),
                  const SizedBox(width: 5),
                  Text(
                    _loading ? 'Updating' : 'Live database summary',
                    style: const TextStyle(color: Colors.white70, fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF4E5),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 18),
                const SizedBox(width: 8),
                Expanded(child: Text(_error!, style: const TextStyle(fontSize: 10))),
                TextButton(onPressed: _loadDashboard, child: const Text('Retry')),
              ],
            ),
          ),
        ],
        const SizedBox(height: 23),
        const _SectionHeading(title: 'System Overview', subtitle: 'Live statistics from your ShareTrip database'),
        const SizedBox(height: 13),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 850 ? 4 : 2;
            final metrics = <_DashboardMetric>[
              _DashboardMetric('Students', _intValue('total_students').toString(), Icons.school_outlined, const Color(0xFF5B61D6)),
              _DashboardMetric('Drivers', _intValue('total_drivers').toString(), Icons.directions_car_outlined, const Color(0xFF168B78)),
              _DashboardMetric('Total Rides', _intValue('total_rides').toString(), Icons.route_outlined, _purple),
              _DashboardMetric('Active Rides', _intValue('active_rides').toString(), Icons.my_location_outlined, const Color(0xFFE18A27)),
              _DashboardMetric('Pending Requests', _intValue('pending_requests').toString(), Icons.pending_actions_outlined, const Color(0xFFCF6A38)),
              _DashboardMetric('Pending Documents', _intValue('pending_documents').toString(), Icons.verified_user_outlined, const Color(0xFF8B55C7)),
              _DashboardMetric('Open Reports', _intValue('open_reports').toString(), Icons.report_gmailerrorred_outlined, const Color(0xFFD34F64)),
              _DashboardMetric('Completed Rides', _intValue('completed_rides').toString(), Icons.check_circle_outline, const Color(0xFF258B56)),
            ];

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: metrics.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 11,
                mainAxisSpacing: 11,
                mainAxisExtent: 112,
              ),
              itemBuilder: (context, index) => _MetricCard(metric: metrics[index]),
            );
          },
        ),
        const SizedBox(height: 23),
        _SectionHeading(
          title: 'Community Feedback',
          subtitle: '${_intValue('ratings_count')} submitted ratings',
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF6E5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star_rounded, color: Color(0xFFE4A52B), size: 18),
                const SizedBox(width: 4),
                Text(
                  _doubleValue('average_rating').toStringAsFixed(1),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: _navy),
                ),
                const Text(' / 5', style: TextStyle(fontSize: 10, color: _textMuted)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 13),
        _buildRecentRides(recentRides),
        const SizedBox(height: 20),
        _buildRecentReports(recentReports),
        const SizedBox(height: 17),
        const Center(
          child: Text(
            'ShareTrip Admin · CMDI Community Ride-Sharing',
            style: TextStyle(fontSize: 10, color: _textMuted),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentRides(List<Map<String, dynamic>> rides) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFEAE8F1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeading(title: 'Recent Rides', subtitle: 'Latest ride records'),
          const SizedBox(height: 10),
          if (rides.isEmpty)
            const _EmptyNotice(message: 'No ride records yet.')
          else
            ...rides.map((ride) {
              final pickup = (ride['pickup'] ?? 'Pickup').toString();
              final destination = (ride['destination'] ?? 'Destination').toString();
              final driver = (ride['driver_name'] ?? 'Driver').toString();
              final status = (ride['status'] ?? 'unknown').toString();
              return Padding(
                padding: const EdgeInsets.only(top: 9),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0EBFF),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(Icons.route_outlined, color: _purple, size: 19),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$pickup → $destination',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: _navy),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '$driver · ${_formatDate(ride['created_at'])}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 9, color: _textMuted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 7),
                    _StatusChip(status: status),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildRecentReports(List<Map<String, dynamic>> reports) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFEAE8F1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeading(title: 'Recent Safety Reports', subtitle: 'Latest submitted concerns'),
          const SizedBox(height: 10),
          if (reports.isEmpty)
            const _EmptyNotice(message: 'No safety reports submitted.')
          else
            ...reports.map((report) {
              final reporter = (report['reporter_name'] ?? 'ShareTrip user').toString();
              final message = (report['message'] ?? '').toString();
              final status = (report['status'] ?? 'open').toString();
              return Padding(
                padding: const EdgeInsets.only(top: 9),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.shield_outlined, color: Color(0xFFD34F64), size: 21),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(reporter, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: _navy)),
                          const SizedBox(height: 3),
                          Text(message, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: _textMuted)),
                          const SizedBox(height: 3),
                          Text(_formatDate(report['created_at']), style: const TextStyle(fontSize: 9, color: _textMuted)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 7),
                    _StatusChip(status: status),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _DashboardMetric {
  final String label;
  final String value;
  final IconData icon;
  final Color accent;

  const _DashboardMetric(this.label, this.value, this.icon, this.accent);
}

class _MetricCard extends StatelessWidget {
  final _DashboardMetric metric;

  const _MetricCard({required this.metric});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEAE8F1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: metric.accent.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(metric.icon, color: metric.accent, size: 18),
              ),
              const Spacer(),
              const Icon(Icons.trending_up_rounded, color: Color(0xFFB7B4C7), size: 16),
            ],
          ),
          Text(
            metric.value,
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: _navy),
          ),
          Text(
            metric.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10, color: _textMuted, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const _SectionHeading({
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: _navy)),
              if (subtitle != null) ...[
                const SizedBox(height: 3),
                Text(subtitle!, style: const TextStyle(fontSize: 10, color: _textMuted)),
              ],
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final normalized = status.toLowerCase();
    final Color color;
    switch (normalized) {
      case 'completed':
      case 'approved':
      case 'resolved':
        color = const Color(0xFF238653);
        break;
      case 'in_progress':
      case 'accepted':
      case 'acknowledged':
        color = const Color(0xFF3E63B8);
        break;
      case 'rejected':
      case 'cancelled':
        color = const Color(0xFFBC4456);
        break;
      case 'pending':
      case 'open':
      default:
        color = const Color(0xFFB7791F);
        break;
    }

    final label = normalized.replaceAll('_', ' ');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 8, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _EmptyNotice extends StatelessWidget {
  final String message;

  const _EmptyNotice({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: Center(
        child: Text(message, style: const TextStyle(fontSize: 10, color: _textMuted)),
      ),
    );
  }
}
