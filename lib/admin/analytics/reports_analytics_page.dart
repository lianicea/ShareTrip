
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const Color analyticsPurple = Color(0xFF6935DC);
const Color analyticsBackground = Color(0xFFF7F6FC);

// ==========================================
// ANALYTICS RIDE MODEL
// ==========================================

class AnalyticsRide {
  final String id;
  final String studentName;
  final String driverName;
  final String pickup;
  final String destination;
  final DateTime date;
  final String status;
  final double fare;

  AnalyticsRide({
    required this.id,
    required this.studentName,
    required this.driverName,
    required this.pickup,
    required this.destination,
    required this.date,
    required this.status,
    required this.fare,
  });

  String get routeName => '$pickup → $destination';
}

// ==========================================
// REPORTS & ANALYTICS PAGE
// ==========================================

class ReportsAnalyticsPage extends StatefulWidget {
  const ReportsAnalyticsPage({super.key});

  @override
  State<ReportsAnalyticsPage> createState() =>
      _ReportsAnalyticsPageState();
}

class _ReportsAnalyticsPageState
    extends State<ReportsAnalyticsPage> {

  String selectedPeriod = 'Last 7 Days';

  // ==========================================
  // DEMO USER STATISTICS
  // ==========================================

  final int totalStudents = 3;
  final int totalDrivers = 3;
  final int verifiedDrivers = 1;
  final int pendingDrivers = 2;

  // ==========================================
  // DEMO RIDE RECORDS
  // Dates follow the November 2026 project demo.
  // ==========================================

  final List<AnalyticsRide> rides = [
    AnalyticsRide(
      id: 'RIDE-001',
      studentName: 'Juan Dela Cruz',
      driverName: 'Mark Santos',
      pickup: 'CMDI Main Campus',
      destination: 'Bay Public Market',
      date: DateTime(2026, 11, 18),
      status: 'Active',
      fare: 45,
    ),

    AnalyticsRide(
      id: 'RIDE-002',
      studentName: 'Maria Reyes',
      driverName: 'Carlo Mendoza',
      pickup: 'Bay Public Market',
      destination: 'CMDI Main Campus',
      date: DateTime(2026, 11, 18),
      status: 'Upcoming',
      fare: 35,
    ),

    AnalyticsRide(
      id: 'RIDE-003',
      studentName: 'Ana Santos',
      driverName: 'James Garcia',
      pickup: 'CMDI Main Campus',
      destination: 'Bay Church',
      date: DateTime(2026, 11, 17),
      status: 'Completed',
      fare: 40,
    ),

    AnalyticsRide(
      id: 'RIDE-004',
      studentName: 'Peter Cruz',
      driverName: 'Mark Santos',
      pickup: 'Bay Public Market',
      destination: 'CMDI Main Campus',
      date: DateTime(2026, 11, 17),
      status: 'Cancelled',
      fare: 45,
    ),

    AnalyticsRide(
      id: 'RIDE-005',
      studentName: 'Sofia Garcia',
      driverName: 'Carlo Mendoza',
      pickup: 'CMDI Main Campus',
      destination: 'Bay Church',
      date: DateTime(2026, 11, 16),
      status: 'Completed',
      fare: 35,
    ),

    AnalyticsRide(
      id: 'RIDE-006',
      studentName: 'Daniel Reyes',
      driverName: 'James Garcia',
      pickup: 'CMDI Main Campus',
      destination: 'Bay Public Market',
      date: DateTime(2026, 11, 15),
      status: 'Cancelled',
      fare: 45,
    ),
  ];

  // ==========================================
  // DATE FILTER
  // ==========================================

  List<AnalyticsRide> get filteredRides {
    final now = DateTime.now();

    final today = DateTime(
      now.year,
      now.month,
      now.day,
    );

    DateTime startDate;

    switch (selectedPeriod) {
      case 'Last 7 Days':
        startDate = today.subtract(
          const Duration(days: 6),
        );
        break;

      case 'Last 30 Days':
        startDate = today.subtract(
          const Duration(days: 29),
        );
        break;

      default:
        startDate = DateTime(2000, 1, 1);
    }

    return rides.where((ride) {
      final rideDate = DateTime(
        ride.date.year,
        ride.date.month,
        ride.date.day,
      );

      return !rideDate.isBefore(startDate) &&
          !rideDate.isAfter(today);
    }).toList();
  }

  // ==========================================
  // RIDE SUMMARY
  // ==========================================

  int get totalRides => filteredRides.length;

  int get completedRides => filteredRides
      .where((r) => r.status == 'Completed')
      .length;

  int get activeRides => filteredRides
      .where((r) => r.status == 'Active')
      .length;

  int get upcomingRides => filteredRides
      .where((r) => r.status == 'Upcoming')
      .length;

  int get cancelledRides => filteredRides
      .where((r) => r.status == 'Cancelled')
      .length;

  double get cancellationRate {
    if (totalRides == 0) return 0;

    return cancelledRides / totalRides * 100;
  }

  double get completionRate {
    if (totalRides == 0) return 0;

    return completedRides / totalRides * 100;
  }

  double get completedFareTotal {
    return filteredRides
        .where((r) => r.status == 'Completed')
        .fold<double>(0, (sum, r) => sum + r.fare);
  }

  // ==========================================
  // RIDE ACTIVITY CHART
  // ==========================================

  List<int> get dailyRideCounts {
    final now = DateTime.now();

    final today = DateTime(
      now.year,
      now.month,
      now.day,
    );

    return List.generate(7, (index) {
      final day = today.subtract(
        Duration(days: 6 - index),
      );

      return rides.where((ride) {
        return ride.date.year == day.year &&
            ride.date.month == day.month &&
            ride.date.day == day.day;
      }).length;
    });
  }

  List<String> get dailyLabels {
    const days = [
      'Sun',
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
    ];

    final now = DateTime.now();

    final today = DateTime(
      now.year,
      now.month,
      now.day,
    );

    return List.generate(7, (index) {
      final date = today.subtract(
        Duration(days: 6 - index),
      );

      return days[date.weekday % 7];
    });
  }

  // ==========================================
  // RIDE STATUS BREAKDOWN
  // ==========================================

  List<_StatusData> get statusBreakdown {
    if (totalRides == 0) return [];

    return [
      _StatusData(
        name: 'Completed',
        count: completedRides,
        color: Colors.green,
      ),

      _StatusData(
        name: 'Active',
        count: activeRides,
        color: analyticsPurple,
      ),

      _StatusData(
        name: 'Upcoming',
        count: upcomingRides,
        color: Colors.orange,
      ),

      _StatusData(
        name: 'Cancelled',
        count: cancelledRides,
        color: Colors.red,
      ),
    ];
  }

  // ==========================================
  // POPULAR ROUTES
  // ==========================================

  List<MapEntry<String, int>> get popularRoutes {
    final Map<String, int> routeCounts = {};

    for (final ride in filteredRides) {
      routeCounts[ride.routeName] =
          (routeCounts[ride.routeName] ?? 0) + 1;
    }

    final entries = routeCounts.entries.toList();

    entries.sort(
      (a, b) => b.value.compareTo(a.value),
    );

    return entries;
  }

  // ==========================================
  // DATE LABEL
  // ==========================================

  String get periodLabel {
    switch (selectedPeriod) {
      case 'Last 7 Days':
        return 'Daily Ride Activity (Last 7 Days)';
      case 'Last 30 Days':
        return 'Daily Ride Activity (Last 7 Days)';
      default:
        return 'Daily Ride Activity';
    }
  }

  // ==========================================
  // CSV EXPORT
  // ==========================================

  String escapeCsv(String value) {
    return '"${value.replaceAll('"', '""')}"';
  }

  Future<void> exportReport() async {
    if (filteredRides.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No ride records available to export.'),
        ),
      );
      return;
    }

    final csv = StringBuffer();

    csv.writeln(
      'Ride ID,Student,Driver,Pickup,Destination,Date,Status,Fare',
    );

    for (final ride in filteredRides) {
      csv.writeln([
        escapeCsv(ride.id),
        escapeCsv(ride.studentName),
        escapeCsv(ride.driverName),
        escapeCsv(ride.pickup),
        escapeCsv(ride.destination),
        escapeCsv(
          '${ride.date.month}/${ride.date.day}/${ride.date.year}',
        ),
        escapeCsv(ride.status),
        ride.fare.toStringAsFixed(2),
      ].join(','));
    }

    await Clipboard.setData(
      ClipboardData(text: csv.toString()),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'CSV report copied! Paste it into Excel.',
        ),
      ),
    );
  }

  // ==========================================
  // BUILD PAGE
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: analyticsBackground,

      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,

        title: const Text(
          'Reports & Analytics',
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
              maxWidth: 1100,
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                const Text(
                  'System Analytics',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  'View ShareTrip statistics and overall system performance.',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 22),

                // DATE FILTER

                const Text(
                  'Report Period',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 10),

                DropdownButtonFormField<String>(
                  initialValue: selectedPeriod,
                  isExpanded: true,

                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,

                    prefixIcon: const Icon(
                      Icons.calendar_month_outlined,
                      color: analyticsPurple,
                    ),

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Color(0xFFECEAF2),
                      ),
                    ),
                  ),

                  items: const [
                    DropdownMenuItem(
                      value: 'Last 7 Days',
                      child: Text('Last 7 Days'),
                    ),

                    DropdownMenuItem(
                      value: 'Last 30 Days',
                      child: Text('Last 30 Days'),
                    ),

                    DropdownMenuItem(
                      value: 'All Time',
                      child: Text('All Time'),
                    ),
                  ],

                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        selectedPeriod = value;
                      });
                    }
                  },
                ),

                const SizedBox(height: 22),

                // RIDE STATISTICS

                const Text(
                  'Ride Statistics',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 13),

                Wrap(
                  spacing: 10,
                  runSpacing: 10,

                  children: [
                    _AnalyticsSummaryCard(
                      title: 'Total Rides',
                      value: totalRides.toString(),
                      icon: Icons.directions_car_outlined,
                      color: analyticsPurple,
                    ),

                    _AnalyticsSummaryCard(
                      title: 'Completed Rides',
                      value: completedRides.toString(),
                      icon: Icons.check_circle_outline,
                      color: Colors.green,
                    ),

                    _AnalyticsSummaryCard(
                      title: 'Active Rides',
                      value: activeRides.toString(),
                      icon: Icons.route_outlined,
                      color: Colors.blue,
                    ),

                    _AnalyticsSummaryCard(
                      title: 'Cancelled Rides',
                      value: cancelledRides.toString(),
                      icon: Icons.cancel_outlined,
                      color: Colors.red,
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // USER STATISTICS

                const Text(
                  'User Statistics',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 13),

                Wrap(
                  spacing: 10,
                  runSpacing: 10,

                  children: [
                    _AnalyticsSummaryCard(
                      title: 'Total Students',
                      value: totalStudents.toString(),
                      icon: Icons.school_outlined,
                      color: analyticsPurple,
                    ),

                    _AnalyticsSummaryCard(
                      title: 'Total Drivers',
                      value: totalDrivers.toString(),
                      icon: Icons.person_outline,
                      color: Colors.blue,
                    ),

                    _AnalyticsSummaryCard(
                      title: 'Verified Drivers',
                      value: verifiedDrivers.toString(),
                      icon: Icons.verified_user_outlined,
                      color: Colors.green,
                    ),

                    _AnalyticsSummaryCard(
                      title: 'Pending Verification',
                      value: pendingDrivers.toString(),
                      icon: Icons.pending_actions,
                      color: Colors.orange,
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // RIDE ACTIVITY CHART

                _AnalyticsSection(
                  title: periodLabel,
                  child: _DailyRideChart(
                    counts: dailyRideCounts,
                    labels: dailyLabels,
                  ),
                ),

                const SizedBox(height: 20),

                // STATUS BREAKDOWN

                _AnalyticsSection(
                  title: 'Ride Status Breakdown',

                  child: Column(
                    children: [
                      if (totalRides == 0)
                        const Text(
                          'No ride records available.',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        )
                      else
                        ...statusBreakdown.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: 15,
                            ),
                            child: _StatusBreakdownRow(
                              item: item,
                              total: totalRides,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // RIDE PERFORMANCE

                _AnalyticsSection(
                  title: 'Ride Performance',

                  child: Column(
                    children: [
                      _PerformanceRow(
                        title: 'Completion Rate',
                        value: completionRate,
                        color: Colors.green,
                      ),

                      const SizedBox(height: 18),

                      _PerformanceRow(
                        title: 'Cancellation Rate',
                        value: cancellationRate,
                        color: Colors.red,
                      ),

                      const Divider(height: 30),

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          const Expanded(
                            child: Text(
                              'Completed Ride Fare Total',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ),

                          Text(
                            '₱${completedFareTotal.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                              color: analyticsPurple,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // POPULAR ROUTES

                _AnalyticsSection(
                  title: 'Popular Routes',

                  child: popularRoutes.isEmpty
                      ? const Text(
                          'No route data available.',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        )
                      : Column(
                          children: List.generate(
                            popularRoutes.length,
                            (index) {
                              final route = popularRoutes[index];

                              return Padding(
                                padding:
                                    const EdgeInsets.only(bottom: 14),

                                child: Row(
                                  children: [
                                    Container(
                                      width: 30,
                                      height: 30,

                                      alignment: Alignment.center,

                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF0EAFF),
                                        borderRadius:
                                            BorderRadius.circular(9),
                                      ),

                                      child: Text(
                                        '${index + 1}',
                                        style: const TextStyle(
                                          color: analyticsPurple,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),

                                    const SizedBox(width: 10),

                                    Expanded(
                                      child: Text(
                                        route.key,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),

                                    Text(
                                      '${route.value} rides',
                                      style: const TextStyle(
                                        color: analyticsPurple,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                ),

                const SizedBox(height: 20),

                // EXPORT REPORT

                SizedBox(
                  width: double.infinity,
                  height: 49,

                  child: ElevatedButton.icon(
                    onPressed: exportReport,

                    icon: const Icon(
                      Icons.download_outlined,
                    ),

                    label: const Text(
                      'Export CSV Report',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: analyticsPurple,
                      foregroundColor: Colors.white,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Exported CSV data can be pasted into Microsoft Excel. '
                  'All figures currently use sample records.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// STATUS DATA MODEL
// ==========================================

class _StatusData {
  final String name;
  final int count;
  final Color color;

  _StatusData({
    required this.name,
    required this.count,
    required this.color,
  });
}

// ==========================================
// ANALYTICS SUMMARY CARD
// ==========================================

class _AnalyticsSummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _AnalyticsSummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 165,

      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 11,
      ),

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
            width: 36,
            height: 36,

            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),

            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),

          const SizedBox(width: 9),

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
                    fontSize: 10,
                    color: Colors.grey,
                  ),
                  maxLines: 2,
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
// ANALYTICS SECTION
// ==========================================

class _AnalyticsSection extends StatelessWidget {
  final String title;
  final Widget child;

  const _AnalyticsSection({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFECEAF2),
        ),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 18),

          child,
        ],
      ),
    );
  }
}

// ==========================================
// DAILY RIDE CHART
// ==========================================

class _DailyRideChart extends StatelessWidget {
  final List<int> counts;
  final List<String> labels;

  const _DailyRideChart({
    required this.counts,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    final maxCount = counts.isEmpty
        ? 1
        : counts.reduce((a, b) => a > b ? a : b);

    return SizedBox(
      height: 145,

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: List.generate(counts.length, (index) {
          final count = counts[index];

          final barHeight = count == 0
              ? 4.0
              : (count / (maxCount == 0 ? 1 : maxCount)) * 90;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),

              child: Column(
                children: [
                  Text(
                    count.toString(),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.black54,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,

                      child: Container(
                        width: 25,
                        height: barHeight,

                        decoration: const BoxDecoration(
                          color: analyticsPurple,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(5),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 9),

                  Text(
                    labels[index],
                    style: const TextStyle(
                      fontSize: 9,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ==========================================
// STATUS BREAKDOWN ROW
// ==========================================

class _StatusBreakdownRow extends StatelessWidget {
  final _StatusData item;
  final int total;

  const _StatusBreakdownRow({
    required this.item,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = total == 0
        ? 0.0
        : item.count / total;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 9,
                  height: 9,

                  decoration: BoxDecoration(
                    color: item.color,
                    shape: BoxShape.circle,
                  ),
                ),

                const SizedBox(width: 8),

                Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 12,
                  ),
                ),
              ],
            ),

            Text(
              '${item.count} (${(percentage * 100).toStringAsFixed(1)}%)',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        const SizedBox(height: 7),

        ClipRRect(
          borderRadius: BorderRadius.circular(10),

          child: LinearProgressIndicator(
            value: percentage,
            minHeight: 7,
            backgroundColor: const Color(0xFFECEAF2),
            valueColor: AlwaysStoppedAnimation<Color>(
              item.color,
            ),
          ),
        ),
      ],
    );
  }
}

// ==========================================
// PERFORMANCE ROW
// ==========================================

class _PerformanceRow extends StatelessWidget {
  final String title;
  final double value;
  final Color color;

  const _PerformanceRow({
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black54,
              ),
            ),

            Text(
              '${value.toStringAsFixed(1)}%',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: color,
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        ClipRRect(
          borderRadius: BorderRadius.circular(10),

          child: LinearProgressIndicator(
            value: value / 100,
            minHeight: 8,
            backgroundColor: const Color(0xFFECEAF2),
            valueColor: AlwaysStoppedAnimation<Color>(
              color,
            ),
          ),
        ),
      ],
    );
  }
}
