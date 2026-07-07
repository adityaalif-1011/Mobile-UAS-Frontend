import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/dashboard_provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardProvider>().fetchStats();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = context.watch<DashboardProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: RefreshIndicator(
        onRefresh: () => dashboard.fetchStats(),
        child: _buildBody(dashboard),
      ),
    );
  }

  Widget _buildBody(DashboardProvider dashboard) {
    if (dashboard.isLoading && dashboard.stats == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (dashboard.error != null && dashboard.stats == null) {
      return ListView(
        children: [
          const SizedBox(height: 120),
          Center(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    dashboard.error!,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.tonal(
                  onPressed: () => dashboard.fetchStats(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ],
      );
    }

    final stats = dashboard.stats!;

    return GridView.count(
      crossAxisCount: 2,
      padding: const EdgeInsets.all(16),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.3,
      children: [
        _StatCard(
          label: 'Total Tickets',
          value: stats.totalTickets.toString(),
          icon: Icons.confirmation_number_outlined,
          color: const Color(0xFF4338CA),
        ),
        _StatCard(
          label: 'Open',
          value: stats.openTickets.toString(),
          icon: Icons.email_outlined,
          color: const Color(0xFFD97706),
        ),
        _StatCard(
          label: 'Assigned',
          value: stats.assignedTickets.toString(),
          icon: Icons.person_outlined,
          color: const Color(0xFF7C3AED),
        ),
        _StatCard(
          label: 'In Progress',
          value: stats.inProgressTickets.toString(),
          icon: Icons.sync,
          color: const Color(0xFF0284C7),
        ),
        _StatCard(
          label: 'Resolved',
          value: stats.resolvedTickets.toString(),
          icon: Icons.check_circle_outlined,
          color: const Color(0xFF059669),
        ),
        _StatCard(
          label: 'Closed',
          value: stats.closedTickets.toString(),
          icon: Icons.lock_outlined,
          color: const Color(0xFF6B7280),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Icon(icon, color: color, size: 18),
            ],
          ),
          Text(
            value,
            style: theme.textTheme.displayLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 28,
            ),
          ),
        ],
      ),
    );
  }
}
