import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const Color notificationPurple = Color(0xFF6935DC);
const Color notificationBackground = Color(0xFFF7F6FC);

class AnnouncementRecord {
  final String id;
  final String title;
  final String message;
  final String audience;
  final DateTime createdAt;
  final String status;
  final int recipientCount;
  final DateTime? publishedAt;

  const AnnouncementRecord({
    required this.id,
    required this.title,
    required this.message,
    required this.audience,
    required this.createdAt,
    required this.status,
    required this.recipientCount,
    this.publishedAt,
  });

  factory AnnouncementRecord.fromMap(Map<String, dynamic> row) {
    return AnnouncementRecord(
      id: (row['id'] ?? '').toString(),
      title: (row['title'] ?? '').toString(),
      message: (row['message'] ?? '').toString(),
      audience: (row['audience'] ?? 'All Users').toString(),
      createdAt: DateTime.tryParse((row['created_at'] ?? '').toString())?.toLocal() ?? DateTime.now(),
      status: (row['status'] ?? 'draft').toString().toLowerCase(),
      recipientCount: (row['recipient_count'] as num?)?.toInt() ?? 0,
      publishedAt: DateTime.tryParse((row['published_at'] ?? '').toString())?.toLocal(),
    );
  }

  String get statusLabel => status == 'published' ? 'Published' : 'Draft';

  String get dateLabel => _formatDate(createdAt);

  static String _formatDate(DateTime date) {
    const months = <String>[
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}

class _AnnouncementDraft {
  final String title;
  final String message;
  final String audience;
  final bool publishNow;

  const _AnnouncementDraft({
    required this.title,
    required this.message,
    required this.audience,
    required this.publishNow,
  });
}

class NotificationsAnnouncementsPage extends StatefulWidget {
  const NotificationsAnnouncementsPage({super.key});

  @override
  State<NotificationsAnnouncementsPage> createState() =>
      _NotificationsAnnouncementsPageState();
}

class _NotificationsAnnouncementsPageState
    extends State<NotificationsAnnouncementsPage> {
  final SupabaseClient _supabase = Supabase.instance.client;
  final TextEditingController _searchController = TextEditingController();

  List<AnnouncementRecord> announcements = <AnnouncementRecord>[];
  String searchQuery = '';
  String selectedAudience = 'All Audiences';
  String selectedStatus = 'All';
  bool _loading = true;
  bool _creating = false;
  final Set<String> _busyIds = <String>{};
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAnnouncements();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String get currentDate => AnnouncementRecord._formatDate(DateTime.now());

  Future<void> _loadAnnouncements() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final response = await _supabase.rpc('admin_list_announcements');
      if (response is! List) {
        throw Exception('Unexpected announcements response from Supabase.');
      }
      final loaded = response
          .whereType<Map>()
          .map((row) => AnnouncementRecord.fromMap(Map<String, dynamic>.from(row)))
          .toList();
      if (!mounted) return;
      setState(() {
        announcements = loaded;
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
    if (message.contains('admin_list_announcements') || message.contains('schema cache')) {
      return 'Announcements setup is not installed yet. Run admin_announcements_setup.sql in Supabase SQL Editor.';
    }
    if (message.contains('admin access') || error.code == '42501') {
      return 'Access denied. Sign in using an account with public.profiles.role = admin.';
    }
    return error.message;
  }

  int get totalAnnouncements => announcements.length;
  int get publishedCount => announcements.where((a) => a.status == 'published').length;
  int get draftCount => announcements.where((a) => a.status == 'draft').length;
  int get recipientGroupsCount => announcements.map((a) => a.audience).toSet().length;

  List<AnnouncementRecord> get filteredAnnouncements {
    return announcements.where((announcement) {
      final matchesAudience = selectedAudience == 'All Audiences' ||
          announcement.audience == selectedAudience;
      final matchesStatus = selectedStatus == 'All' ||
          announcement.status == selectedStatus.toLowerCase();
      final query = searchQuery.toLowerCase();
      final matchesSearch = announcement.id.toLowerCase().contains(query) ||
          announcement.title.toLowerCase().contains(query) ||
          announcement.message.toLowerCase().contains(query) ||
          announcement.audience.toLowerCase().contains(query);
      return matchesAudience && matchesStatus && matchesSearch;
    }).toList();
  }

  void _showMessage(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: error ? Colors.red.shade700 : null,
      ));
  }

  Future<void> createAnnouncement() async {
    final draft = await showDialog<_AnnouncementDraft>(
      context: context,
      builder: (_) => const AnnouncementFormDialog(),
    );
    if (draft == null || !mounted) return;

    setState(() => _creating = true);
    try {
      final response = await _supabase.rpc(
        'admin_create_announcement',
        params: <String, dynamic>{
          'p_title': draft.title,
          'p_message': draft.message,
          'p_audience': draft.audience,
          'p_publish': draft.publishNow,
        },
      );
      if (response is! Map) {
        throw Exception('Unexpected response while saving the announcement.');
      }
      final created = AnnouncementRecord.fromMap(Map<String, dynamic>.from(response));
      await _loadAnnouncements();
      if (!mounted) return;
      if (created.status == 'published') {
        _showMessage('Announcement published to ${created.recipientCount} in-app inboxes.');
      } else {
        _showMessage('Announcement saved as draft.');
      }
    } on PostgrestException catch (error) {
      if (mounted) _showMessage('Unable to save announcement: ${error.message}', error: true);
    } catch (error) {
      if (mounted) _showMessage('Unable to save announcement: $error', error: true);
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  Future<void> publishAnnouncement(AnnouncementRecord announcement) async {
    if (_busyIds.contains(announcement.id)) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Publish Announcement?'),
        content: Text(
          'Send "${announcement.title}" to ${announcement.audience.toLowerCase()}? '
          'This will create in-app notifications for matching Student and Driver accounts.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(backgroundColor: notificationPurple, foregroundColor: Colors.white),
            child: const Text('Publish'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busyIds.add(announcement.id));
    try {
      final response = await _supabase.rpc(
        'admin_publish_announcement',
        params: <String, dynamic>{'p_announcement_id': announcement.id},
      );
      final updated = response is Map
          ? AnnouncementRecord.fromMap(Map<String, dynamic>.from(response))
          : null;
      await _loadAnnouncements();
      if (!mounted) return;
      _showMessage('Announcement published to ${updated?.recipientCount ?? 0} in-app inboxes.');
    } on PostgrestException catch (error) {
      if (mounted) _showMessage('Unable to publish announcement: ${error.message}', error: true);
    } catch (error) {
      if (mounted) _showMessage('Unable to publish announcement: $error', error: true);
    } finally {
      if (mounted) setState(() => _busyIds.remove(announcement.id));
    }
  }

  Future<void> deleteAnnouncement(AnnouncementRecord announcement) async {
    if (_busyIds.contains(announcement.id)) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Announcement?'),
        content: Text(
          'Delete "${announcement.title}" from announcement history? '
          'Any notification already delivered to a user inbox will remain there.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busyIds.add(announcement.id));
    try {
      await _supabase.rpc(
        'admin_delete_announcement',
        params: <String, dynamic>{'p_announcement_id': announcement.id},
      );
      await _loadAnnouncements();
      if (mounted) _showMessage('Announcement removed from history.');
    } on PostgrestException catch (error) {
      if (mounted) _showMessage('Unable to delete announcement: ${error.message}', error: true);
    } catch (error) {
      if (mounted) _showMessage('Unable to delete announcement: $error', error: true);
    } finally {
      if (mounted) setState(() => _busyIds.remove(announcement.id));
    }
  }

  void showAnnouncementDetails(AnnouncementRecord announcement) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Announcement Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: 430,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(child: Text(announcement.id, style: const TextStyle(color: notificationPurple, fontWeight: FontWeight.bold, fontSize: 10))),
                    _AnnouncementStatusBadge(status: announcement.statusLabel),
                  ],
                ),
                const SizedBox(height: 18),
                Text(announcement.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),
                const Divider(),
                _AnnouncementDetailRow(label: 'Recipient', value: announcement.audience),
                _AnnouncementDetailRow(label: 'Date Created', value: announcement.dateLabel),
                _AnnouncementDetailRow(label: 'Status', value: announcement.statusLabel),
                if (announcement.status == 'published')
                  _AnnouncementDetailRow(label: 'In-app recipients', value: announcement.recipientCount.toString()),
                const SizedBox(height: 15),
                const Text('Announcement Message', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 9),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(color: notificationBackground, borderRadius: BorderRadius.circular(10)),
                  child: Text(announcement.message, style: const TextStyle(fontSize: 13, height: 1.6)),
                ),
                const SizedBox(height: 12),
                Text(
                  announcement.status == 'published'
                      ? 'This announcement was added to matching users’ in-app notification inboxes.'
                      : 'This announcement is saved as a draft and has not been sent.',
                  style: const TextStyle(color: Colors.grey, fontSize: 10),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Close')),
          if (announcement.status == 'draft')
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                publishAnnouncement(announcement);
              },
              style: ElevatedButton.styleFrom(backgroundColor: notificationPurple, foregroundColor: Colors.white),
              child: const Text('Publish'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: notificationBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        title: const Text('Notifications & Announcements', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        actions: [
          IconButton(
            tooltip: 'Refresh announcements',
            onPressed: _loading ? null : _loadAnnouncements,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: notificationPurple,
        onRefresh: _loadAnnouncements,
        child: _loading && announcements.isEmpty
            ? ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    children: const [
      SizedBox(height: 180),
      Center(
        child: CircularProgressIndicator(
          color: notificationPurple,
        ),
      ),
      SizedBox(height: 14),
      Center(
        child: Text('Loading announcements...'),
      ),
    ],
  )
            : _error != null && announcements.isEmpty
                ? _buildErrorState()
                : _buildContent(),
      ),
    );
  }

  Widget _buildErrorState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(25),
      children: [
        const SizedBox(height: 90),
        const Icon(Icons.cloud_off_outlined, size: 48, color: Colors.redAccent),
        const SizedBox(height: 14),
        const Text('Unable to load announcements', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        const SizedBox(height: 8),
        Text(_error ?? 'Unknown error', textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 14),
        Center(child: FilledButton.icon(onPressed: _loadAnnouncements, icon: const Icon(Icons.refresh), label: const Text('Try Again'))),
      ],
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(18),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Manage Announcements', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              const Text('Create updates for ShareTrip students and drivers. Publishing adds a notification to each selected user’s in-app inbox.', style: TextStyle(color: Colors.grey, fontSize: 13)),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(color: const Color(0xFFFFF2E5), borderRadius: BorderRadius.circular(10)),
                  child: Text(_error!, style: const TextStyle(fontSize: 11)),
                ),
              ],
              const SizedBox(height: 22),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _NotificationSummaryCard(title: 'Total Announcements', value: totalAnnouncements.toString(), icon: Icons.campaign_outlined, color: notificationPurple),
                  _NotificationSummaryCard(title: 'Published', value: publishedCount.toString(), icon: Icons.check_circle_outline, color: Colors.green),
                  _NotificationSummaryCard(title: 'Drafts', value: draftCount.toString(), icon: Icons.edit_note, color: Colors.orange),
                  _NotificationSummaryCard(title: 'Recipient Groups', value: recipientGroupsCount.toString(), icon: Icons.groups_outlined, color: Colors.blue),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 49,
                child: ElevatedButton.icon(
                  onPressed: _creating ? null : createAnnouncement,
                  icon: _creating
                      ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.add),
                  label: Text(_creating ? 'Saving...' : 'Create New Announcement', style: const TextStyle(fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(backgroundColor: notificationPurple, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11))),
                ),
              ),
              const SizedBox(height: 23),
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => searchQuery = value),
                decoration: InputDecoration(
                  hintText: 'Search title, message or announcement ID...',
                  prefixIcon: const Icon(Icons.search, color: notificationPurple),
                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() => searchQuery = '');
                          },
                          icon: const Icon(Icons.clear),
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFECEAF2))),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFECEAF2))),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: notificationPurple)),
                ),
              ),
              const SizedBox(height: 21),
              const Text('Recipient Group', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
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
              const Text('Announcement Status', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 10),
              Wrap(spacing: 8, children: [_statusChip('All'), _statusChip('Published'), _statusChip('Draft')]),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Announcement History', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  Text('${filteredAnnouncements.length} announcements', style: const TextStyle(color: Colors.grey, fontSize: 11)),
                ],
              ),
              const SizedBox(height: 13),
              if (filteredAnnouncements.isEmpty)
                _emptyState()
              else
                ...filteredAnnouncements.map((announcement) => Padding(
                      padding: const EdgeInsets.only(bottom: 11),
                      child: _AnnouncementCard(
                        announcement: announcement,
                        busy: _busyIds.contains(announcement.id),
                        onView: () => showAnnouncementDetails(announcement),
                        onPublish: () => publishAnnouncement(announcement),
                        onDelete: () => deleteAnnouncement(announcement),
                      ),
                    )),
              const SizedBox(height: 12),
              const Text('Published announcements create in-app notifications. Device push banners are not sent by this page.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 10)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _audienceChip(String audience) {
    final selected = selectedAudience == audience;
    return ChoiceChip(
      label: Text(audience),
      selected: selected,
      selectedColor: const Color(0xFFECE4FF),
      backgroundColor: Colors.white,
      labelStyle: TextStyle(color: selected ? notificationPurple : Colors.black54, fontSize: 11, fontWeight: selected ? FontWeight.bold : FontWeight.normal),
      onSelected: (_) => setState(() => selectedAudience = audience),
    );
  }

  Widget _statusChip(String status) {
    final selected = selectedStatus == status;
    return ChoiceChip(
      label: Text(status),
      selected: selected,
      selectedColor: const Color(0xFFECE4FF),
      backgroundColor: Colors.white,
      labelStyle: TextStyle(color: selected ? notificationPurple : Colors.black54, fontSize: 11, fontWeight: selected ? FontWeight.bold : FontWeight.normal),
      onSelected: (_) => setState(() => selectedStatus = status),
    );
  }

  Widget _emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(35),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFECEAF2))),
      child: const Column(
        children: [
          Icon(Icons.campaign_outlined, size: 48, color: Colors.grey),
          SizedBox(height: 12),
          Text('No announcements found', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          SizedBox(height: 5),
          Text('Try changing your search or filters.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }
}

class AnnouncementFormDialog extends StatefulWidget {
  const AnnouncementFormDialog({super.key});

  @override
  State<AnnouncementFormDialog> createState() => _AnnouncementFormDialogState();
}

class _AnnouncementFormDialogState extends State<AnnouncementFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  String selectedAudience = 'All Users';

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void saveAnnouncement({required bool publishNow}) {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      _AnnouncementDraft(
        title: _titleController.text.trim(),
        message: _messageController.text.trim(),
        audience: selectedAudience,
        publishNow: publishNow,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: const Text('Create Announcement', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19)),
      content: SizedBox(
        width: 430,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Announcement Title', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _titleController,
                  maxLength: 80,
                  decoration: InputDecoration(hintText: 'Enter announcement title', filled: true, fillColor: notificationBackground, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                  validator: (value) => value == null || value.trim().isEmpty ? 'Announcement title is required.' : null,
                ),
                const SizedBox(height: 14),
                const Text('Message', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _messageController,
                  maxLines: 5,
                  maxLength: 1000,
                  decoration: InputDecoration(hintText: 'Write your announcement here...', alignLabelWithHint: true, filled: true, fillColor: notificationBackground, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                  validator: (value) => value == null || value.trim().isEmpty ? 'Announcement message is required.' : null,
                ),
                const SizedBox(height: 14),
                const Text('Send To', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: selectedAudience,
                  isExpanded: true,
                  decoration: InputDecoration(filled: true, fillColor: notificationBackground, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                  items: const [
                    DropdownMenuItem(value: 'All Users', child: Text('All Users')),
                    DropdownMenuItem(value: 'Students Only', child: Text('Students Only')),
                    DropdownMenuItem(value: 'Drivers Only', child: Text('Drivers Only')),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => selectedAudience = value);
                  },
                ),
                const SizedBox(height: 12),
                const Text('Publish Now sends an in-app notification to each matching account. Save Draft stores it without notifying users.', style: TextStyle(color: Colors.grey, fontSize: 10, height: 1.5)),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        OutlinedButton(onPressed: () => saveAnnouncement(publishNow: false), child: const Text('Save Draft')),
        ElevatedButton(
          onPressed: () => saveAnnouncement(publishNow: true),
          style: ElevatedButton.styleFrom(backgroundColor: notificationPurple, foregroundColor: Colors.white),
          child: const Text('Publish Now'),
        ),
      ],
    );
  }
}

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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13), border: Border.all(color: const Color(0xFFECEAF2))),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: color.withAlpha(25), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
                Text(title, style: const TextStyle(color: Colors.grey, fontSize: 10), maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  final AnnouncementRecord announcement;
  final bool busy;
  final VoidCallback onView;
  final VoidCallback onPublish;
  final VoidCallback onDelete;

  const _AnnouncementCard({
    required this.announcement,
    required this.busy,
    required this.onView,
    required this.onPublish,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDraft = announcement.status == 'draft';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13), border: Border.all(color: const Color(0xFFECEAF2))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(color: const Color(0xFFF0EAFF), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.campaign_outlined, color: notificationPurple),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(announcement.id, style: const TextStyle(color: notificationPurple, fontSize: 9, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 3),
                    Text(announcement.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              _AnnouncementStatusBadge(status: announcement.statusLabel),
            ],
          ),
          const SizedBox(height: 12),
          Text(announcement.message, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, height: 1.5, color: Colors.black54)),
          const SizedBox(height: 13),
          const Divider(height: 1),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 7,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.groups_outlined, size: 15, color: Colors.grey), const SizedBox(width: 5), Text(announcement.audience, style: const TextStyle(fontSize: 10, color: Colors.grey))]),
              Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.calendar_today_outlined, size: 13, color: Colors.grey), const SizedBox(width: 5), Text(announcement.dateLabel, style: const TextStyle(fontSize: 10, color: Colors.grey))]),
              if (!isDraft) Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.people_alt_outlined, size: 14, color: Colors.grey), const SizedBox(width: 5), Text('${announcement.recipientCount} in-app recipients', style: const TextStyle(fontSize: 10, color: Colors.grey))]),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1),
          Row(
            children: [
              TextButton.icon(onPressed: busy ? null : onView, icon: const Icon(Icons.visibility_outlined, size: 16), label: const Text('View', style: TextStyle(fontSize: 11)), style: TextButton.styleFrom(foregroundColor: notificationPurple)),
              const Spacer(),
              if (isDraft)
                TextButton.icon(onPressed: busy ? null : onPublish, icon: const Icon(Icons.send_outlined, size: 15), label: const Text('Publish', style: TextStyle(fontSize: 11)), style: TextButton.styleFrom(foregroundColor: Colors.green)),
              IconButton(onPressed: busy ? null : onDelete, tooltip: 'Delete Announcement', icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20)),
              if (busy) const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
            ],
          ),
        ],
      ),
    );
  }
}

class _AnnouncementStatusBadge extends StatelessWidget {
  final String status;
  const _AnnouncementStatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final isDraft = status == 'Draft';
    final color = isDraft ? Colors.orange : Colors.green;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(color: color.withAlpha(25), borderRadius: BorderRadius.circular(20)),
      child: Text(status, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: color)),
    );
  }
}

class _AnnouncementDetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _AnnouncementDetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12))),
          const SizedBox(width: 10),
          Expanded(child: Text(value, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
        ],
      ),
    );
  }
}
