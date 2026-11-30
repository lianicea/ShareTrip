
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const Color verificationPurple = Color(0xFF6935DC);
const Color verificationBackground = Color(0xFFF7F6FC);

// ==========================================
// DRIVER APPLICATION MODEL
// ==========================================

class DriverApplication {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String licenseNumber;
  final String licenseExpiry;
  final String vehicleType;
  final String vehicleModel;
  final String plateNumber;
  final String submittedDate;
  final String documentType;
  final String documentName;
  final String storagePath;
  final String mimeType;

  String status;
  String reviewNote;

  DriverApplication({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.licenseNumber,
    required this.licenseExpiry,
    required this.vehicleType,
    required this.vehicleModel,
    required this.plateNumber,
    required this.submittedDate,
    required this.documentType,
    required this.documentName,
    required this.storagePath,
    required this.mimeType,
    this.status = 'Pending',
    this.reviewNote = '',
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
// DRIVER VERIFICATION PAGE
// ==========================================

class DriverVerificationPage extends StatefulWidget {
  const DriverVerificationPage({super.key});

  @override
  State<DriverVerificationPage> createState() =>
      _DriverVerificationPageState();
}

class _DriverVerificationPageState
    extends State<DriverVerificationPage> {

  final TextEditingController _searchController =
      TextEditingController();

  String selectedStatus = 'All';
  String searchQuery = '';

  // ==========================================
  final List<DriverApplication> applications = [];
  bool _loading = true;
  String? _loadError;

  @override
  void initState() { super.initState(); _loadApplications(); }

  Future<void> _loadApplications() async {
    try {
      final db = Supabase.instance.client;
      final docs = await db.from('driver_documents').select('id,driver_id,document_type,storage_path,original_filename,mime_type,status,review_notes,submitted_at');
      final ids = docs.map((d) => d['driver_id'] as String).toSet().toList();
      final profiles = ids.isEmpty ? <dynamic>[] : await db.from('profiles').select('id,full_name,email,details').inFilter('id', ids);
      final vehicles = ids.isEmpty ? <dynamic>[] : await db.from('vehicles').select('driver_id,vehicle_type,make,model,plate_number').inFilter('driver_id', ids);
      final pm = {for (final profile in profiles) profile['id']: profile};
      final vm = {for (final vehicle in vehicles) vehicle['driver_id']: vehicle};
      final loaded = <DriverApplication>[];
      for (final doc in docs) {
        final profile = pm[doc['driver_id']]; final vehicle = vm[doc['driver_id']];
        final details = (profile?['details'] as Map?)?.cast<String,dynamic>() ?? {};
        final raw = '${doc['status']}'.toLowerCase(); final status = raw == 'approved' ? 'Approved' : raw == 'rejected' ? 'Rejected' : 'Pending';
        final dt = DateTime.tryParse('${doc['submitted_at']}')?.toLocal();
        loaded.add(DriverApplication(id: '${doc['id']}', name: '${profile?['full_name'] ?? 'Driver'}', email: '${profile?['email'] ?? ''}', phone: '${details['phone'] ?? ''}', licenseNumber: '', licenseExpiry: '', vehicleType: '${vehicle?['vehicle_type'] ?? doc['document_type']}', vehicleModel: '${vehicle?['make'] ?? ''} ${vehicle?['model'] ?? ''}'.trim(), plateNumber: '${vehicle?['plate_number'] ?? ''}', submittedDate: dt?.toString().split(' ').first ?? '', documentType: '${doc['document_type'] ?? 'Document'}', documentName: '${doc['original_filename'] ?? 'Uploaded document'}', storagePath: '${doc['storage_path'] ?? ''}', mimeType: '${doc['mime_type'] ?? ''}', status: status, reviewNote: '${doc['review_notes'] ?? ''}'));
      }
      if (!mounted) return; setState(() { applications..clear()..addAll(loaded); _loading = false; _loadError = null; });
    } catch (e) { if (!mounted) return; setState(() { _loading = false; _loadError = e.toString(); }); }
  }

  Future<void> previewDocument(DriverApplication driver) async {
    final path = driver.storagePath.trim();
    if (path.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This document has no Storage path.')),
      );
      return;
    }

    try {
      // The bucket is private. Generate a short-lived URL only after the
      // authenticated admin requests a preview.
      final signedUrl = await Supabase.instance.client.storage
          .from('driver-documents')
          .createSignedUrl(path, 600);
      if (!mounted) return;

      final mime = driver.mimeType.toLowerCase();
      final name = driver.documentName.toLowerCase();
      final isImage = mime.startsWith('image/') ||
          name.endsWith('.png') || name.endsWith('.jpg') ||
          name.endsWith('.jpeg') || name.endsWith('.webp');
      final isPdf = mime == 'application/pdf' || name.endsWith('.pdf');

      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(driver.documentName, maxLines: 2, overflow: TextOverflow.ellipsis),
          content: SizedBox(
            width: 560,
            child: isImage
                ? InteractiveViewer(
                    child: Image.network(
                      signedUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text('Unable to load this image. Check the Storage path and bucket policy.'),
                      ),
                    ),
                  )
                : SelectableText(
                    isPdf
                        ? 'A secure PDF preview link was generated. Copy the temporary link below and open it in a new browser tab. It expires in 10 minutes.\n\n$signedUrl'
                        : 'Preview is not available for this file type ($mime). You can copy the temporary signed link below.\n\n$signedUrl',
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: signedUrl));
                if (dialogContext.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Temporary document link copied.')),
                  );
                }
              },
              child: const Text('Copy secure link'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not generate document preview: $e')),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ==========================================
  // SUMMARY COUNTS
  // ==========================================

  int get totalApplications => applications.length;

  int get pendingCount => applications
      .where((item) => item.status == 'Pending')
      .length;

  int get approvedCount => applications
      .where((item) => item.status == 'Approved')
      .length;

  int get rejectedCount => applications
      .where((item) => item.status == 'Rejected')
      .length;

  // ==========================================
  // FILTER APPLICATIONS
  // ==========================================

  List<DriverApplication> get filteredApplications {
    return applications.where((driver) {
      final matchesStatus =
          selectedStatus == 'All' ||
          driver.status == selectedStatus;

      final query = searchQuery.toLowerCase();

      final matchesSearch =
          driver.name.toLowerCase().contains(query) ||
          driver.email.toLowerCase().contains(query) ||
          driver.id.toLowerCase().contains(query) ||
          driver.plateNumber.toLowerCase().contains(query);

      return matchesStatus && matchesSearch;
    }).toList();
  }

  // ==========================================
  // APPROVE OR REJECT APPLICATION
  // ==========================================

  Future<void> reviewApplication(
    DriverApplication driver, {
    required bool approve,
  }) async {
    final reasonController = TextEditingController();

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),

          title: Text(
            approve ? 'Approve Driver?' : 'Reject Application?',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                approve
                    ? 'Are you sure you want to approve ${driver.name}?'
                    : 'Are you sure you want to reject ${driver.name}?'
                        ' You may provide a reason below.',
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.5,
                ),
              ),

              if (!approve) ...[
                const SizedBox(height: 15),

                TextField(
                  controller: reasonController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Enter rejection reason...',
                    filled: true,
                    fillColor: verificationBackground,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ],
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  approve ? 'approve' : 'reject',
                );
              },

              style: ElevatedButton.styleFrom(
                backgroundColor:
                    approve ? Colors.green : Colors.red,
                foregroundColor: Colors.white,
              ),

              child: Text(
                approve ? 'Approve' : 'Reject',
              ),
            ),
          ],
        );
      },
    );

    final reason = reasonController.text.trim();
    reasonController.dispose();

    if (result == null || !mounted) return;

    final nextStatus = result == 'approve' ? 'approved' : 'rejected';
    final note = result == 'approve' ? null : (reason.isEmpty ? 'No reason provided.' : reason);
    try {
      await Supabase.instance.client.from('driver_documents').update({'status': nextStatus, 'review_notes': note, 'reviewed_at': DateTime.now().toUtc().toIso8601String(), 'reviewed_by': Supabase.instance.client.auth.currentUser?.id}).eq('id', driver.id);
      if (!mounted) return; setState(() { driver.status = result == 'approve' ? 'Approved' : 'Rejected'; driver.reviewNote = note ?? ''; });
    } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Review update failed: $e'))); return; }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result == 'approve'
              ? '${driver.name} has been approved.'
              : '${driver.name} application was rejected.',
        ),

        backgroundColor:
            result == 'approve' ? Colors.green : Colors.red,
      ),
    );
  }

  // ==========================================
  // DRIVER DETAILS
  // ==========================================

  void showDriverDetails(DriverApplication driver) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),

          title: const Text(
            'Driver Application Details',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),

          content: SizedBox(
            width: 420,

            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // DRIVER PROFILE

                  Center(
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 35,
                          backgroundColor:
                              const Color(0xFFF0EAFF),
                          child: Text(
                            driver.initials,
                            style: const TextStyle(
                              color: verificationPurple,
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          driver.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          driver.id,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),

                        const SizedBox(height: 10),

                        _VerificationStatus(status: driver.status),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Divider(),

                  // PERSONAL INFORMATION

                  const Text(
                    'Personal Information',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 10),

                  _DetailRow(
                    label: 'Email',
                    value: driver.email,
                  ),

                  _DetailRow(
                    label: 'Phone',
                    value: driver.phone,
                  ),

                  _DetailRow(
                    label: 'Date Submitted',
                    value: driver.submittedDate,
                  ),

                  const SizedBox(height: 15),

                  const Divider(),

                  // DOCUMENT INFORMATION

                  const Text(
                    'Document Information',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),

                  const SizedBox(height: 10),

                  _DetailRow(label: 'Document Type', value: driver.documentType),
                  _DetailRow(label: 'Uploaded File', value: driver.documentName),

                  const SizedBox(height: 15),

                  const Divider(),

                  // VEHICLE INFORMATION

                  const Text(
                    'Vehicle Information',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 10),

                  _DetailRow(
                    label: 'Vehicle Type',
                    value: driver.vehicleType,
                  ),

                  _DetailRow(
                    label: 'Vehicle Model',
                    value: driver.vehicleModel,
                  ),

                  _DetailRow(
                    label: 'Plate Number',
                    value: driver.plateNumber,
                  ),

                  const SizedBox(height: 15),

                  const Divider(),

                  // DOCUMENT PLACEHOLDERS

                  const Text(
                    'Submitted Documents',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: verificationBackground, borderRadius: BorderRadius.circular(10)),
                    child: Row(children: [
                      const Icon(Icons.insert_drive_file_outlined, color: verificationPurple),
                      const SizedBox(width: 10),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(driver.documentType, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                        Text(driver.documentName, style: const TextStyle(color: Colors.grey, fontSize: 11), overflow: TextOverflow.ellipsis),
                      ])),
                      IconButton(
                        tooltip: 'Preview document',
                        icon: const Icon(Icons.visibility_outlined, color: verificationPurple),
                        onPressed: () => previewDocument(driver),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 6),
                  const Text('Preview uses a temporary signed URL from the private driver-documents bucket.', style: TextStyle(color: Colors.grey, fontSize: 10)),

                  if (driver.status == 'Rejected' &&
                      driver.reviewNote.isNotEmpty) ...[
                    const SizedBox(height: 15),
                    const Divider(),

                    const Text(
                      'Rejection Reason',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      driver.reviewNote,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.red,
                      ),
                    ),
                  ],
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

            if (driver.status == 'Pending') ...[
              OutlinedButton(
                onPressed: () {
                  Navigator.pop(dialogContext);

                  reviewApplication(
                    driver,
                    approve: false,
                  );
                },

                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                ),

                child: const Text('Reject'),
              ),

              ElevatedButton(
                onPressed: () {
                  Navigator.pop(dialogContext);

                  reviewApplication(
                    driver,
                    approve: true,
                  );
                },

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),

                child: const Text('Approve'),
              ),
            ],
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
      backgroundColor: verificationBackground,

      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,

        title: const Text(
          'Driver Verification',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),

        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 1050,
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_loading) const LinearProgressIndicator(),
                if (_loadError != null) Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text('Database error: ${_loadError}', style: const TextStyle(color: Colors.red))),
                const Text(
                  'Driver Applications',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  'Review driver information and verification status.',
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
                    _SummaryCard(
                      title: 'Total Applications',
                      value: totalApplications.toString(),
                      icon: Icons.people_outline,
                      width: 180,
                    ),

                    _SummaryCard(
                      title: 'Pending',
                      value: pendingCount.toString(),
                      icon: Icons.pending_actions,
                      width: 180,
                      color: Colors.orange,
                    ),

                    _SummaryCard(
                      title: 'Approved',
                      value: approvedCount.toString(),
                      icon: Icons.verified_user_outlined,
                      width: 180,
                      color: Colors.green,
                    ),

                    _SummaryCard(
                      title: 'Rejected',
                      value: rejectedCount.toString(),
                      icon: Icons.cancel_outlined,
                      width: 180,
                      color: Colors.red,
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // SEARCH

                TextField(
                  controller: _searchController,

                  onChanged: (value) {
                    setState(() {
                      searchQuery = value;
                    });
                  },

                  decoration: InputDecoration(
                    hintText: 'Search driver name, email, ID or plate...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: verificationPurple,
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
                        color: verificationPurple,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                // STATUS FILTER

                const Text(
                  'Application Status',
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
                    _statusChip('Pending'),
                    _statusChip('Approved'),
                    _statusChip('Rejected'),
                  ],
                ),

                const SizedBox(height: 22),

                // APPLICATION LIST HEADER

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Driver Applications',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Text(
                      '${filteredApplications.length} applications',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 13),

                // APPLICATION LIST

                if (filteredApplications.isEmpty)
                  _emptyState()
                else
                  ...filteredApplications.map(
                    (driver) => Padding(
                      padding: const EdgeInsets.only(
                        bottom: 11,
                      ),
                      child: _DriverCard(
                        driver: driver,
                        onTap: () {
                          showDriverDetails(driver);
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
    final selected = selectedStatus == status;

    return ChoiceChip(
      label: Text(status),
      selected: selected,

      selectedColor: const Color(0xFFECE4FF),
      backgroundColor: Colors.white,

      labelStyle: TextStyle(
        color: selected
            ? verificationPurple
            : Colors.black54,
        fontWeight: selected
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
            Icons.verified_user_outlined,
            size: 48,
            color: Colors.grey,
          ),

          SizedBox(height: 12),

          Text(
            'No applications found',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),

          SizedBox(height: 5),

          Text(
            'Try another search or status filter.',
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
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.width,
    this.color = verificationPurple,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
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
                    color: Colors.grey,
                    fontSize: 10,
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
// DRIVER APPLICATION CARD
// ==========================================

class _DriverCard extends StatelessWidget {
  final DriverApplication driver;
  final VoidCallback onTap;

  const _DriverCard({
    required this.driver,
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
              Row(
                children: [
                  CircleAvatar(
                    radius: 23,
                    backgroundColor: const Color(0xFFF0EAFF),

                    child: Text(
                      driver.initials,
                      style: const TextStyle(
                        color: verificationPurple,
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
                          driver.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),

                        const SizedBox(height: 3),

                        Text(
                          '${driver.id} · ${driver.email}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 5),

                  _VerificationStatus(
                    status: driver.status,
                  ),
                ],
              ),

              const SizedBox(height: 13),

              const Divider(height: 1),

              const SizedBox(height: 10),

              Row(
                children: [
                  const Icon(
                    Icons.directions_car_outlined,
                    size: 17,
                    color: Colors.grey,
                  ),

                  const SizedBox(width: 7),

                  Expanded(
                    child: Text(
                      '${driver.vehicleModel} · ${driver.plateNumber}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 7),

              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 15,
                    color: Colors.grey,
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: Text(
                      'Submitted: ${driver.submittedDate}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                    ),
                  ),

                  const Text(
                    'View Details',
                    style: TextStyle(
                      color: verificationPurple,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: verificationPurple,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// STATUS BADGE
// ==========================================

class _VerificationStatus extends StatelessWidget {
  final String status;

  const _VerificationStatus({
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    Color color;

    switch (status) {
      case 'Approved':
        color = Colors.green;
        break;

      case 'Rejected':
        color = Colors.red;
        break;

      default:
        color = Colors.orange;
    }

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
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}

// ==========================================
// DOCUMENT PLACEHOLDER
// ==========================================

class _DocumentPlaceholder extends StatelessWidget {
  final IconData icon;
  final String title;

  const _DocumentPlaceholder({
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),

      decoration: BoxDecoration(
        color: verificationBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFECEAF2),
        ),
      ),

      child: Row(
        children: [
          Icon(
            icon,
            color: verificationPurple,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 3),

                const Text(
                  'Document submitted',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),

          const Icon(
            Icons.insert_drive_file_outlined,
            color: Colors.grey,
            size: 19,
          ),
        ],
      ),
    );
  }
}

// ==========================================
// DETAIL ROW
// ==========================================

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
