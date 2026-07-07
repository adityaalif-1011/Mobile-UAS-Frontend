import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../models/attachment.dart';
import '../../../models/comment.dart';
import '../../../models/history_item.dart';
import '../../../models/ticket.dart';
import '../../../models/user.dart';
import '../../../providers/ticket_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../repositories/history_repository.dart';
import '../../../repositories/admin_repository.dart';
import '../../../repositories/ticket_repository.dart';

enum _DetailView { details, history }

class TicketDetailScreen extends StatefulWidget {
  final String ticketId;

  const TicketDetailScreen({super.key, required this.ticketId});

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  final _commentController = TextEditingController();
  final _historyRepository = HistoryRepository();
  bool _uploading = false;
  _DetailView _currentView = _DetailView.details;

  List<HistoryItem> _historyItems = [];
  bool _historyLoading = false;
  String? _historyError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TicketProvider>().fetchTicket(widget.ticketId);
    });
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitComment() async {
    final content = _commentController.text.trim();
    if (content.isEmpty) return;

    await context
        .read<TicketProvider>()
        .addComment(ticketId: widget.ticketId, content: content);

    if (!mounted) return;
    _commentController.clear();
    context.read<TicketProvider>().fetchTicket(widget.ticketId);
  }

  Future<void> _pickAndUploadImage({required bool fromCamera}) async {
    final picker = ImagePicker();
    final source = fromCamera ? ImageSource.camera : ImageSource.gallery;
    final file = await picker.pickImage(source: source);
    if (file == null) return;

    setState(() => _uploading = true);

    try {
      final repo = TicketRepository();
      await repo.uploadAttachment(
        ticketId: widget.ticketId,
        filePath: file.path,
        fileName: file.name,
      );
      if (!mounted) return;
      context.read<TicketProvider>().fetchTicket(widget.ticketId);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to upload image')),
      );
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(ctx);
                _pickAndUploadImage(fromCamera: true);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(ctx);
                _pickAndUploadImage(fromCamera: false);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateStatus(String status) async {
    final provider = context.read<TicketProvider>();
    final success = await provider.updateStatus(
      ticketId: widget.ticketId,
      status: status,
    );
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Status changed to $status')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error ?? 'Failed to update status')),
      );
    }
  }

  void _showStatusDialog() {
    final ticket = context.read<TicketProvider>().selectedTicket;
    if (ticket == null) return;

    final transitions = _allowedTransitions(ticket.status);
    if (transitions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No status changes available')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Change Status'),
        children: transitions
            .map(
              (status) => SimpleDialogOption(
                onPressed: () {
                  Navigator.pop(ctx);
                  _updateStatus(status);
                },
                child: Text(_displayStatus(status)),
              ),
            )
            .toList(),
      ),
    );
  }

  void _showAssignDialog() async {
    final adminRepo = AdminRepository();
    try {
      final usersData = await adminRepo.getUsers();
      if (!mounted) return;
      final helpdeskUsers = usersData
          .map((e) => User.fromJson(e as Map<String, dynamic>))
          .where((u) => u.role == 'HELPDESK' && u.isActive)
          .toList();

      if (helpdeskUsers.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No active helpdesk users available')),
        );
        return;
      }

      showDialog(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: const Text('Assign to Helpdesk'),
          children: helpdeskUsers
              .map(
                (user) => SimpleDialogOption(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _assignTicket(user.id, user.name);
                  },
                  child: Text('${user.name} (${user.email})'),
                ),
              )
              .toList(),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to load helpdesk users')),
      );
    }
  }

  Future<void> _assignTicket(String userId, String userName) async {
    final provider = context.read<TicketProvider>();
    final success = await provider.assignTicket(
      ticketId: widget.ticketId,
      assignedToId: userId,
    );
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Assigned to $userName')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error ?? 'Failed to assign')),
      );
    }
  }

  List<String> _allowedTransitions(String currentStatus) {
    switch (currentStatus) {
      case 'OPEN':
        return ['ASSIGNED'];
      case 'ASSIGNED':
        return ['IN_PROGRESS'];
      case 'IN_PROGRESS':
        return ['RESOLVED'];
      case 'RESOLVED':
        return ['CLOSED'];
      case 'CLOSED':
        return [];
      default:
        return [];
    }
  }

  String _displayStatus(String status) {
    switch (status) {
      case 'OPEN':
        return 'Open';
      case 'ASSIGNED':
        return 'Assigned';
      case 'IN_PROGRESS':
        return 'In Progress';
      case 'RESOLVED':
        return 'Resolved';
      case 'CLOSED':
        return 'Closed';
      default:
        return status;
    }
  }

  Future<void> _fetchHistory() async {
    _historyLoading = true;
    _historyError = null;
    setState(() {});

    try {
      final data = await _historyRepository.getHistory(widget.ticketId);
      _historyItems = data
          .map((e) => HistoryItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      _historyError = 'Failed to load history';
    }

    _historyLoading = false;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TicketProvider>();
    final ticket = provider.selectedTicket;

    return Scaffold(
      appBar: AppBar(
        title:         Text(
          ticket?.ticketNumber.isNotEmpty == true
              ? 'Ticket ${ticket!.ticketNumber}'
              : '#${widget.ticketId.length >= 8 ? widget.ticketId.substring(0, 8) : widget.ticketId}',
        ),
      ),
      body: _buildBody(provider, ticket),
    );
  }

  Widget _buildBody(TicketProvider provider, Ticket? ticket) {
    final theme = Theme.of(context);

    if (provider.isLoading && ticket == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (ticket == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                provider.error ?? 'Ticket not found',
                style: theme.textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: () =>
                  context.read<TicketProvider>().fetchTicket(widget.ticketId),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: SegmentedButton<_DetailView>(
                  segments: const [
                    ButtonSegment(
                      value: _DetailView.details,
                      label: Text('Details'),
                    ),
                    ButtonSegment(
                      value: _DetailView.history,
                      label: Text('History'),
                    ),
                  ],
                  selected: {_currentView},
                  onSelectionChanged: (value) {
                    setState(() => _currentView = value.first);
                    if (_currentView == _DetailView.history &&
                        _historyItems.isEmpty &&
                        !_historyLoading) {
                      _fetchHistory();
                    }
                  },
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _currentView == _DetailView.details
              ? _buildDetailsView(theme, ticket)
              : _buildHistoryView(theme),
        ),
        if (_currentView == _DetailView.details)
          _buildCommentInput(theme),
      ],
    );
  }

  Widget _buildDetailsView(ThemeData theme, Ticket ticket) {
    final auth = context.watch<AuthProvider>();
    final role = auth.currentUser?.role ?? '';
    final isAdmin = role == 'ADMIN';
    final isHelpdesk = role == 'HELPDESK';
    final canChangeStatus = isAdmin || isHelpdesk;
    final canAssign = isAdmin;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _StatusBadge(status: ticket.status),
            _PriorityBadge(priority: ticket.priority),
            _MutedBadge(label: ticket.category),
          ],
        ),
        const SizedBox(height: 12),
        if (canChangeStatus || canAssign)
          Wrap(
            spacing: 8,
            children: [
              if (canChangeStatus)
                ActionChip(
                  avatar: const Icon(Icons.sync, size: 16),
                  label: const Text('Change Status'),
                  onPressed: _showStatusDialog,
                ),
              if (canAssign)
                ActionChip(
                  avatar: const Icon(Icons.person_add_outlined, size: 16),
                  label: const Text('Assign'),
                  onPressed: _showAssignDialog,
                ),
            ],
          ),
        const SizedBox(height: 16),
        Text(
          ticket.title,
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: 16),
        Text(
          'Description',
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          ticket.description,
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: 24),
        Text(
          'Details',
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        _DetailRow(
          label: 'Created by',
          value: ticket.createdBy?.name ?? 'N/A',
        ),
        _DetailRow(
          label: 'Assigned to',
          value: ticket.assignedTo?.name ?? 'Unassigned',
        ),
        _DetailRow(
          label: 'Created',
          value: _formatDate(ticket.createdAt),
        ),
        _DetailRow(
          label: 'Updated',
          value: _formatDate(ticket.updatedAt),
        ),
        if (ticket.comments != null && ticket.comments!.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(
            'Comments (${ticket.comments!.length})',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          ...ticket.comments!.map(
            (c) => _CommentCard(comment: c),
          ),
        ],
        if (ticket.attachments != null && ticket.attachments!.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(
            'Attachments (${ticket.attachments!.length})',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          ...ticket.attachments!.map(
            (a) => _AttachmentTile(attachment: a),
          ),
        ],
      ],
    );
  }

  Widget _buildHistoryView(ThemeData theme) {
    if (_historyLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_historyError != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_historyError!, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: _fetchHistory,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_historyItems.isEmpty) {
      return Center(
        child: Text(
          'No history available',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _historyItems.length,
      itemBuilder: (context, index) {
        final item = _historyItems[index];
        final isLast = index == _historyItems.length - 1;
        return _TimelineItem(item: item, isLast: isLast);
      },
    );
  }

  Widget _buildCommentInput(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: theme.colorScheme.outline),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: _uploading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.image_outlined),
            onPressed: _uploading ? null : _showImagePickerOptions,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: TextField(
              controller: _commentController,
              decoration: const InputDecoration(
                hintText: 'Write a comment...',
                isDense: true,
                border: OutlineInputBorder(),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _submitComment(),
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            icon: const Icon(Icons.send),
            onPressed: _submitComment,
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} '
        '${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final (dotColor, textColor, bgColor, label) = _statusData(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  (Color, Color, Color, String) _statusData(String status) {
    switch (status) {
      case 'OPEN':
        return (
          const Color(0xFFD97706),
          const Color(0xFF92400E),
          const Color(0xFFFFFBEB),
          'Open',
        );
      case 'ASSIGNED':
        return (
          const Color(0xFF7C3AED),
          const Color(0xFF5B21B6),
          const Color(0xFFF5F3FF),
          'Assigned',
        );
      case 'IN_PROGRESS':
        return (
          const Color(0xFF0284C7),
          const Color(0xFF075985),
          const Color(0xFFF0F9FF),
          'In Progress',
        );
      case 'RESOLVED':
        return (
          const Color(0xFF059669),
          const Color(0xFF065F46),
          const Color(0xFFECFDF5),
          'Resolved',
        );
      case 'CLOSED':
        return (
          const Color(0xFF6B7280),
          const Color(0xFF374151),
          const Color(0xFFF3F4F6),
          'Closed',
        );
      default:
        return (
          const Color(0xFF6B7280),
          const Color(0xFF374151),
          const Color(0xFFF3F4F6),
          status,
        );
    }
  }
}

class _PriorityBadge extends StatelessWidget {
  final String priority;

  const _PriorityBadge({required this.priority});

  @override
  Widget build(BuildContext context) {
    final (color, label) = _priorityData(priority);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }

  (Color, String) _priorityData(String priority) {
    switch (priority) {
      case 'LOW':
        return (const Color(0xFF6B7280), 'Low');
      case 'MEDIUM':
        return (const Color(0xFFD97706), 'Medium');
      case 'HIGH':
        return (const Color(0xFFDC2626), 'High');
      case 'CRITICAL':
        return (const Color(0xFF991B1B), 'Critical');
      default:
        return (const Color(0xFF6B7280), priority);
    }
  }
}

class _MutedBadge extends StatelessWidget {
  final String label;

  const _MutedBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        color: theme.colorScheme.surfaceContainerHighest,
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}

class _CommentCard extends StatelessWidget {
  final Comment comment;

  const _CommentCard({required this.comment});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = comment.user?.name ?? 'Unknown';
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text(
                    (name.isNotEmpty ? name[0] : '?').toUpperCase(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  name,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  _formatDate(comment.createdAt),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              comment.content,
              style: theme.textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }

  static String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} '
        '${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class _AttachmentTile extends StatelessWidget {
  final Attachment attachment;

  const _AttachmentTile({required this.attachment});

  static const _imageMimes = {'image/jpeg', 'image/png', 'image/webp', 'image/jpg'};

  bool get _isImage => _imageMimes.contains(attachment.mimetype);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = attachment.originalName.isNotEmpty ? attachment.originalName : attachment.filename;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: _isImage ? _buildImageTile(theme, name) : _buildFileTile(theme, name),
    );
  }

  Widget _buildImageTile(ThemeData theme, String name) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => _openUrl(),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                attachment.url,
                width: double.infinity,
                height: 180,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return SizedBox(
                    height: 180,
                    child: Center(
                      child: CircularProgressIndicator(
                        value: progress.expectedTotalBytes != null
                            ? progress.cumulativeBytesLoaded / progress.expectedTotalBytes!
                            : null,
                        strokeWidth: 2,
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return SizedBox(
                    height: 180,
                    child: Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        size: 40,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.image_outlined,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    name,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                Icon(
                  Icons.open_in_new,
                  size: 14,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFileTile(ThemeData theme, String name) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => _openUrl(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Icon(
              Icons.attach_file_outlined,
              size: 20,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                name,
                style: theme.textTheme.bodyLarge,
              ),
            ),
            Icon(
              Icons.open_in_new,
              size: 16,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openUrl() async {
    final url = attachment.url.isNotEmpty ? attachment.url : null;
    if (url != null) {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    }
  }
}

class _TimelineItem extends StatelessWidget {
  final HistoryItem item;
  final bool isLast;

  const _TimelineItem({required this.item, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (icon, color) = _actionData(item.action);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 14, color: color),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: theme.colorScheme.outline.withValues(alpha: 0.3),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.description,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      if (item.userName != null) ...[
                        Text(
                          item.userName!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        _formatDate(item.createdAt),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  (IconData, Color) _actionData(String action) {
    switch (action) {
      case 'TICKET_CREATED':
        return (Icons.add_circle_outlined, const Color(0xFF0284C7));
      case 'TICKET_ASSIGNED':
        return (Icons.person_outlined, const Color(0xFF7C3AED));
      case 'COMMENT_ADDED':
        return (Icons.chat_bubble_outlined, const Color(0xFF4338CA));
      case 'STATUS_CHANGED':
        return (Icons.sync, const Color(0xFFD97706));
      case 'ATTACHMENT_UPLOADED':
        return (Icons.attach_file_outlined, const Color(0xFF0D9488));
      default:
        return (Icons.circle_outlined, const Color(0xFF6B7280));
    }
  }

  static String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} '
        '${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
