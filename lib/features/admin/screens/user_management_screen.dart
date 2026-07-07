import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/user.dart';
import '../../../providers/admin_provider.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().fetchUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final admin = context.watch<AdminProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('User Management')),
      body: _buildBody(theme, admin),
    );
  }

  Widget _buildBody(ThemeData theme, AdminProvider admin) {
    if (admin.isLoading && admin.users.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (admin.error != null && admin.users.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(admin.error!, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: () => admin.fetchUsers(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => admin.fetchUsers(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: admin.users.length,
        itemBuilder: (context, index) =>
            _UserCard(user: admin.users[index]),
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  final User user;

  const _UserCard({required this.user});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final admin = context.read<AdminProvider>();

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
                  radius: 18,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text(
                    (user.name.isNotEmpty ? user.name[0] : '?').toUpperCase(),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        user.email,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _roleColor(theme, user.role).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    user.role,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: _roleColor(theme, user.role),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: user.isActive
                        ? Colors.green.withValues(alpha: 0.15)
                        : Colors.red.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    user.isActive ? 'Active' : 'Inactive',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: user.isActive ? Colors.green : Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Spacer(),
                PopupMenuButton<String>(
                  onSelected: (value) async {
                    if (value == 'toggle_active') {
                      await admin.toggleActive(user.id, !user.isActive);
                    } else if (value == 'change_role') {
                      _showRoleDialog(context, admin, user);
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'toggle_active',
                      child: Text('Toggle Active'),
                    ),
                    const PopupMenuItem(
                      value: 'change_role',
                      child: Text('Change Role'),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _roleColor(ThemeData theme, String role) {
    switch (role) {
      case 'ADMIN':
        return Colors.red;
      case 'HELPDESK':
        return Colors.blue;
      default:
        return theme.colorScheme.primary;
    }
  }

  void _showRoleDialog(BuildContext context, AdminProvider admin, User user) {
    final roles = ['USER', 'HELPDESK', 'ADMIN'];
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Change Role'),
        children: roles
            .map(
              (role) => SimpleDialogOption(
                onPressed: () {
                  Navigator.pop(ctx);
                  admin.updateRole(user.id, role);
                },
                child: Row(
                  children: [
                    if (role == user.role)
                      Icon(Icons.check, size: 18, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: 8),
                    Text(role),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
