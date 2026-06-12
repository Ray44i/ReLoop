import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../logic/providers/admin_provider.dart';
import '../../widgets/admin/management_widgets.dart';

class ManagementPage extends StatefulWidget {
  const ManagementPage({super.key});

  @override
  State<ManagementPage> createState() => _ManagementPageState();
}

class _ManagementPageState extends State<ManagementPage> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  String _selectedRole = 'All';

  @override
  void initState() {
    super.initState();

    // Load the latest user data when the management page opens.
    Future.microtask(_refreshPage);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshPage() async {
    await context.read<AdminProvider>().loadAdminData();
  }

  Future<void> _confirmDeleteUser(dynamic user) async {
    // Admin accounts are protected and cannot be deleted from this screen.
    if (user.role.toLowerCase() == 'admin') return;

    final adminProvider = context.read<AdminProvider>();

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        title: const Text(
          'Delete User',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: AppColors.textDark,
          ),
        ),
        content: Text(
          'Delete ${user.name}? This cannot be undone.',
          style: const TextStyle(
            color: AppColors.textMedium,
            fontWeight: FontWeight.w500,
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: AppColors.textMedium,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              'Delete',
              style: TextStyle(
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );

    if (shouldDelete != true) return;

    await adminProvider.deleteUser(user.id!);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${user.name} deleted'),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  // Hide admin accounts so only consumer/provider users are manageable.
  List<dynamic> _visibleUsers(List<dynamic> users) {
    return users.where((user) {
      return user.role.toLowerCase() != 'admin';
    }).toList();
  }

  // Apply text search and role filtering to the visible user list.
  List<dynamic> _filteredUsers(List<dynamic> users) {
    final visibleUsers = _visibleUsers(users);

    return visibleUsers.where((user) {
      final query = _searchQuery.trim().toLowerCase();
      final role = user.role.toLowerCase();

      final matchesSearch =
          user.name.toLowerCase().contains(query) ||
              user.email.toLowerCase().contains(query);

      final matchesRole =
          _selectedRole == 'All' || role == _selectedRole.toLowerCase();

      return matchesSearch && matchesRole;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminProvider>();

    final visibleUsers = _visibleUsers(provider.users);
    final filteredUsers = _filteredUsers(provider.users);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshPage,
          color: AppColors.primary,
          child: provider.isLoading
              ? const Center(
            child: CircularProgressIndicator(
              color: AppColors.primary,
            ),
          )
              : CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: ManagementHeader(
                  totalUsers: visibleUsers.length,
                  onBack: () => Navigator.pop(context),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                sliver: SliverToBoxAdapter(
                  child: ManagementSearchFilter(
                    controller: _searchController,
                    selectedRole: _selectedRole,
                    onSearchChanged: (value) {
                      setState(() => _searchQuery = value);
                    },
                    onRoleChanged: (role) {
                      setState(() => _selectedRole = role);
                    },
                  ),
                ),
              ),
              if (visibleUsers.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: ManagementEmptyState(
                    title: 'No accounts to manage',
                    subtitle:
                    'Consumer and provider accounts will appear here.',
                  ),
                )
              else if (filteredUsers.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: ManagementEmptyState(
                    title: 'No matching users',
                    subtitle:
                    'Try changing the search text or selected role filter.',
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverList.builder(
                    itemCount: filteredUsers.length,
                    itemBuilder: (_, index) {
                      final user = filteredUsers[index];

                      return UserManagementCard(
                        name: user.name,
                        email: user.email,
                        role: user.role,
                        onDelete: () => _confirmDeleteUser(user),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}