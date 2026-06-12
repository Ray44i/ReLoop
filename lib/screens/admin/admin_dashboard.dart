import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../logic/providers/admin_provider.dart';
import '../../logic/providers/auth_provider.dart';
import '../../widgets/admin/admin_dashboard_widgets.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  bool _firstLoading = true;

  @override
  void initState() {
    super.initState();

    // Load admin statistics after the first frame to avoid context issues.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadData();
    });
  }

  Future<void> _loadData() async {
    try {
      await context.read<AdminProvider>().loadAdminData();
    } finally {
      if (!mounted) return;
      setState(() => _firstLoading = false);
    }
  }

  // Refresh dashboard statistics and latest platform data.
  Future<void> _refresh() async {
    await context.read<AdminProvider>().loadAdminData();
  }

  // Clear the current session and return to the authentication screen.
  void _logout() {
    context.read<AuthProvider>().logout();

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.auth,
          (route) => false,
    );
  }

  void _openManagement() {
    Navigator.pushNamed(context, AppRoutes.management);
  }

  void _openOrders() {
    Navigator.pushNamed(context, AppRoutes.adminOrders);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: _firstLoading
            ? const Center(
          child: CircularProgressIndicator(
            color: AppColors.primary,
          ),
        )
            : RefreshIndicator(
          onRefresh: _refresh,
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: AdminHeader(
                  onRefresh: _refresh,
                  onLogout: _logout,
                  totalUsers: provider.totalUsers,
                  providers: provider.totalProviders,
                  consumers: provider.totalConsumers,
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(
                    [
                      const SectionTitle(
                        title: 'Platform Statistics',
                        subtitle: 'Live system overview',
                      ),
                      const SizedBox(height: 14),

                      AdminStatsGrid(
                        totalUsers: provider.totalUsers,
                        consumers: provider.totalConsumers,
                        providers: provider.totalProviders,
                        admins: provider.totalAdmins,
                      ),

                      const SizedBox(height: 22),

                      SystemStatusCard(
                        totalUsers: provider.totalUsers,
                        consumers: provider.totalConsumers,
                        providers: provider.totalProviders,
                        admins: provider.totalAdmins,
                      ),

                      const SizedBox(height: 24),

                      const SectionTitle(
                        title: 'Quick Actions',
                        subtitle: 'Control users, providers, and orders',
                      ),

                      const SizedBox(height: 14),

                      ActionButton(
                        title: 'Open Management Page',
                        subtitle: 'Search, filter, and manage users',
                        icon: Icons.manage_accounts_outlined,
                        color: AppColors.primary,
                        onTap: _openManagement,
                      ),

                      const SizedBox(height: 12),

                      ActionButton(
                        title: 'View Orders',
                        subtitle: 'Track orders and update status',
                        icon: Icons.receipt_long_outlined,
                        color: AppColors.primaryDark,
                        onTap: _openOrders,
                      ),

                      const SizedBox(height: 20),
                      const TipCard(),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}