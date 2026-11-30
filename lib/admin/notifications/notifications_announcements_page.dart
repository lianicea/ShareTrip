
import 'package:flutter/material.dart';

const Color notificationPurple = Color(0xFF6935DC);
const Color notificationBackground = Color(0xFFF7F6FC);

// ==========================================
// ANNOUNCEMENT MODEL
// ==========================================

class AnnouncementRecord {
  final String id;
  final String title;
  final String message;
  final String audience;
  final String date;

  String status;

  AnnouncementRecord({
    required this.id,
    required this.title,
    required this.message,
    required this.audience,
    required this.date,
    required this.status,
  });
}

// ==========================================
// NOTIFICATIONS & ANNOUNCEMENTS PAGE
// ==========================================

class NotificationsAnnouncementsPage extends StatefulWidget {
  const NotificationsAnnouncementsPage({super.key});

  @override
  State<NotificationsAnnouncementsPage> createState() =>
      _NotificationsAnnouncementsPageState();
}

class _NotificationsAnnouncementsPageState
    extends State<NotificationsAnnouncementsPage> {

  final TextEditingController _searchController =
      TextEditingController();

  String searchQuery = '';
  String selectedAudience = 'All Audiences';
  String selectedStatus = 'All';

  // ==========================================
  // DEMO ANNOUNCEMENT RECORDS
  // ==========================================

  final List<AnnouncementRecord> announcements = [
    AnnouncementRecord(
      id: 'ANN-001',
      title: 'Scheduled Campus Maintenance',
      message:
          'Please be advised that scheduled campus maintenance '
          'will take place. Kindly plan your trips accordingly.',
      audience: 'All Users',
      date: 'November 18, 2026',
      status: 'Published (Demo)',
    ),

    AnnouncementRecord(
      id: 'ANN-002',
      title: 'Driver Verification Reminder',
      message:
          'All drivers are reminded to submit their required '
          'documents for account verification.',
      audience: 'Drivers Only',
      date: 'November 17, 2026',
      status: 'Published (Demo)',
    ),

    AnnouncementRecord(
      id: 'ANN-003',
      title: 'Important Student Reminder',
      message:
          'Please check your pickup location and ride details '
          'before confirming your ride request.',
      audience: 'Students Only',
      date: 'November 16, 2026',
      status: 'Published (Demo)',
    ),

    AnnouncementRecord(
      id: 'ANN-004',
      title: 'ShareTrip Service Update',
      message:
          'Thank you for using ShareTrip. Please check the app '
          'for important transportation updates.',
      audience: 'All Users',
      date: 'November 15, 2026',
      status: 'Published (Demo)',
    ),

    AnnouncementRecord(
      id: 'ANN-005',
      title: 'Driver Safety Guidelines',
      message:
          'Always follow traffic rules and prioritize passenger '
          'safety during every trip.',
      audience: 'Drivers Only',
      date: 'November 14, 2026',
      status: 'Published (Demo)',
    ),

    AnnouncementRecord(
      id: 'ANN-006',
      title: 'Student Ride Reminder',
      message:
          'Please arrive at your designated pickup location on time.',
      audience: 'Students Only',
      date: 'November 13, 2026',
      status: 'Published (Demo)',
    ),

    AnnouncementRecord(
      id: 'ANN-007',
      title: 'Upcoming Service Announcement',
      message:
          'Important updates about ShareTrip services will be '
          'announced here.',
      audience: 'All Users',
      date: 'November 18, 2026',
      status: 'Draft',
    ),

    AnnouncementRecord(
      id: 'ANN-008',
      title: 'Driver Meeting Reminder',
      message:
          'Reminder for the upcoming driver orientation.',
      audience: 'Drivers Only',
      date: 'November 18, 2026',
      status: 'Draft',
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

  int get totalAnnouncements => announcements.length;

  int get publishedCount => announcements
      .where((a) => a.status == 'Published (Demo)')
      .length;

  int get draftCount => announcements
      .where((a) => a.status == 'Draft')
      .length;

  int get recipientGroupsCount =>
      announcements.map((a) => a.audience).toSet().length;

  // ==========================================
  // CURRENT DATE
  // ==========================================

  String get currentDate {
    final now = DateTime.now();

    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${months[now.month - 1]} ${now.day}, ${now.year}';
  }

  // ==========================================
  // FILTER ANNOUNCEMENTS
  // ==========================================

  List<AnnouncementRecord> get filteredAnnouncements {
    return announcements.where((announcement) {
      final matchesAudience =
          selectedAudience == 'All Audiences' ||
          announcement.audience == selectedAudience;

      final matchesStatus =
          selectedStatus == 'All' ||
          (selectedStatus == 'Published' &&
              announcement.status == 'Published (Demo)') ||
          (selectedStatus == 'Draft' &&
              announcement.status == 'Draft');

      final query = searchQuery.toLowerCase();

      final matchesSearch =
          announcement.id.toLowerCase().contains(query) ||
          announcement.title.toLowerCase().contains(query) ||
          announcement.message.toLowerCase().contains(query) ||
          announcement.audience.toLowerCase().contains(query);

      return matchesAudience &&
          matchesStatus &&
          matchesSearch;
    }).toList();
  }

  // ==========================================
  // CREATE ANNOUNCEMENT
  // ==========================================

  Future<void> createAnnouncement() async {
    final result = await showDialog<AnnouncementRecord>(
      context: context,
      builder: (_) => AnnouncementFormDialog(
        currentDate: currentDate,
      ),
    );

    if (result == null || !mounted) return;

    setState(() {
      announcements.insert(0, result);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.status == 'Draft'
              ? 'Announcement saved as draft.'
              : 'Announcement published to demo history.',
        ),
      ),
    );
  }

  // ==========================================
  // VIEW ANNOUNCEMENT DETAILS
  // ==========================================

  void showAnnouncementDetails(
    AnnouncementRecord announcement,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),

          title: const Text(
            'Announcement Details',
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
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        announcement.id,
                        style: const TextStyle(
                          color: notificationPurple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      _AnnouncementStatusBadge(
                        status: announcement.status,
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  Text(
                    announcement.title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 15),

                  const Divider(),

                  _AnnouncementDetailRow(
                    label: 'Recipient',
                    value: announcement.audience,
                  ),

                  _AnnouncementDetailRow(
                    label: 'Date Created',
                    value: announcement.date,
                  ),

                  _AnnouncementDetailRow(
                    label: 'Status',
                    value: announcement.status,
                  ),

                  const SizedBox(height: 15),

                  const Text(
                    'Announcement Message',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 9),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(13),

                    decoration: BoxDecoration(
                      color: notificationBackground,
                      borderRadius: BorderRadius.circular(10),
                    ),

                    child: Text(
                      announcement.message,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.6,
                      ),
                    ),
                  ),

                  const SizedBox(height: 13),

                  const Text(
                    'Demo announcement only. No actual push notification was sent.',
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
                Navigator.pop(dialogContext);
              },
              child: const Text('Close'),
            ),

            if (announcement.status == 'Draft')
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  publishAnnouncement(announcement);
                },

                style: ElevatedButton.styleFrom(
                  backgroundColor: notificationPurple,
                  foregroundColor: Colors.white,
                ),

                child: const Text('Publish Demo'),
              ),
          ],
        );
      },
    );
  }

  // ==========================================
  // PUBLISH ANNOUNCEMENT
  // ==========================================

  Future<void> publishAnnouncement(
    AnnouncementRecord announcement,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Publish Announcement?',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          content: Text(
            'Publish "${announcement.title}" to '
            '${announcement.audience} in the local demo history?',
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
                backgroundColor: notificationPurple,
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
      announcement.status = 'Published (Demo)';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Published to local demo history. No users were notified.',
        ),
      ),
    );
  }

  // ==========================================
  // DELETE ANNOUNCEMENT
  // ==========================================

  Future<void> deleteAnnouncement(
    AnnouncementRecord announcement,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Delete Announcement?',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          content: Text(
            'Are you sure you want to delete '
            '"${announcement.title}"?',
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
      announcements.removeWhere(
        (a) => a.id == announcement.id,
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Announcement deleted successfully.'),
      ),
    );
  }

  // ==========================================
  // BUILD PAGE
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: notificationBackground,

      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,

        title: const Text(
          'Notifications & Announcements',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 17,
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
                  'Manage Announcements',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  'Create and manage important updates for ShareTrip users.',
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
                    _NotificationSummaryCard(
                      title: 'Total Announcements',
                      value: totalAnnouncements.toString(),
                      icon: Icons.campaign_outlined,
                      color: notificationPurple,
                    ),

                    _NotificationSummaryCard(
                      title: 'Published',
                      value: publishedCount.toString(),
                      icon: Icons.check_circle_outline,
                      color: Colors.green,
                    ),

                    _NotificationSummaryCard(
                      title: 'Drafts',
                      value: draftCount.toString(),
                      icon: Icons.edit_note,
                      color: Colors.orange,
                    ),

                    _NotificationSummaryCard(
                      title: 'Recipient Groups',
                      value: recipientGroupsCount.toString(),
                      icon: Icons.groups_outlined,
                      color: Colors.blue,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // CREATE ANNOUNCEMENT BUTTON

                SizedBox(
                  width: double.infinity,
                  height: 49,

                  child: ElevatedButton.icon(
                    onPressed: createAnnouncement,

                    icon: const Icon(Icons.add),

                    label: const Text(
                      'Create New Announcement',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: notificationPurple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 23),

                // SEARCH

                TextField(
                  controller: _searchController,

                  onChanged: (value) {
                    setState(() {
                      searchQuery = value;
                    });
                  },

                  decoration: InputDecoration(
                    hintText: 'Search title, message or announcement ID...',

                    prefixIcon: const Icon(
                      Icons.search,
                      color: notificationPurple,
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
                        color: notificationPurple,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 21),

                // AUDIENCE FILTER

                const Text(
                  'Recipient Group',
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
                    _audienceChip('All Audiences'),
                    _audienceChip('All Users'),
                    _audienceChip('Students Only'),
                    _audienceChip('Drivers Only'),
                  ],
                ),

                const SizedBox(height: 19),

                // STATUS FILTER

                const Text(
                  'Announcement Status',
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
                    _statusChip('Published'),
                    _statusChip('Draft'),
                  ],
                ),

                const SizedBox(height: 22),

                // HISTORY HEADER

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Announcement History',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Text(
                      '${filteredAnnouncements.length} announcements',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 13),

                // ANNOUNCEMENT LIST

                if (filteredAnnouncements.isEmpty)
                  _emptyState()
                else
                  ...filteredAnnouncements.map(
                    (announcement) => Padding(
                      padding: const EdgeInsets.only(
                        bottom: 11,
                      ),

                      child: _AnnouncementCard(
                        announcement: announcement,

                        onView: () {
                          showAnnouncementDetails(announcement);
                        },

                        onPublish: () {
                          publishAnnouncement(announcement);
                        },

                        onDelete: () {
                          deleteAnnouncement(announcement);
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
  // AUDIENCE CHIP
  // ==========================================

  Widget _audienceChip(String audience) {
    final selected = selectedAudience == audience;

    return ChoiceChip(
      label: Text(audience),
      selected: selected,

      selectedColor: const Color(0xFFECE4FF),
      backgroundColor: Colors.white,

      labelStyle: TextStyle(
        color: selected ? notificationPurple : Colors.black54,
        fontSize: 11,
        fontWeight:
            selected ? FontWeight.bold : FontWeight.normal,
      ),

      onSelected: (_) {
        setState(() {
          selectedAudience = audience;
        });
      },
    );
  }

  // ==========================================
  // STATUS CHIP
  // ==========================================

  Widget _statusChip(String status) {
    final selected = selectedStatus == status;

    return ChoiceChip(
      label: Text(status),
      selected: selected,

      selectedColor: const Color(0xFFECE4FF),
      backgroundColor: Colors.white,

      labelStyle: TextStyle(
        color: selected ? notificationPurple : Colors.black54,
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
            Icons.campaign_outlined,
            size: 48,
            color: Colors.grey,
          ),

          SizedBox(height: 12),

          Text(
            'No announcements found',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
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
// ANNOUNCEMENT FORM DIALOG
// ==========================================

class AnnouncementFormDialog extends StatefulWidget {
  final String currentDate;

  const AnnouncementFormDialog({
    super.key,
    required this.currentDate,
  });

  @override
  State<AnnouncementFormDialog> createState() =>
      _AnnouncementFormDialogState();
}

class _AnnouncementFormDialogState
    extends State<AnnouncementFormDialog> {

  final _formKey = GlobalKey<FormState>();

  final TextEditingController _titleController =
      TextEditingController();

  final TextEditingController _messageController =
      TextEditingController();

  String selectedAudience = 'All Users';

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void saveAnnouncement(String status) {
    if (!_formKey.currentState!.validate()) return;

    final announcement = AnnouncementRecord(
      id: 'ANN-${DateTime.now().millisecondsSinceEpoch}',
      title: _titleController.text.trim(),
      message: _messageController.text.trim(),
      audience: selectedAudience,
      date: widget.currentDate,
      status: status,
    );

    Navigator.pop(context, announcement);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),

      title: const Text(
        'Create Announcement',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 19,
        ),
      ),

      content: SizedBox(
        width: 430,

        child: SingleChildScrollView(
          child: Form(
            key: _formKey,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Announcement Title',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 8),

                TextFormField(
                  controller: _titleController,
                  maxLength: 80,

                  decoration: InputDecoration(
                    hintText: 'Enter announcement title',
                    filled: true,
                    fillColor: notificationBackground,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),

                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Announcement title is required.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 14),

                const Text(
                  'Message',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 8),

                TextFormField(
                  controller: _messageController,
                  maxLines: 5,
                  maxLength: 1000,

                  decoration: InputDecoration(
                    hintText: 'Write your announcement here...',
                    alignLabelWithHint: true,
                    filled: true,
                    fillColor: notificationBackground,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),

                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Announcement message is required.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 14),

                const Text(
                  'Send To',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 8),

                DropdownButtonFormField<String>(
                  initialValue: selectedAudience,

                  isExpanded: true,

                  decoration: InputDecoration(
                    filled: true,
                    fillColor: notificationBackground,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),

                  items: const [
                    DropdownMenuItem(
                      value: 'All Users',
                      child: Text('All Users'),
                    ),

                    DropdownMenuItem(
                      value: 'Students Only',
                      child: Text('Students Only'),
                    ),

                    DropdownMenuItem(
                      value: 'Drivers Only',
                      child: Text('Drivers Only'),
                    ),
                  ],

                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        selectedAudience = value;
                      });
                    }
                  },
                ),

                const SizedBox(height: 13),

                const Text(
                  'Note: Publishing currently saves a demo record only. Actual user delivery requires notification service integration.',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                    height: 1.5,
                  ),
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

        OutlinedButton(
          onPressed: () {
            saveAnnouncement('Draft');
          },
          child: const Text('Save Draft'),
        ),

        ElevatedButton(
          onPressed: () {
            saveAnnouncement('Published (Demo)');
          },

          style: ElevatedButton.styleFrom(
            backgroundColor: notificationPurple,
            foregroundColor: Colors.white,
          ),

          child: const Text('Publish Demo'),
        ),
      ],
    );
  }
}

// ==========================================
// SUMMARY CARD
// ==========================================

class _NotificationSummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _NotificationSummaryCard({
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
// ANNOUNCEMENT CARD
// ==========================================

class _AnnouncementCard extends StatelessWidget {
  final AnnouncementRecord announcement;
  final VoidCallback onView;
  final VoidCallback onPublish;
  final VoidCallback onDelete;

  const _AnnouncementCard({
    required this.announcement,
    required this.onView,
    required this.onPublish,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDraft = announcement.status == 'Draft';

    return Container(
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: Colors.white,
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

                child: const Icon(
                  Icons.campaign_outlined,
                  color: notificationPurple,
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      announcement.id,
                      style: const TextStyle(
                        color: notificationPurple,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      announcement.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              _AnnouncementStatusBadge(
                status: announcement.status,
              ),
            ],
          ),

          const SizedBox(height: 12),

          // MESSAGE

          Text(
            announcement.message,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              height: 1.5,
              color: Colors.black54,
            ),
          ),

          const SizedBox(height: 13),

          const Divider(height: 1),

          const SizedBox(height: 10),

          // AUDIENCE AND DATE

          Wrap(
            spacing: 12,
            runSpacing: 7,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.groups_outlined,
                    size: 15,
                    color: Colors.grey,
                  ),

                  const SizedBox(width: 5),

                  Text(
                    announcement.audience,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),

              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 13,
                    color: Colors.grey,
                  ),

                  const SizedBox(width: 5),

                  Text(
                    announcement.date,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 10),

          const Divider(height: 1),

          // ACTIONS

          Row(
            children: [
              TextButton.icon(
                onPressed: onView,

                icon: const Icon(
                  Icons.visibility_outlined,
                  size: 16,
                ),

                label: const Text(
                  'View',
                  style: TextStyle(fontSize: 11),
                ),

                style: TextButton.styleFrom(
                  foregroundColor: notificationPurple,
                ),
              ),

              const Spacer(),

              if (isDraft)
                TextButton.icon(
                  onPressed: onPublish,

                  icon: const Icon(
                    Icons.send_outlined,
                    size: 15,
                  ),

                  label: const Text(
                    'Publish Demo',
                    style: TextStyle(fontSize: 11),
                  ),

                  style: TextButton.styleFrom(
                    foregroundColor: Colors.green,
                  ),
                ),

              IconButton(
                onPressed: onDelete,
                tooltip: 'Delete Announcement',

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
// STATUS BADGE
// ==========================================

class _AnnouncementStatusBadge extends StatelessWidget {
  final String status;

  const _AnnouncementStatusBadge({
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final isDraft = status == 'Draft';

    final color = isDraft ? Colors.orange : Colors.green;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 5,
      ),

      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),

      child: Text(
        status,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}

// ==========================================
// ANNOUNCEMENT DETAIL ROW
// ==========================================

class _AnnouncementDetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _AnnouncementDetailRow({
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
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
