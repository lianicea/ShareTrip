
import 'package:flutter/material.dart';

const Color _ridePurple = Color(0xFF6935DC);
const Color _rideBackground = Color(0xFFF7F6FC);

// ==========================================
// RIDE MODEL
// ==========================================

class RideRecord {
  final String id;
  final String studentName;
  final String driverName;
  final String pickup;
  final String destination;
  final String date;
  final String time;
  final String vehicle;
  final String plateNumber;
  final int passengers;
  final double fare;

  String status;

  RideRecord({
    required this.id,
    required this.studentName,
    required this.driverName,
    required this.pickup,
    required this.destination,
    required this.date,
    required this.time,
    required this.vehicle,
    required this.plateNumber,
    required this.passengers,
    required this.fare,
    required this.status,
  });
}

// ==========================================
// RIDE MANAGEMENT PAGE
// ==========================================

class RideManagementPage extends StatefulWidget {
  const RideManagementPage({super.key});

  @override
  State<RideManagementPage> createState() =>
      _RideManagementPageState();
}

class _RideManagementPageState
    extends State<RideManagementPage> {

  final TextEditingController _searchController =
      TextEditingController();

  String selectedStatus = 'All';
  String searchQuery = '';

  // ==========================================
  // DEMO RIDE RECORDS
  // ==========================================

  final List<RideRecord> rides = [
    RideRecord(
      id: 'RIDE-001',
      studentName: 'Juan Dela Cruz',
      driverName: 'Mark Santos',
      pickup: 'CMDI Main Campus',
      destination: 'Bay Public Market',
      date: 'November 18, 2026',
      time: '10:30 AM',
      vehicle: 'Toyota Vios 2022',
      plateNumber: 'ABC 1234',
      passengers: 1,
      fare: 45.00,
      status: 'Active',
    ),

    RideRecord(
      id: 'RIDE-002',
      studentName: 'Maria Reyes',
      driverName: 'Carlo Mendoza',
      pickup: 'Bay Public Market',
      destination: 'CMDI Main Campus',
      date: 'November 18, 2026',
      time: '11:30 AM',
      vehicle: 'Honda Click 125i',
      plateNumber: 'XYZ 5678',
      passengers: 1,
      fare: 35.00,
      status: 'Upcoming',
    ),

    RideRecord(
      id: 'RIDE-003',
      studentName: 'Ana Santos',
      driverName: 'James Garcia',
      pickup: 'CMDI Main Campus',
      destination: 'Bay Church',
      date: 'November 17, 2026',
      time: '08:00 AM',
      vehicle: 'Mitsubishi Mirage',
      plateNumber: 'DEF 9012',
      passengers: 1,
      fare: 40.00,
      status: 'Completed',
    ),

    RideRecord(
      id: 'RIDE-004',
      studentName: 'Peter Cruz',
      driverName: 'Mark Santos',
      pickup: 'Bay Public Market',
      destination: 'CMDI Main Campus',
      date: 'November 17, 2026',
      time: '09:00 AM',
      vehicle: 'Toyota Vios 2022',
      plateNumber: 'ABC 1234',
      passengers: 1,
      fare: 45.00,
      status: 'Cancelled',
    ),

    RideRecord(
      id: 'RIDE-005',
      studentName: 'Sofia Garcia',
      driverName: 'Carlo Mendoza',
      pickup: 'Bay Church',
      destination: 'CMDI Main Campus',
      date: 'November 19, 2026',
      time: '07:30 AM',
      vehicle: 'Honda Click 125i',
      plateNumber: 'XYZ 5678',
      passengers: 1,
      fare: 30.00,
      status: 'Upcoming',
    ),

    RideRecord(
      id: 'RIDE-006',
      studentName: 'Daniel Reyes',
      driverName: 'James Garcia',
      pickup: 'CMDI Main Campus',
      destination: 'Bay Public Market',
      date: 'November 18, 2026',
      time: '01:00 PM',
      vehicle: 'Mitsubishi Mirage',
      plateNumber: 'DEF 9012',
      passengers: 2,
      fare: 50.00,
      status: 'Active',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ==========================================
  // SUMMARY COUNTS
  // ==========================================

  int get totalRides => rides.length;

  int get activeRides =>
      rides.where((ride) => ride.status == 'Active').length;

  int get upcomingRides =>
      rides.where((ride) => ride.status == 'Upcoming').length;

  int get completedRides =>
      rides.where((ride) => ride.status == 'Completed').length;

  int get cancelledRides =>
      rides.where((ride) => ride.status == 'Cancelled').length;

  // ==========================================
  // SEARCH AND FILTER
  // ==========================================

  List<RideRecord> get filteredRides {
    return rides.where((ride) {
      final matchesStatus =
          selectedStatus == 'All' ||
          ride.status == selectedStatus;

      final query = searchQuery.toLowerCase();

      final matchesSearch =
          ride.id.toLowerCase().contains(query) ||
          ride.studentName.toLowerCase().contains(query) ||
          ride.driverName.toLowerCase().contains(query) ||
          ride.pickup.toLowerCase().contains(query) ||
          ride.destination.toLowerCase().contains(query);

      return matchesStatus && matchesSearch;
    }).toList();
  }

  // ==========================================
  // STATUS COLOR
  // ==========================================

  Color statusColor(String status) {
    switch (status) {
      case 'Active':
        return Colors.green;

      case 'Upcoming':
        return Colors.orange;

      case 'Completed':
        return Colors.blue;

      case 'Cancelled':
        return Colors.red;

      default:
        return Colors.grey;
    }
  }

  // ==========================================
  // UPDATE RIDE STATUS
  // ==========================================

  Future<void> changeRideStatus(
    RideRecord ride,
    String newStatus,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Update Ride Status?',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          content: Text(
            'Change ${ride.id} status from '
            '${ride.status} to $newStatus?',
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
                backgroundColor: _ridePurple,
                foregroundColor: Colors.white,
              ),

              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      ride.status = newStatus;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${ride.id} status updated to $newStatus.',
        ),
      ),
    );
  }

  // ==========================================
  // RIDE DETAILS
  // ==========================================

  void showRideDetails(RideRecord ride) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),

          title: const Text(
            'Ride Details',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          content: SizedBox(
            width: 420,

            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [

                  // RIDE ID AND STATUS

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        ride.id,
                        style: const TextStyle(
                          color: _ridePurple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      _RideStatusBadge(
                        status: ride.status,
                        color: statusColor(ride.status),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  const Divider(),

                  // STUDENT AND DRIVER

                  const Text(
                    'Ride Participants',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 12),

                  _RideDetailRow(
                    label: 'Student',
                    value: ride.studentName,
                    icon: Icons.school_outlined,
                  ),

                  _RideDetailRow(
                    label: 'Driver',
                    value: ride.driverName,
                    icon: Icons.person_outline,
                  ),

                  const SizedBox(height: 14),

                  const Divider(),

                  // ROUTE INFORMATION

                  const Text(
                    'Route Information',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 12),

                  _RideDetailRow(
                    label: 'Pickup Location',
                    value: ride.pickup,
                    icon: Icons.my_location,
                  ),

                  _RideDetailRow(
                    label: 'Destination',
                    value: ride.destination,
                    icon: Icons.location_on_outlined,
                  ),

                  const SizedBox(height: 12),

                  // MAP PLACEHOLDER

                  Container(
                    width: double.infinity,
                    height: 125,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAE6F5),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFDED6F1),
                      ),
                    ),

                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.map_outlined,
                          color: _ridePurple,
                          size: 35,
                        ),

                        SizedBox(height: 8),

                        Text(
                          'Ride Route Map',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),

                        SizedBox(height: 4),

                        Text(
                          'Map integration will be added later.',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 15),

                  const Divider(),

                  // SCHEDULE

                  const Text(
                    'Ride Schedule',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 10),

                  _RideDetailRow(
                    label: 'Date',
                    value: ride.date,
                    icon: Icons.calendar_today_outlined,
                  ),

                  _RideDetailRow(
                    label: 'Time',
                    value: ride.time,
                    icon: Icons.access_time,
                  ),

                  const SizedBox(height: 15),

                  const Divider(),

                  // VEHICLE DETAILS

                  const Text(
                    'Vehicle Information',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 10),

                  _RideDetailRow(
                    label: 'Vehicle',
                    value: ride.vehicle,
                    icon: Icons.directions_car_outlined,
                  ),

                  _RideDetailRow(
                    label: 'Plate Number',
                    value: ride.plateNumber,
                    icon: Icons.confirmation_number_outlined,
                  ),

                  _RideDetailRow(
                    label: 'Passengers',
                    value: ride.passengers.toString(),
                    icon: Icons.people_outline,
                  ),

                  const SizedBox(height: 15),

                  const Divider(),

                  // FARE

                  _RideDetailRow(
                    label: 'Ride Fare',
                    value: '₱${ride.fare.toStringAsFixed(2)}',
                    icon: Icons.payments_outlined,
                  ),
                ],
              ),
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Close'),
            ),

            // UPCOMING: START RIDE

            if (ride.status == 'Upcoming')
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(dialogContext);

                  changeRideStatus(ride, 'Active');
                },

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),

                child: const Text('Start Ride'),
              ),

            // ACTIVE: COMPLETE RIDE

            if (ride.status == 'Active')
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(dialogContext);

                  changeRideStatus(ride, 'Completed');
                },

                style: ElevatedButton.styleFrom(
                  backgroundColor: _ridePurple,
                  foregroundColor: Colors.white,
                ),

                child: const Text('Complete Ride'),
              ),
          ],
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
      backgroundColor: _rideBackground,

      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,

        title: const Text(
          'Ride Management',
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
                  'Manage Rides',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  'Monitor and manage all ShareTrip rides.',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 22),

                // SUMMARY CARDS

                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _RideSummaryCard(
                      title: 'Total Rides',
                      value: totalRides.toString(),
                      icon: Icons.directions_car_outlined,
                      color: _ridePurple,
                    ),

                    _RideSummaryCard(
                      title: 'Active',
                      value: activeRides.toString(),
                      icon: Icons.route_outlined,
                      color: Colors.green,
                    ),

                    _RideSummaryCard(
                      title: 'Upcoming',
                      value: upcomingRides.toString(),
                      icon: Icons.schedule,
                      color: Colors.orange,
                    ),

                    _RideSummaryCard(
                      title: 'Completed',
                      value: completedRides.toString(),
                      icon: Icons.check_circle_outline,
                      color: Colors.blue,
                    ),

                    _RideSummaryCard(
                      title: 'Cancelled',
                      value: cancelledRides.toString(),
                      icon: Icons.cancel_outlined,
                      color: Colors.red,
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // SEARCH BAR

                TextField(
                  controller: _searchController,

                  onChanged: (value) {
                    setState(() {
                      searchQuery = value;
                    });
                  },

                  decoration: InputDecoration(
                    hintText:
                        'Search ride ID, student, driver or location...',

                    prefixIcon: const Icon(
                      Icons.search,
                      color: _ridePurple,
                    ),

                    suffixIcon: searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();

                              setState(() {
                                searchQuery = '';
                              });
                            },
                            icon: const Icon(Icons.clear),
                          )
                        : null,

                    filled: true,
                    fillColor: Colors.white,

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
                        color: _ridePurple,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                // STATUS FILTER

                const Text(
                  'Ride Status',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 10),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _statusChip('All'),
                    _statusChip('Active'),
                    _statusChip('Upcoming'),
                    _statusChip('Completed'),
                    _statusChip('Cancelled'),
                  ],
                ),

                const SizedBox(height: 22),

                // RIDE LIST HEADER

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Ride Records',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Text(
                      '${filteredRides.length} rides found',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 13),

                // RIDE LIST

                if (filteredRides.isEmpty)
                  _emptyState()
                else
                  ...filteredRides.map(
                    (ride) => Padding(
                      padding: const EdgeInsets.only(
                        bottom: 11,
                      ),

                      child: _RideCard(
                        ride: ride,
                        color: statusColor(ride.status),

                        onTap: () {
                          showRideDetails(ride);
                        },
                      ),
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
        color: isSelected ? _ridePurple : Colors.black54,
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
            Icons.directions_car_outlined,
            size: 48,
            color: Colors.grey,
          ),

          SizedBox(height: 12),

          Text(
            'No rides found',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),

          SizedBox(height: 5),

          Text(
            'Try changing your search or ride status.',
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
// RIDE SUMMARY CARD
// ==========================================

class _RideSummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _RideSummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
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
// RIDE CARD
// ==========================================

class _RideCard extends StatelessWidget {
  final RideRecord ride;
  final Color color;
  final VoidCallback onTap;

  const _RideCard({
    required this.ride,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),

      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),

        child: Container(
          padding: const EdgeInsets.all(14),

          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: const Color(0xFFECEAF2),
            ),
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // RIDE HEADER

              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    ride.id,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: _ridePurple,
                    ),
                  ),

                  _RideStatusBadge(
                    status: ride.status,
                    color: color,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // PARTICIPANTS

              Row(
                children: [
                  const Icon(
                    Icons.school_outlined,
                    color: Colors.grey,
                    size: 16,
                  ),

                  const SizedBox(width: 7),

                  Expanded(
                    child: Text(
                      ride.studentName,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const Text(
                    'Student',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 7),

              Row(
                children: [
                  const Icon(
                    Icons.person_outline,
                    color: Colors.grey,
                    size: 16,
                  ),

                  const SizedBox(width: 7),

                  Expanded(
                    child: Text(
                      ride.driverName,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const Text(
                    'Driver',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              const Divider(height: 1),

              const SizedBox(height: 12),

              // PICKUP LOCATION

              Row(
                children: [
                  const Icon(
                    Icons.circle,
                    size: 9,
                    color: Colors.green,
                  ),

                  const SizedBox(width: 9),

                  Expanded(
                    child: Text(
                      ride.pickup,
                      style: const TextStyle(
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Row(
                children: [
                  const Icon(
                    Icons.location_on,
                    size: 14,
                    color: _ridePurple,
                  ),

                  const SizedBox(width: 7),

                  Expanded(
                    child: Text(
                      ride.destination,
                      style: const TextStyle(
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              const Divider(height: 1),

              const SizedBox(height: 10),

              // DATE AND FARE

              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 14,
                    color: Colors.grey,
                  ),

                  const SizedBox(width: 6),

                  Expanded(
                    child: Text(
                      '${ride.date} · ${ride.time}',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 10,
                      ),
                    ),
                  ),

                  Text(
                    '₱${ride.fare.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: _ridePurple,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              const Align(
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View Ride Details',
                      style: TextStyle(
                        color: _ridePurple,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(width: 3),

                    Icon(
                      Icons.chevron_right,
                      color: _ridePurple,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// RIDE STATUS BADGE
// ==========================================

class _RideStatusBadge extends StatelessWidget {
  final String status;
  final Color color;

  const _RideStatusBadge({
    required this.status,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),

      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),

      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 10,
        ),
      ),
    );
  }
}

// ==========================================
// RIDE DETAIL ROW
// ==========================================

class _RideDetailRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _RideDetailRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: _ridePurple,
            size: 17,
          ),

          const SizedBox(width: 9),

          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 11,
              ),
            ),
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
