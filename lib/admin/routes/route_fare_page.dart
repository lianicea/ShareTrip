
import 'package:flutter/material.dart';

const Color routePurple = Color(0xFF6935DC);
const Color routeBackground = Color(0xFFF7F6FC);

// ==========================================
// ROUTE MODEL
// ==========================================

class ManagedRoute {
  final String id;

  String routeName;
  String pickup;
  String destination;
  double distanceKm;
  int estimatedMinutes;
  double fare;
  bool isActive;

  ManagedRoute({
    required this.id,
    required this.routeName,
    required this.pickup,
    required this.destination,
    required this.distanceKm,
    required this.estimatedMinutes,
    required this.fare,
    this.isActive = true,
  });
}

// ==========================================
// ROUTE MANAGEMENT PAGE
// ==========================================

class RouteFarePage extends StatefulWidget {
  const RouteFarePage({super.key});

  @override
  State<RouteFarePage> createState() => _RouteFarePageState();
}

class _RouteFarePageState extends State<RouteFarePage> {
  final TextEditingController _searchController =
      TextEditingController();

  String searchQuery = '';
  String selectedStatus = 'All';

  // DEMO ROUTES
  // Replace with database records later.

  final List<ManagedRoute> routes = [
    ManagedRoute(
      id: 'ROUTE-001',
      routeName: 'CMDI - Bay Public Market',
      pickup: 'CMDI Main Campus',
      destination: 'Bay Public Market',
      distanceKm: 2.5,
      estimatedMinutes: 10,
      fare: 45,
    ),

    ManagedRoute(
      id: 'ROUTE-002',
      routeName: 'CMDI - Bay Church',
      pickup: 'CMDI Main Campus',
      destination: 'Bay Church',
      distanceKm: 1.8,
      estimatedMinutes: 8,
      fare: 35,
    ),

    ManagedRoute(
      id: 'ROUTE-003',
      routeName: 'CMDI - Bay Terminal',
      pickup: 'CMDI Main Campus',
      destination: 'Bay Terminal',
      distanceKm: 2.0,
      estimatedMinutes: 9,
      fare: 40,
    ),

    ManagedRoute(
      id: 'ROUTE-004',
      routeName: 'CMDI - Los Baños Junction',
      pickup: 'CMDI Main Campus',
      destination: 'Los Baños Junction',
      distanceKm: 7.0,
      estimatedMinutes: 20,
      fare: 70,
    ),

    ManagedRoute(
      id: 'ROUTE-005',
      routeName: 'Bay Market - Bay Church',
      pickup: 'Bay Public Market',
      destination: 'Bay Church',
      distanceKm: 1.2,
      estimatedMinutes: 6,
      fare: 25,
      isActive: false,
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

  int get totalRoutes => routes.length;

  int get activeRoutes =>
      routes.where((r) => r.isActive).length;

  int get inactiveRoutes =>
      routes.where((r) => !r.isActive).length;

  // ==========================================
  // FILTER ROUTES
  // ==========================================

  List<ManagedRoute> get filteredRoutes {
    return routes.where((route) {
      final matchesStatus =
          selectedStatus == 'All' ||
          (selectedStatus == 'Active' && route.isActive) ||
          (selectedStatus == 'Inactive' && !route.isActive);

      final query = searchQuery.toLowerCase();

      final matchesSearch =
          route.routeName.toLowerCase().contains(query) ||
          route.pickup.toLowerCase().contains(query) ||
          route.destination.toLowerCase().contains(query) ||
          route.id.toLowerCase().contains(query);

      return matchesStatus && matchesSearch;
    }).toList();
  }

  // ==========================================
  // ADD / EDIT ROUTE
  // ==========================================

  Future<void> showRouteForm({ManagedRoute? route}) async {
    final result = await showDialog<ManagedRoute>(
      context: context,
      builder: (_) => RouteFormDialog(route: route),
    );

    if (result == null || !mounted) return;

    setState(() {
      if (route == null) {
        routes.insert(0, result);
      } else {
        final index = routes.indexWhere(
          (item) => item.id == route.id,
        );

        if (index != -1) {
          routes[index] = result;
        }
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          route == null
              ? 'New route added successfully.'
              : 'Route updated successfully.',
        ),
      ),
    );
  }

  // ==========================================
  // DELETE ROUTE
  // ==========================================

  Future<void> deleteRoute(ManagedRoute route) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Delete Route?',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Are you sure you want to delete ${route.routeName}?',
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
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      routes.removeWhere((r) => r.id == route.id);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Route deleted successfully.'),
      ),
    );
  }

  // ==========================================
  // TOGGLE ROUTE STATUS
  // ==========================================

  void toggleRouteStatus(ManagedRoute route, bool value) {
    setState(() {
      route.isActive = value;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          value
              ? 'Route activated successfully.'
              : 'Route deactivated successfully.',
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
      backgroundColor: routeBackground,

      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        title: const Text(
          'Route & Fare Management',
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
                  'Manage Routes & Fares',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  'Add, update, and manage available transportation routes.',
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
                    _RouteSummaryCard(
                      title: 'Total Routes',
                      value: totalRoutes.toString(),
                      icon: Icons.map_outlined,
                    ),
                    _RouteSummaryCard(
                      title: 'Active Routes',
                      value: activeRoutes.toString(),
                      icon: Icons.check_circle_outline,
                      color: Colors.green,
                    ),
                    _RouteSummaryCard(
                      title: 'Inactive Routes',
                      value: inactiveRoutes.toString(),
                      icon: Icons.pause_circle_outline,
                      color: Colors.orange,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // ADD ROUTE BUTTON

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () => showRouteForm(),

                    icon: const Icon(Icons.add),

                    label: const Text('Add New Route'),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: routePurple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                // SEARCH

                TextField(
                  controller: _searchController,

                  onChanged: (value) {
                    setState(() {
                      searchQuery = value;
                    });
                  },

                  decoration: InputDecoration(
                    hintText: 'Search route, pickup or destination...',

                    prefixIcon: const Icon(
                      Icons.search,
                      color: routePurple,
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
                        color: routePurple,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // STATUS FILTER

                const Text(
                  'Route Status',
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

                // ROUTE LIST HEADER

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Available Routes',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Text(
                      '${filteredRoutes.length} routes found',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 13),

                // ROUTE LIST

                if (filteredRoutes.isEmpty)
                  _emptyState()
                else
                  ...filteredRoutes.map(
                    (route) => Padding(
                      padding: const EdgeInsets.only(
                        bottom: 12,
                      ),

                      child: _RouteCard(
                        route: route,

                        onEdit: () {
                          showRouteForm(route: route);
                        },

                        onDelete: () {
                          deleteRoute(route);
                        },

                        onStatusChanged: (value) {
                          toggleRouteStatus(route, value);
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

  Widget _statusChip(String status) {
    final isSelected = selectedStatus == status;

    return ChoiceChip(
      label: Text(status),
      selected: isSelected,
      selectedColor: const Color(0xFFECE4FF),
      backgroundColor: Colors.white,

      labelStyle: TextStyle(
        color: isSelected ? routePurple : Colors.black54,
        fontWeight:
            isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 12,
      ),

      onSelected: (_) {
        setState(() {
          selectedStatus = status;
        });
      },
    );
  }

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
            Icons.map_outlined,
            size: 48,
            color: Colors.grey,
          ),
          SizedBox(height: 12),
          Text(
            'No routes found',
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
// ROUTE FORM DIALOG
// ==========================================

class RouteFormDialog extends StatefulWidget {
  final ManagedRoute? route;

  const RouteFormDialog({
    super.key,
    this.route,
  });

  @override
  State<RouteFormDialog> createState() => _RouteFormDialogState();
}

class _RouteFormDialogState extends State<RouteFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _pickupController;
  late TextEditingController _destinationController;
  late TextEditingController _distanceController;
  late TextEditingController _durationController;
  late TextEditingController _fareController;

  bool isActive = true;

  @override
  void initState() {
    super.initState();

    final route = widget.route;

    _nameController = TextEditingController(
      text: route?.routeName ?? '',
    );

    _pickupController = TextEditingController(
      text: route?.pickup ?? '',
    );

    _destinationController = TextEditingController(
      text: route?.destination ?? '',
    );

    _distanceController = TextEditingController(
      text: route?.distanceKm.toString() ?? '',
    );

    _durationController = TextEditingController(
      text: route?.estimatedMinutes.toString() ?? '',
    );

    _fareController = TextEditingController(
      text: route?.fare.toString() ?? '',
    );

    isActive = route?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _pickupController.dispose();
    _destinationController.dispose();
    _distanceController.dispose();
    _durationController.dispose();
    _fareController.dispose();
    super.dispose();
  }

  void saveRoute() {
    if (!_formKey.currentState!.validate()) return;

    final route = ManagedRoute(
      id: widget.route?.id ??
          'ROUTE-${DateTime.now().millisecondsSinceEpoch}',

      routeName: _nameController.text.trim(),
      pickup: _pickupController.text.trim(),
      destination: _destinationController.text.trim(),
      distanceKm: double.parse(_distanceController.text),
      estimatedMinutes: int.parse(_durationController.text),
      fare: double.parse(_fareController.text),
      isActive: isActive,
    );

    Navigator.pop(context, route);
  }

  Widget _textField({
    required String label,
    required String hint,
    required TextEditingController controller,
    IconData? icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 7),

        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,

          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: icon == null
                ? null
                : Icon(
                    icon,
                    color: routePurple,
                    size: 19,
                  ),

            filled: true,
            fillColor: routeBackground,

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
                color: routePurple,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.route != null;

    return AlertDialog(
      backgroundColor: Colors.white,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),

      title: Text(
        isEditing ? 'Edit Route' : 'Add New Route',
        style: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.bold,
        ),
      ),

      content: SizedBox(
        width: 420,

        child: SingleChildScrollView(
          child: Form(
            key: _formKey,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Enter the route information below.',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 20),

                _textField(
                  label: 'Route Name',
                  hint: 'Example: CMDI - Bay Market',
                  controller: _nameController,
                  icon: Icons.route,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Route name is required.';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 15),

                _textField(
                  label: 'Pickup Location',
                  hint: 'Enter pickup location',
                  controller: _pickupController,
                  icon: Icons.my_location,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Pickup location is required.';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 15),

                _textField(
                  label: 'Drop-off Location',
                  hint: 'Enter destination',
                  controller: _destinationController,
                  icon: Icons.location_on_outlined,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Destination is required.';
                    }

                    if (value.trim().toLowerCase() ==
                        _pickupController.text.trim().toLowerCase()) {
                      return 'Destination must differ from pickup.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 15),

                _textField(
                  label: 'Distance (km)',
                  hint: 'Example: 2.5',
                  controller: _distanceController,
                  icon: Icons.straighten,
                  keyboardType:
                      const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (value) {
                    final number =
                        double.tryParse(value ?? '');

                    if (number == null || number <= 0) {
                      return 'Enter a valid distance.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 15),

                _textField(
                  label: 'Estimated Travel Time (minutes)',
                  hint: 'Example: 15',
                  controller: _durationController,
                  icon: Icons.access_time,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    final number = int.tryParse(value ?? '');

                    if (number == null || number <= 0) {
                      return 'Enter valid minutes.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 15),

                _textField(
                  label: 'Fare Amount (₱)',
                  hint: 'Example: 45.00',
                  controller: _fareController,
                  icon: Icons.payments_outlined,
                  keyboardType:
                      const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (value) {
                    final number =
                        double.tryParse(value ?? '');

                    if (number == null || number < 0) {
                      return 'Enter a valid fare.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 14),

                SwitchListTile(
                  contentPadding: EdgeInsets.zero,

                  title: const Text(
                    'Route Availability',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  subtitle: Text(
                    isActive
                        ? 'Route is available to users.'
                        : 'Route is currently unavailable.',
                    style: const TextStyle(fontSize: 11),
                  ),

                  value: isActive,

                  activeThumbColor: routePurple,

                  onChanged: (value) {
                    setState(() {
                      isActive = value;
                    });
                  },
                ),
              ],
            ),
          ),
        ),
      ),

      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Cancel'),
        ),

        ElevatedButton.icon(
          onPressed: saveRoute,

          icon: Icon(
            isEditing ? Icons.save_outlined : Icons.add,
            size: 18,
          ),

          label: Text(
            isEditing ? 'Save Changes' : 'Add Route',
          ),

          style: ElevatedButton.styleFrom(
            backgroundColor: routePurple,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }
}

// ==========================================
// ROUTE SUMMARY CARD
// ==========================================

class _RouteSummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _RouteSummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    this.color = routePurple,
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
// ROUTE CARD
// ==========================================

class _RouteCard extends StatelessWidget {
  final ManagedRoute route;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool> onStatusChanged;

  const _RouteCard({
    required this.route,
    required this.onEdit,
    required this.onDelete,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    final color = route.isActive
        ? Colors.green
        : Colors.orange;

    return Container(
      padding: const EdgeInsets.all(14),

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
          // ROUTE TITLE

          Row(
            children: [
              Container(
                width: 38,
                height: 38,

                decoration: BoxDecoration(
                  color: const Color(0xFFF0EAFF),
                  borderRadius: BorderRadius.circular(10),
                ),

                child: const Icon(
                  Icons.alt_route,
                  color: routePurple,
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      route.routeName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      route.id,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),

                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Text(
                  route.isActive ? 'Active' : 'Inactive',
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          // PICKUP LOCATION

          Row(
            children: [
              const Icon(
                Icons.circle,
                color: Colors.green,
                size: 10,
              ),

              const SizedBox(width: 9),

              Expanded(
                child: Text(
                  route.pickup,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),

          const SizedBox(height: 9),

          Row(
            children: [
              const Icon(
                Icons.location_on,
                color: routePurple,
                size: 15,
              ),

              const SizedBox(width: 7),

              Expanded(
                child: Text(
                  route.destination,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),

          const SizedBox(height: 13),

          const Divider(height: 1),

          const SizedBox(height: 12),

          // DISTANCE / TIME / FARE

          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              _InfoText(
                icon: Icons.straighten,
                text: '${route.distanceKm} km',
              ),

              _InfoText(
                icon: Icons.access_time,
                text: '${route.estimatedMinutes} min',
              ),

              _InfoText(
                icon: Icons.payments_outlined,
                text: '₱${route.fare.toStringAsFixed(2)}',
                color: routePurple,
              ),
            ],
          ),

          const SizedBox(height: 12),

          const Divider(height: 1),

          // ACTIONS

          Row(
            children: [
              const Expanded(
                child: Text(
                  'Route Availability',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
              ),

              Switch(
                value: route.isActive,
                activeThumbColor: routePurple,
                onChanged: onStatusChanged,
                ),

              IconButton(
                tooltip: 'Edit Route',
                onPressed: onEdit,
                icon: const Icon(
                  Icons.edit_outlined,
                  color: routePurple,
                  size: 20,
                ),
              ),

              IconButton(
                tooltip: 'Delete Route',
                onPressed: onDelete,
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                  size: 20,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ==========================================
// ROUTE INFORMATION TEXT
// ==========================================

class _InfoText extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _InfoText({
    required this.icon,
    required this.text,
    this.color = Colors.grey,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 15,
          color: color,
        ),

        const SizedBox(width: 5),

        Text(
          text,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: color == Colors.grey
                ? Colors.black54
                : color,
          ),
        ),
      ],
    );
  }
}
