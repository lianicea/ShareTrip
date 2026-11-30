
import 'package:flutter/material.dart';

const Color reportPurple = Color(0xFF6935DC);
const Color reportBackground = Color(0xFFF7F6FC);

// ==========================================
// REPORT MODEL
// ==========================================

class AdminReport {
  final String id;
  final String category;
  final String title;
  final String description;
  final String reporterName;
  final String? reportedUserName;
  final String date;
  final String location;
  final String relatedRide;
  final String evidenceDescription;

  // Used for Reported Chats
  final String reportedMessage;

  // Used for Lost & Found
  final String itemType;

  String status;
  String resolutionNote;

  AdminReport({
    required this.id,
    required this.category,
    required this.title,
    required this.description,
    required this.reporterName,
    required this.date,
    required this.location,
    this.reportedUserName,
    this.relatedRide = 'N/A',
    this.evidenceDescription = 'No evidence attached.',
    this.reportedMessage = '',
    this.itemType = '',
    this.status = 'Open',
    this.resolutionNote = '',
  });
}

// ==========================================
// COMPLAINTS & SAFETY REPORTS PAGE
// ==========================================

class ComplaintsSafetyReportsPage extends StatefulWidget {
  const ComplaintsSafetyReportsPage({super.key});

  @override
  State<ComplaintsSafetyReportsPage> createState() =>
      _ComplaintsSafetyReportsPageState();
}

class _ComplaintsSafetyReportsPageState
    extends State<ComplaintsSafetyReportsPage> {

  final TextEditingController _searchController =
      TextEditingController();

  String selectedCategory = 'All Reports';
  String selectedStatus = 'All';
  String searchQuery = '';

  // ==========================================
  // DEMO REPORT RECORDS
  // ==========================================

  final List<AdminReport> reports = [
    AdminReport(
      id: 'REPORT-001',
      category: 'Safety Reports',
      title: 'Unsafe Driving',
      description:
          'The driver was driving too fast during the trip. '
          'The student felt uncomfortable and unsafe.',
      reporterName: 'Juan Dela Cruz',
      reportedUserName: 'Mark Santos',
      date: 'November 18, 2026',
      location: 'CMDI Main Campus to Bay Public Market',
      relatedRide: 'RIDE-001',
      evidenceDescription: 'No evidence attached.',
      status: 'Open',
    ),

    AdminReport(
      id: 'REPORT-002',
      category: 'User Complaints',
      title: 'Driver Arrived Late',
      description:
          'The driver arrived later than the agreed pickup time.',
      reporterName: 'Maria Reyes',
      reportedUserName: 'Carlo Mendoza',
      date: 'November 17, 2026',
      location: 'Bay Public Market',
      relatedRide: 'RIDE-002',
      status: 'Under Review',
    ),

    AdminReport(
      id: 'REPORT-003',
      category: 'Reported Chats',
      title: 'Inappropriate Message',
      description:
          'A user reported a message received through the in-app chat.',
      reporterName: 'Ana Santos',
      reportedUserName: 'James Garcia',
      date: 'November 16, 2026',
      location: 'In-App Chat',
      relatedRide: 'RIDE-003',
      reportedMessage:
          'This is a sample reported message for moderation.',
      evidenceDescription: 'Reported message available for review.',
      status: 'Open',
    ),

    AdminReport(
      id: 'REPORT-004',
      category: 'Lost & Found',
      title: 'Lost Student Wallet',
      description:
          'A student reported a missing wallet after completing a ride.',
      reporterName: 'Peter Cruz',
      reportedUserName: 'Mark Santos',
      date: 'November 15, 2026',
      location: 'CMDI Main Campus',
      relatedRide: 'RIDE-004',
      itemType: 'Lost Item',
      evidenceDescription: 'Black wallet with student ID.',
      status: 'Open',
    ),

    AdminReport(
      id: 'REPORT-005',
      category: 'Safety Reports',
      title: 'Harassment Complaint',
      description:
          'A student reported inappropriate behavior during a ride.',
      reporterName: 'Sofia Garcia',
      reportedUserName: 'Carlo Mendoza',
      date: 'November 14, 2026',
      location: 'Bay, Laguna',
      relatedRide: 'RIDE-005',
      status: 'Under Review',
    ),

    AdminReport(
      id: 'REPORT-006',
      category: 'User Complaints',
      title: 'Incorrect Fare Charged',
      description:
          'The student reported that the fare collected was '
          'different from the agreed amount.',
      reporterName: 'Daniel Reyes',
      reportedUserName: 'James Garcia',
      date: 'November 13, 2026',
      location: 'Bay Public Market',
      relatedRide: 'RIDE-006',
      status: 'Resolved',
      resolutionNote: 'Fare concern reviewed and resolved.',
    ),

    AdminReport(
      id: 'REPORT-007',
      category: 'Lost & Found',
      title: 'Found School ID',
      description:
          'A driver reported finding a school ID inside the vehicle.',
      reporterName: 'Mark Santos',
      date: 'November 12, 2026',
      location: 'CMDI Main Campus',
      relatedRide: 'RIDE-007',
      itemType: 'Found Item',
      evidenceDescription: 'School ID reported by the driver.',
      status: 'Open',
    ),

    AdminReport(
      id: 'REPORT-008',
      category: 'Reported Chats',
      title: 'Offensive Chat Message',
      description:
          'A message was reported for inappropriate language.',
      reporterName: 'Maria Reyes',
      reportedUserName: 'Peter Cruz',
      date: 'November 11, 2026',
      location: 'In-App Chat',
      relatedRide: 'RIDE-008',
      reportedMessage:
          'Sample message flagged by the reporting user.',
      status: 'Resolved',
      resolutionNote: 'Reported message reviewed by Admin.',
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

  int get totalReports => reports.length;

  int get openReports =>
      reports.where((r) => r.status == 'Open').length;

  int get underReviewReports =>
      reports.where((r) => r.status == 'Under Review').length;

  int get resolvedReports =>
      reports.where((r) => r.status == 'Resolved').length;

  // ==========================================
  // FILTER REPORTS
  // ==========================================

  List<AdminReport> get filteredReports {
    return reports.where((report) {
      final matchesCategory =
          selectedCategory == 'All Reports' ||
          report.category == selectedCategory;

      final matchesStatus =
          selectedStatus == 'All' ||
          report.status == selectedStatus;

      final query = searchQuery.toLowerCase();

      final matchesSearch =
          report.id.toLowerCase().contains(query) ||
          report.title.toLowerCase().contains(query) ||
          report.reporterName.toLowerCase().contains(query) ||
          (report.reportedUserName ?? '')
              .toLowerCase()
              .contains(query) ||
          report.description.toLowerCase().contains(query) ||
          report.location.toLowerCase().contains(query);

      return matchesCategory &&
          matchesStatus &&
          matchesSearch;
    }).toList();
  }

  // ==========================================
  // STATUS COLOR
  // ==========================================

  Color getStatusColor(String status) {
    switch (status) {
      case 'Open':
        return Colors.red;
      case 'Under Review':
        return Colors.orange;
      case 'Resolved':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  // ==========================================
  // CATEGORY ICON
  // ==========================================

  IconData getCategoryIcon(String category) {
    switch (category) {
      case 'User Complaints':
        return Icons.feedback_outlined;
      case 'Reported Chats':
        return Icons.chat_bubble_outline;
      case 'Safety Reports':
        return Icons.shield_outlined;
      case 'Lost & Found':
        return Icons.inventory_2_outlined;
      default:
        return Icons.description_outlined;
    }
  }

  // ==========================================
  // UPDATE REPORT STATUS
  // ==========================================

  Future<void> updateReportStatus(
    AdminReport report,
    String newStatus,
  ) async {
    final noteController = TextEditingController(
      text: newStatus == 'Resolved'
          ? report.resolutionNote
          : '',
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),

          title: Text(
            newStatus == 'Resolved'
                ? 'Resolve Report?'
                : newStatus == 'Under Review'
                    ? 'Review Report?'
                    : 'Reopen Report?',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Update ${report.id} status to $newStatus?',
                style: const TextStyle(fontSize: 13),
              ),

              if (newStatus == 'Resolved') ...[
                const SizedBox(height: 15),

                const Text(
                  'Resolution Notes',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 8),

                TextField(
                  controller: noteController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Enter how the report was resolved...',
                    filled: true,
                    fillColor: reportBackground,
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
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () {
                if (newStatus == 'Resolved' &&
                    noteController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(dialogContext)
                      .showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Please provide resolution notes.',
                      ),
                    ),
                  );
                  return;
                }

                Navigator.pop(dialogContext, true);
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: reportPurple,
                foregroundColor: Colors.white,
              ),

              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );

    final resolutionNote = noteController.text.trim();
    noteController.dispose();

    if (confirmed != true || !mounted) return;

    setState(() {
      report.status = newStatus;

      if (newStatus == 'Resolved') {
        report.resolutionNote = resolutionNote;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${report.id} updated to $newStatus.',
        ),
      ),
    );
  }

  // ==========================================
  // REPORT DETAILS
  // ==========================================

  void showReportDetails(AdminReport report) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),

          title: const Text(
            'Report Details',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          content: SizedBox(
            width: 430,

            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // REPORT HEADER

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        report.id,
                        style: const TextStyle(
                          color: reportPurple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      _ReportStatusBadge(
                        status: report.status,
                        color: getStatusColor(report.status),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  Text(
                    report.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 7),

                  Text(
                    report.category,
                    style: const TextStyle(
                      color: reportPurple,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const Divider(height: 25),

                  // REPORTER INFORMATION

                  const Text(
                    'Reporter Information',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 10),

                  _ReportDetailRow(
                    label: 'Reported By',
                    value: report.reporterName,
                  ),

                  _ReportDetailRow(
                    label: 'Reported User',
                    value: report.reportedUserName ?? 'N/A',
                  ),

                  _ReportDetailRow(
                    label: 'Date Submitted',
                    value: report.date,
                  ),

                  const SizedBox(height: 12),

                  const Divider(),

                  // DESCRIPTION

                  const Text(
                    'Report Description',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: reportBackground,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      report.description,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ),

                  // REPORTED CHAT MESSAGE

                  if (report.category == 'Reported Chats') ...[
                    const SizedBox(height: 15),

                    const Text(
                      'Reported Message',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),

                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF1F1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: const Color(0xFFF4CCCC),
                        ),
                      ),

                      child: Text(
                        report.reportedMessage.isEmpty
                            ? 'No reported message attached.'
                            : '"${report.reportedMessage}"',
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ),

                    const SizedBox(height: 6),

                    const Text(
                      'Only the specifically reported message is shown in this demo.',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 10,
                      ),
                    ),
                  ],

                  // LOST AND FOUND DETAILS

                  if (report.category == 'Lost & Found') ...[
                    const SizedBox(height: 15),

                    const Text(
                      'Item Information',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 8),

                    _ReportDetailRow(
                      label: 'Report Type',
                      value: report.itemType,
                    ),
                  ],

                  const SizedBox(height: 15),

                  const Divider(),

                  // LOCATION AND RIDE

                  const Text(
                    'Additional Information',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 10),

                  _ReportDetailRow(
                    label: 'Location',
                    value: report.location,
                  ),

                  _ReportDetailRow(
                    label: 'Related Ride',
                    value: report.relatedRide,
                  ),

                  _ReportDetailRow(
                    label: 'Evidence',
                    value: report.evidenceDescription,
                  ),

                  // RESOLUTION NOTES

                  if (report.status == 'Resolved') ...[
                    const SizedBox(height: 15),

                    const Divider(),

                    const Text(
                      'Resolution Notes',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Colors.green,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      report.resolutionNote,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.5,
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

            if (report.status == 'Open')
              OutlinedButton(
                onPressed: () {
                  Navigator.pop(dialogContext);

                  updateReportStatus(
                    report,
                    'Under Review',
                  );
                },

                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.orange,
                ),

                child: const Text('Under Review'),
              ),

            if (report.status == 'Under Review' ||
                report.status == 'Open')
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(dialogContext);

                  updateReportStatus(
                    report,
                    'Resolved',
                  );
                },

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),

                child: const Text('Resolve'),
              ),

            if (report.status == 'Resolved')
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(dialogContext);

                  updateReportStatus(
                    report,
                    'Open',
                  );
                },

                style: ElevatedButton.styleFrom(
                  backgroundColor: reportPurple,
                  foregroundColor: Colors.white,
                ),

                child: const Text('Reopen'),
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
      backgroundColor: reportBackground,

      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,

        title: const Text(
          'Complaints & Safety Reports',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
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
                  'Manage Reports',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  'Review user complaints, reported chats, safety incidents, and lost items.',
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
                    _ReportSummaryCard(
                      title: 'Total Reports',
                      value: totalReports.toString(),
                      icon: Icons.folder_open_outlined,
                      color: reportPurple,
                    ),

                    _ReportSummaryCard(
                      title: 'Open Reports',
                      value: openReports.toString(),
                      icon: Icons.error_outline,
                      color: Colors.red,
                    ),

                    _ReportSummaryCard(
                      title: 'Under Review',
                      value: underReviewReports.toString(),
                      icon: Icons.pending_actions,
                      color: Colors.orange,
                    ),

                    _ReportSummaryCard(
                      title: 'Resolved',
                      value: resolvedReports.toString(),
                      icon: Icons.check_circle_outline,
                      color: Colors.green,
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // SEARCH FIELD

                TextField(
                  controller: _searchController,

                  onChanged: (value) {
                    setState(() {
                      searchQuery = value;
                    });
                  },

                  decoration: InputDecoration(
                    hintText:
                        'Search report ID, title, reporter or user...',

                    prefixIcon: const Icon(
                      Icons.search,
                      color: reportPurple,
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
                        color: reportPurple,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                // CATEGORY FILTER

                const Text(
                  'Report Category',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _categoryChip('All Reports'),
                    _categoryChip('User Complaints'),
                    _categoryChip('Reported Chats'),
                    _categoryChip('Safety Reports'),
                    _categoryChip('Lost & Found'),
                  ],
                ),

                const SizedBox(height: 20),

                // STATUS FILTER

                const Text(
                  'Report Status',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Wrap(
                  spacing: 8,
                  children: [
                    _statusChip('All'),
                    _statusChip('Open'),
                    _statusChip('Under Review'),
                    _statusChip('Resolved'),
                  ],
                ),

                const SizedBox(height: 22),

                // REPORT LIST HEADER

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Submitted Reports',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Text(
                      '${filteredReports.length} reports found',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 13),

                // REPORT LIST

                if (filteredReports.isEmpty)
                  _emptyState()
                else
                  ...filteredReports.map(
                    (report) => Padding(
                      padding: const EdgeInsets.only(
                        bottom: 11,
                      ),

                      child: _ReportCard(
                        report: report,
                        categoryIcon:
                            getCategoryIcon(report.category),
                        statusColor:
                            getStatusColor(report.status),
                        onTap: () {
                          showReportDetails(report);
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
  // CATEGORY FILTER CHIP
  // ==========================================

  Widget _categoryChip(String category) {
    final selected = selectedCategory == category;

    return ChoiceChip(
      label: Text(category),
      selected: selected,

      selectedColor: const Color(0xFFECE4FF),
      backgroundColor: Colors.white,

      labelStyle: TextStyle(
        color: selected ? reportPurple : Colors.black54,
        fontSize: 11,
        fontWeight:
            selected ? FontWeight.bold : FontWeight.normal,
      ),

      onSelected: (_) {
        setState(() {
          selectedCategory = category;
        });
      },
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
        color: selected ? reportPurple : Colors.black54,
        fontSize: 11,
        fontWeight:
            selected ? FontWeight.bold : FontWeight.normal,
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
            Icons.inbox_outlined,
            size: 48,
            color: Colors.grey,
          ),

          SizedBox(height: 12),

          Text(
            'No reports found',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),

          SizedBox(height: 5),

          Text(
            'Try changing your search or filters.',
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

class _ReportSummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _ReportSummaryCard({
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
// REPORT CARD
// ==========================================

class _ReportCard extends StatelessWidget {
  final AdminReport report;
  final IconData categoryIcon;
  final Color statusColor;
  final VoidCallback onTap;

  const _ReportCard({
    required this.report,
    required this.categoryIcon,
    required this.statusColor,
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
              // HEADER

              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,

                    decoration: BoxDecoration(
                      color: const Color(0xFFF0EAFF),
                      borderRadius: BorderRadius.circular(10),
                    ),

                    child: Icon(
                      categoryIcon,
                      color: reportPurple,
                      size: 21,
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          report.id,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: reportPurple,
                          ),
                        ),

                        const SizedBox(height: 3),

                        Text(
                          report.category,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),

                  _ReportStatusBadge(
                    status: report.status,
                    color: statusColor,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // TITLE AND DESCRIPTION

              Text(
                report.title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                report.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 12),

              const Divider(height: 1),

              const SizedBox(height: 10),

              // REPORTER AND DATE

              Row(
                children: [
                  const Icon(
                    Icons.person_outline,
                    size: 15,
                    color: Colors.grey,
                  ),

                  const SizedBox(width: 6),

                  Expanded(
                    child: Text(
                      report.reporterName,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black54,
                      ),
                    ),
                  ),

                  Text(
                    report.date,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // ACTION LINK

              const Align(
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View Report Details',
                      style: TextStyle(
                        color: reportPurple,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Icon(
                      Icons.chevron_right,
                      size: 18,
                      color: reportPurple,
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
// REPORT STATUS BADGE
// ==========================================

class _ReportStatusBadge extends StatelessWidget {
  final String status;
  final Color color;

  const _ReportStatusBadge({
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
// REPORT DETAIL ROW
// ==========================================

class _ReportDetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _ReportDetailRow({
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

          const SizedBox(width: 10),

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
