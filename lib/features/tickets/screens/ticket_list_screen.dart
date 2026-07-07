import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/ticket.dart';
import '../../../providers/admin_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/ticket_provider.dart';

class TicketListScreen extends StatefulWidget {
  const TicketListScreen({super.key});

  @override
  State<TicketListScreen> createState() => _TicketListScreenState();
}

class _TicketListScreenState extends State<TicketListScreen> {
  final _searchController = TextEditingController();
  String _statusFilter = 'all';
  String? _assignedToFilter;

  static const _statuses = [
    'all',
    'OPEN',
    'ASSIGNED',
    'IN_PROGRESS',
    'RESOLVED',
    'CLOSED',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TicketProvider>().fetchTickets();
      final role = context.read<AuthProvider>().currentUser?.role;
      if (role == 'ADMIN') {
        context.read<AdminProvider>().fetchUsers();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildHelpdeskChip(String label, String? id) {
    final selected = _assignedToFilter == id;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) {
          setState(() => _assignedToFilter = id);
          context.read<TicketProvider>().fetchTickets(assignedToId: id);
        },
        visualDensity: VisualDensity.compact,
        labelStyle: Theme.of(context).textTheme.labelSmall,
      ),
    );
  }

  List<Ticket> _filtered(List<Ticket> tickets) {
    final query = _searchController.text.trim().toLowerCase();
    return tickets.where((t) {
      final matchesSearch = query.isEmpty ||
          t.title.toLowerCase().contains(query) ||
          t.description.toLowerCase().contains(query);
      final matchesStatus =
          _statusFilter == 'all' || t.status == _statusFilter;
      return matchesSearch && matchesStatus;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<TicketProvider>();
    final tickets = _filtered(provider.tickets);

    return Scaffold(
      appBar: AppBar(title: const Text('Tickets')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search tickets...',
                prefixIcon: Icon(Icons.search, size: 20),
                isDense: true,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 32,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: _statuses.map((status) {
                final selected = _statusFilter == status;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(_label(status)),
                    selected: selected,
                    onSelected: (_) {
                      setState(() => _statusFilter = status);
                    },
                    visualDensity: VisualDensity.compact,
                    labelStyle: theme.textTheme.labelSmall,
                  ),
                );
              }).toList(),
            ),
          ),
          if (context.watch<AuthProvider>().currentUser?.role == 'ADMIN') ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 32,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildHelpdeskChip('All Helpdesk', null),
                  ...context
                      .watch<AdminProvider>()
                      .helpdeskUsers
                      .map((u) => _buildHelpdeskChip(u.name, u.id)),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Expanded(child: _buildBody(theme, provider, tickets)),
        ],
      ),
    );
  }

  Widget _buildBody(
    ThemeData theme,
    TicketProvider provider,
    List<Ticket> tickets,
  ) {
    if (provider.isLoading && provider.tickets.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (tickets.isEmpty) {
      return Center(
        child: Text(
          provider.tickets.isEmpty ? 'No tickets yet' : 'No matching tickets',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => provider.fetchTickets(),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: tickets.length,
        itemBuilder: (context, index) => _TicketCard(
          ticket: tickets[index],
          onTap: () => Navigator.pushNamed(
            context,
            '/tickets/detail',
            arguments: tickets[index].id,
          ),
        ),
      ),
    );
  }

  String _label(String status) {
    switch (status) {
      case 'all':
        return 'All';
      case 'IN_PROGRESS':
        return 'In Progress';
      default:
        return status.isNotEmpty ? '${status[0]}${status.substring(1).toLowerCase()}' : status;
    }
  }
}

class _TicketCard extends StatelessWidget {
  final Ticket ticket;
  final VoidCallback onTap;

  const _TicketCard({required this.ticket, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    '#${ticket.ticketNumber.isNotEmpty ? ticket.ticketNumber : (ticket.id.length >= 8 ? ticket.id.substring(0, 8) : ticket.id)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.primary,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _StatusBadge(status: ticket.status),
                  const Spacer(),
                  _PriorityLabel(priority: ticket.priority),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                ticket.title,
                style: theme.textTheme.titleMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.category_outlined,
                    size: 14,
                    color: cs.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    ticket.category,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.access_time,
                    size: 14,
                    color: cs.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatDate(ticket.createdAt),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final (dotColor, textColor, bgColor, label) = _statusData(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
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
          const SizedBox(width: 4),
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

class _PriorityLabel extends StatelessWidget {
  final String priority;

  const _PriorityLabel({required this.priority});

  @override
  Widget build(BuildContext context) {
    final (color, label) = _priorityData(priority);
    return Text(
      label,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: color,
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
