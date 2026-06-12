import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../logic/providers/auth_provider.dart';
import '../../logic/providers/food_provider.dart';
import '../../logic/providers/order_provider.dart';
import '../../models/food_item_model.dart';
import '../../models/order_model.dart';
import '../../widgets/provider/provider_dashboard_widgets.dart';

class ProviderDashboard extends StatefulWidget {
  const ProviderDashboard({super.key});

  @override
  State<ProviderDashboard> createState() => _ProviderDashboardState();
}

class _ProviderDashboardState extends State<ProviderDashboard> {
  bool _showContent = false;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();

    // load dashboard data
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _refreshPage();

      if (!mounted) return;

      setState(() {
        _showContent = true;
      });
    });
  }

  // refresh provider data
  Future<void> _refreshPage() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user?.id == null) return;

    if (!mounted) return;

    setState(() {
      _isRefreshing = true;
    });

    await Future.wait([
      context.read<FoodProvider>().loadFoodsByProvider(user!.id!),
      context.read<OrderProvider>().loadAllOrders(),
    ]);

    if (!mounted) return;

    setState(() {
      _isRefreshing = false;
    });
  }

  // logout and go back to auth page
  void _logout() {
    context.read<AuthProvider>().logout();

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.auth,
          (route) => false,
    );
  }

  Map<int, FoodItem> _buildFoodLookup(List<FoodItem> foods) {
    return {
      for (final food in foods)
        if (food.id != null) food.id!: food,
    };
  }

  // completed orders only
  List<OrderModel> _completedProviderOrders(
      List<OrderModel> orders,
      Map<int, FoodItem> foodById,
      ) {
    return orders.where((order) {
      final food = foodById[order.foodItemId];

      return food != null && order.status.toLowerCase() == 'completed';
    }).toList();
  }

  // calculate total earnings
  double _calculateTotalEarnings(
      List<OrderModel> completedOrders,
      Map<int, FoodItem> foodById,
      ) {
    return completedOrders.fold<double>(
      0,
          (sum, order) {
        final food = foodById[order.foodItemId];
        if (food == null) return sum;

        return sum + (food.discountedPrice * order.quantity);
      },
    );
  }

  // estimate environmental impact
  int _calculateMealsSaved(List<OrderModel> completedOrders) {
    return completedOrders.fold<int>(
      0,
          (sum, order) => sum + order.quantity,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final foods = context.watch<FoodProvider>().foods;
    final orders = context.watch<OrderProvider>().orders;

    final total = foods.length;
    final active = foods.where((food) => food.isAvailable).length;
    final paused = total - active;
    final categories = foods.map((food) => food.category).toSet().length;

    final foodById = _buildFoodLookup(foods);
    final completedOrders = _completedProviderOrders(orders, foodById);

    final totalEarnings = _calculateTotalEarnings(
      completedOrders,
      foodById,
    );

    final mealsSaved = _calculateMealsSaved(completedOrders);
    final wasteReduced = mealsSaved * 0.45;
    final co2Saved = wasteReduced * 2.4;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const _DashboardBackground(),
          RefreshIndicator(
            onRefresh: _refreshPage,
            color: AppColors.primaryDark,
            backgroundColor: AppColors.background,
            child: ListView(
              padding: EdgeInsets.zero,
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                _AnimatedSection(
                  show: _showContent,
                  delay: 0,
                  child: ProviderHeader(
                    name: user?.name ?? 'Provider',
                    onRefresh: _refreshPage,
                    onLogout: _logout,
                    total: total,
                    active: active,
                    paused: paused,
                  ),
                ),
                const SizedBox(height: 10),
                _AnimatedSection(
                  show: _showContent,
                  delay: 120,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: _SectionHeader(
                      title: 'Provider Tools',
                      trailing: _RefreshPill(
                        isRefreshing: _isRefreshing,
                        onTap: _refreshPage,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _AnimatedSection(
                  show: _showContent,
                  delay: 170,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: _BentoToolsGrid(
                      onStore: () => Navigator.pushNamed(
                        context,
                        AppRoutes.storeProfile,
                      ),
                      onListings: () => Navigator.pushNamed(
                        context,
                        AppRoutes.manageListings,
                      ),
                      onOrders: () => Navigator.pushNamed(
                        context,
                        AppRoutes.reservations,
                      ),
                      onNewDeal: () => Navigator.pushNamed(
                        context,
                        AppRoutes.addFood,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                _AnimatedSection(
                  show: _showContent,
                  delay: 240,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: _StorePulseCard(
                      active: active,
                      paused: paused,
                      categories: categories,
                      total: total,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                _AnimatedSection(
                  show: _showContent,
                  delay: 280,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: _ImpactAndEarningsSection(
                      earnings: totalEarnings,
                      mealsSaved: mealsSaved,
                      wasteReduced: wasteReduced,
                      co2Saved: co2Saved,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                _AnimatedSection(
                  show: _showContent,
                  delay: 330,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: _SmartInsightCard(
                      total: total,
                      active: active,
                      paused: paused,
                    ),
                  ),
                ),
                const SizedBox(height: 34),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardBackground extends StatelessWidget {
  const _DashboardBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: -120,
          right: -90,
          child: _GlowBlob(
            size: 260,
            color: AppColors.ecoLime.withValues(alpha: 0.13),
          ),
        ),
        Positioned(
          top: 260,
          left: -130,
          child: _GlowBlob(
            size: 300,
            color: AppColors.primary.withValues(alpha: 0.10),
          ),
        ),
        Positioned(
          bottom: -130,
          right: -110,
          child: _GlowBlob(
            size: 320,
            color: AppColors.primaryDark.withValues(alpha: 0.09),
          ),
        ),
      ],
    );
  }
}

class _GlowBlob extends StatelessWidget {
  final double size;
  final Color color;

  const _GlowBlob({
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}

class _BentoToolsGrid extends StatelessWidget {
  final VoidCallback onStore;
  final VoidCallback onListings;
  final VoidCallback onOrders;
  final VoidCallback onNewDeal;

  const _BentoToolsGrid({
    required this.onStore,
    required this.onListings,
    required this.onOrders,
    required this.onNewDeal,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isTablet = width >= 700;

    if (isTablet) {
      return GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 4,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 1.15,
        children: [
          _BentoTile(
            title: 'Listings',
            subtitle: 'Manage rescued deals',
            icon: Icons.edit_note_rounded,
            onTap: onListings,
            dark: true,
            large: true,
            badge: 'Core',
          ),
          _BentoTile(
            title: 'Store',
            subtitle: 'Profile settings',
            icon: Icons.storefront_outlined,
            onTap: onStore,
          ),
          _BentoTile(
            title: 'Orders',
            subtitle: 'Customer pickups',
            icon: Icons.receipt_long_outlined,
            onTap: onOrders,
            badge: 'Live',
          ),
          _BentoTile(
            title: 'New Deal',
            subtitle: 'Add rescued food',
            icon: Icons.add_rounded,
            onTap: onNewDeal,
            accent: true,
            badge: 'Fast',
          ),
        ],
      );
    }

    return SizedBox(
      height: 324,
      child: Row(
        children: [
          Expanded(
            flex: 11,
            child: Column(
              children: [
                Expanded(
                  flex: 13,
                  child: _BentoTile(
                    title: 'Listings',
                    subtitle: 'Edit, pause, and manage your rescued food deals',
                    icon: Icons.edit_note_rounded,
                    onTap: onListings,
                    dark: true,
                    large: true,
                    badge: 'Core',
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  flex: 9,
                  child: Row(
                    children: [
                      Expanded(
                        child: _BentoTile(
                          title: 'Store',
                          subtitle: 'Profile',
                          icon: Icons.storefront_outlined,
                          onTap: onStore,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _BentoTile(
                          title: 'Orders',
                          subtitle: 'Pickups',
                          icon: Icons.receipt_long_outlined,
                          onTap: onOrders,
                          badge: 'Live',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 8,
            child: _BentoTile(
              title: 'New Deal',
              subtitle: 'Add rescued food',
              icon: Icons.add_rounded,
              onTap: onNewDeal,
              accent: true,
              tall: true,
              badge: 'Fast',
            ),
          ),
        ],
      ),
    );
  }
}

class _BentoTile extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final bool dark;
  final bool accent;
  final bool large;
  final bool tall;
  final String? badge;

  const _BentoTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.dark = false,
    this.accent = false,
    this.large = false,
    this.tall = false,
    this.badge,
  });

  @override
  State<_BentoTile> createState() => _BentoTileState();
}

class _BentoTileState extends State<_BentoTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = widget.dark || widget.accent;

    return AnimatedScale(
      scale: _pressed ? 0.965 : 1,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      child: Material(
        color: AppColors.transparent,
        borderRadius: BorderRadius.circular(26),
        child: InkWell(
          onTap: widget.onTap,
          onHighlightChanged: (value) {
            if (mounted) {
              setState(() => _pressed = value);
            }
          },
          borderRadius: BorderRadius.circular(26),
          child: Ink(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              gradient: isDark
                  ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: widget.accent
                    ? [
                  AppColors.primaryDark,
                  AppColors.primaryDeep,
                ]
                    : [
                  AppColors.primaryDeep,
                  AppColors.primaryDark,
                ],
              )
                  : null,
              color: isDark ? null : AppColors.card,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: isDark
                    ? AppColors.white.withValues(alpha: 0.08)
                    : AppColors.border,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryDark.withValues(
                    alpha: isDark ? 0.18 : 0.045,
                  ),
                  blurRadius: isDark ? 22 : 14,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (isDark)
                  Positioned(
                    right: -26,
                    bottom: -26,
                    child: Icon(
                      Icons.eco_rounded,
                      size: widget.tall ? 124 : 94,
                      color: AppColors.white.withValues(alpha: 0.045),
                    ),
                  ),
                if (isDark)
                  Positioned(
                    top: -35,
                    right: -30,
                    child: Container(
                      width: 95,
                      height: 95,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.ecoLime.withValues(alpha: 0.09),
                      ),
                    ),
                  ),
                if (widget.badge != null)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: _TinyBadge(
                      text: widget.badge!,
                      dark: isDark,
                    ),
                  ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: widget.large ? 50 : 43,
                      height: widget.large ? 50 : 43,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.white.withValues(alpha: 0.14)
                            : AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark
                              ? AppColors.white.withValues(alpha: 0.07)
                              : AppColors.primary.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Icon(
                        widget.icon,
                        color: isDark ? AppColors.white : AppColors.primaryDark,
                        size: widget.large ? 26 : 22,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      widget.title,
                      style: TextStyle(
                        color: isDark ? AppColors.white : AppColors.textDark,
                        fontSize: widget.large ? 18 : 15.2,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.subtitle,
                      maxLines: widget.large ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isDark
                            ? AppColors.white.withValues(alpha: 0.68)
                            : AppColors.textMedium,
                        fontSize: 11.8,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TinyBadge extends StatelessWidget {
  final String text;
  final bool dark;

  const _TinyBadge({
    required this.text,
    required this.dark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: dark
            ? AppColors.white.withValues(alpha: 0.13)
            : AppColors.primarySoft,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: dark
              ? AppColors.white.withValues(alpha: 0.08)
              : AppColors.primary.withValues(alpha: 0.08),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: dark ? AppColors.white : AppColors.primaryDark,
          fontSize: 9.5,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _StorePulseCard extends StatelessWidget {
  final int active;
  final int paused;
  final int categories;
  final int total;

  const _StorePulseCard({
    required this.active,
    required this.paused,
    required this.categories,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final progress = total == 0
        ? 0.10
        : (active / total).clamp(0.10, 1.0).toDouble();

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 24, 16, 17),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryDeep,
            AppColors.primaryDark,
          ],
        ),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: AppColors.white.withValues(alpha: 0.08),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.19),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: -34,
            top: -20,
            child: Icon(
              Icons.eco_rounded,
              size: 124,
              color: AppColors.white.withValues(alpha: 0.04),
            ),
          ),
          Positioned(
            right: 2,
            top: 0,
            child: _LiveChip(
              label: active > 0 ? 'Store Active' : 'Needs Deal',
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 2, top: 2, right: 4),
                child: Row(
                  children: [
                    _PulseRing(progress: progress, value: active),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 92),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Store Pulse',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.white,
                                fontSize: 16.5,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.25,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              total == 0
                                  ? 'Waiting for your first deal.'
                                  : '$active active deal${active == 1 ? '' : 's'} moving today.',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.white.withValues(alpha: 0.68),
                                fontSize: 11.7,
                                height: 1.25,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 17),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: progress),
                duration: const Duration(milliseconds: 850),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: value,
                      minHeight: 7,
                      backgroundColor: AppColors.white.withValues(alpha: 0.12),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.ecoLime,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _PulseMetric(
                      label: 'Paused',
                      value: paused,
                      icon: Icons.pause_rounded,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _PulseMetric(
                      label: 'Types',
                      value: categories,
                      icon: Icons.category_outlined,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _PulseMetric(
                      label: 'Total',
                      value: total,
                      icon: Icons.inventory_2_outlined,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ImpactAndEarningsSection extends StatelessWidget {
  final double earnings;
  final int mealsSaved;
  final double wasteReduced;
  final double co2Saved;

  const _ImpactAndEarningsSection({
    required this.earnings,
    required this.mealsSaved,
    required this.wasteReduced,
    required this.co2Saved,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isTablet = width >= 700;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryDeep,
            AppColors.primaryDark,
          ],
        ),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: AppColors.white.withValues(alpha: 0.08),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.16),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -28,
            top: -30,
            child: Icon(
              Icons.insights_rounded,
              size: 140,
              color: AppColors.white.withValues(alpha: 0.035),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.white.withValues(alpha: 0.07),
                      ),
                    ),
                    child: const Icon(
                      Icons.insights_rounded,
                      color: AppColors.ecoLime,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Impact & Earnings',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Your rescued food is creating real value.',
                          style: TextStyle(
                            color: AppColors.white.withValues(alpha: 0.65),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              GridView.count(
                crossAxisCount: isTablet ? 4 : 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: isTablet ? 1.25 : 1.18,
                children: [
                  _ImpactCard(
                    title: 'Total Earnings',
                    value: '₺${earnings.toStringAsFixed(0)}',
                    icon: Icons.payments_rounded,
                    highlighted: true,
                  ),
                  _ImpactCard(
                    title: 'Meals Saved',
                    value: '$mealsSaved',
                    icon: Icons.restaurant_rounded,
                  ),
                  _ImpactCard(
                    title: 'Waste Reduced',
                    value: '${wasteReduced.toStringAsFixed(1)} kg',
                    icon: Icons.eco_rounded,
                  ),
                  _ImpactCard(
                    title: 'CO₂ Saved',
                    value: '${co2Saved.toStringAsFixed(1)} kg',
                    icon: Icons.cloud_done_rounded,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ImpactCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final bool highlighted;

  const _ImpactCard({
    required this.title,
    required this.value,
    required this.icon,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.96, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (context, scale, child) {
        return Transform.scale(
          scale: scale,
          child: child,
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: highlighted
              ? AppColors.ecoLime.withValues(alpha: 0.14)
              : AppColors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: highlighted
                ? AppColors.ecoLime.withValues(alpha: 0.18)
                : AppColors.white.withValues(alpha: 0.06),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                color: highlighted ? AppColors.white : AppColors.ecoLime,
                size: 22,
              ),
            ),
            const Spacer(),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 20,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.65),
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveChip extends StatelessWidget {
  final String label;

  const _LiveChip({
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: AppColors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Row(
        children: [
          const _PulseDot(),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 9.8,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _PulseDot extends StatefulWidget {
  const _PulseDot();

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final scale = 1 + (_controller.value * 0.65);
        final opacity = 1 - _controller.value;

        return SizedBox(
          width: 9,
          height: 9,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform.scale(
                scale: scale,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.ecoLime.withValues(alpha: opacity * 0.35),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Container(
                width: 5,
                height: 5,
                decoration: const BoxDecoration(
                  color: AppColors.ecoLime,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PulseRing extends StatelessWidget {
  final double progress;
  final int value;

  const _PulseRing({
    required this.progress,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: progress),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, animatedProgress, child) {
        return SizedBox(
          width: 48,
          height: 48,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 48,
                height: 48,
                child: CircularProgressIndicator(
                  value: animatedProgress,
                  strokeWidth: 5,
                  strokeCap: StrokeCap.round,
                  backgroundColor: AppColors.white.withValues(alpha: 0.13),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.ecoLime,
                  ),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$value',
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 14.5,
                      height: 1,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'LIVE',
                    style: TextStyle(
                      color: AppColors.white.withValues(alpha: 0.65),
                      fontSize: 7.5,
                      height: 1,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PulseMetric extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;

  const _PulseMetric({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.white.withValues(alpha: 0.82),
            size: 15,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.62),
                fontSize: 10.2,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            '$value',
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 13.2,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _SmartInsightCard extends StatelessWidget {
  final int total;
  final int active;
  final int paused;

  const _SmartInsightCard({
    required this.total,
    required this.active,
    required this.paused,
  });

  @override
  Widget build(BuildContext context) {
    final String title;
    final String text;
    final IconData icon;

    // simple advice based on listing status
    if (total == 0) {
      title = 'No listings yet';
      text = 'Use New Deal to publish your first rescued food listing.';
      icon = Icons.add_business_rounded;
    } else if (active == 0) {
      title = 'Your store needs a live deal';
      text = 'Activate one listing so customers can see your store.';
      icon = Icons.visibility_off_outlined;
    } else if (paused > active) {
      title = 'More deals are paused than live';
      text = 'Reactivate your best items to increase today’s pickup chance.';
      icon = Icons.trending_up_rounded;
    } else {
      title = 'Your store is active';
      text = 'Your active listings are visible to nearby customers.';
      icon = Icons.verified_rounded;
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  AppColors.primaryDark,
                  AppColors.primaryDeep,
                ],
              ),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryDark.withValues(alpha: 0.16),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: AppColors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: ProviderInsightCard(
              title: title,
              text: text,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final Widget trailing;

  const _SectionHeader({
    required this.title,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: ProviderSectionTitle(title)),
        trailing,
      ],
    );
  }
}

class _RefreshPill extends StatelessWidget {
  final bool isRefreshing;
  final Future<void> Function() onTap;

  const _RefreshPill({
    required this.isRefreshing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primarySoft,
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        onTap: isRefreshing ? null : onTap,
        borderRadius: BorderRadius.circular(99),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          child: Row(
            children: [
              AnimatedRotation(
                turns: isRefreshing ? 1 : 0,
                duration: const Duration(milliseconds: 650),
                child: const Icon(
                  Icons.refresh_rounded,
                  size: 16,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                isRefreshing ? 'Updating' : 'Refresh',
                style: const TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimatedSection extends StatelessWidget {
  final Widget child;
  final bool show;
  final int delay;

  const _AnimatedSection({
    required this.child,
    required this.show,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: show ? 1 : 0),
      duration: Duration(milliseconds: 420 + delay),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        final safeValue = value.clamp(0.0, 1.0);

        return Opacity(
          opacity: safeValue,
          child: Transform.translate(
            offset: Offset(0, 18 * (1 - safeValue)),
            child: Transform.scale(
              scale: 0.985 + (0.015 * safeValue),
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }
}