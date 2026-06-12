import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/services/sound_service.dart';
import '../../core/theme/app_colors.dart';
import '../../logic/providers/auth_provider.dart';
import '../../logic/providers/food_provider.dart';
import '../../logic/providers/order_provider.dart';
import '../../models/food_item_model.dart';
import '../../models/order_model.dart';
import '../../widgets/empty_state_widget.dart';

class ReservationsPage extends StatefulWidget {
  const ReservationsPage({super.key});

  @override
  State<ReservationsPage> createState() => _ReservationsPageState();
}

class _ReservationsPageState extends State<ReservationsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadData();
    });
  }

  Future<void> _loadData() async {
    await Future.wait([
      context.read<OrderProvider>().loadAllOrders(),
      context.read<FoodProvider>().loadFoods(),
    ]);
  }

  Future<void> _refreshWithSound() async {
    await SoundService.play('click.mp3');

    if (!mounted) return;

    await _loadData();
  }

  Future<void> _goBack() async {
    await SoundService.play('swipe.mp3');

    if (!mounted) return;

    Navigator.pop(context);
  }

  FoodItem? _foodForOrder(List<FoodItem> foods, OrderModel order) {
    try {
      return foods.firstWhere((food) => food.id == order.foodItemId);
    } catch (_) {
      return null;
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return AppColors.success;
      case 'confirmed':
        return AppColors.primary;
      case 'cancelled':
      case 'canceled':
        return AppColors.error;
      case 'pending':
        return AppColors.warning;
      default:
        return AppColors.primary;
    }
  }

  Future<void> _updateStatus(OrderModel order, String status) async {
    if (order.id == null) return;

    await context.read<OrderProvider>().updateOrderStatusAsAdmin(
      order.id!,
      status,
    );

    await SoundService.play('notification.mp3');

    if (!mounted) return;

    _showSnack('Reservation marked as $status');
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(18),
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();
    final foodProvider = context.watch<FoodProvider>();
    final authProvider = context.watch<AuthProvider>();

    final currentUser = authProvider.currentUser;

    final providerFoods = currentUser?.id == null
        ? <FoodItem>[]
        : foodProvider.foods
        .where((food) => food.providerId == currentUser!.id)
        .toList();

    final providerFoodIds = providerFoods.map((food) => food.id).toSet();

    final reservations = orderProvider.orders.where((order) {
      return providerFoodIds.contains(order.foodItemId);
    }).toList();

    final pending = reservations
        .where((order) => order.status.toLowerCase() == 'pending')
        .length;

    final confirmed = reservations
        .where((order) => order.status.toLowerCase() == 'confirmed')
        .length;

    final isLoading = orderProvider.isLoading || foodProvider.isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshWithSound,
          color: AppColors.primary,
          backgroundColor: AppColors.background,
          child: isLoading
              ? const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          )
              : CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _ReservationsHeader(
                  total: reservations.length,
                  pending: pending,
                  confirmed: confirmed,
                  onBack: _goBack,
                  onRefresh: _refreshWithSound,
                ),
              ),
              if (reservations.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _PremiumEmptyReservations(
                    onRefresh: _refreshWithSound,
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                  sliver: SliverList.separated(
                    itemCount: reservations.length,
                    separatorBuilder: (_, __) =>
                    const SizedBox(height: 16),
                    itemBuilder: (_, index) {
                      final order = reservations[index];
                      final food = _foodForOrder(providerFoods, order);

                      return _ReservationCard(
                        order: order,
                        foodTitle: food?.title ?? 'Food item',
                        foodCategory: food?.category ?? 'Listing',
                        imagePath: food?.imagePath,
                        statusColor: _statusColor(order.status),
                        onConfirm: order.status.toLowerCase() == 'pending'
                            ? () => _updateStatus(order, 'Confirmed')
                            : () async {},

                        onComplete: order.status.toLowerCase() == 'confirmed'
                            ? () => _updateStatus(order, 'Completed')
                            : () async {},

                        onCancel: (order.status.toLowerCase() == 'pending' ||
                            order.status.toLowerCase() == 'confirmed')
                            ? () => _updateStatus(order, 'Cancelled')
                            : () async {},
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

class _ReservationsHeader extends StatelessWidget {
  final int total;
  final int pending;
  final int confirmed;
  final Future<void> Function() onBack;
  final Future<void> Function() onRefresh;

  const _ReservationsHeader({
    required this.total,
    required this.pending,
    required this.confirmed,
    required this.onBack,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      decoration: BoxDecoration(
        gradient: AppColors.mainGradient,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(34),
          bottomRight: Radius.circular(34),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.greenShadow,
            blurRadius: 26,
            offset: const Offset(0, 13),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned(
            top: -48,
            right: -38,
            child: _GlowCircle(size: 138, opacity: 0.08),
          ),
          const Positioned(
            bottom: -54,
            left: -34,
            child: _GlowCircle(size: 112, opacity: 0.055),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _HeaderIconButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    onTap: onBack,
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Reservations',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 31,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.8,
                      ),
                    ),
                  ),
                  _HeaderIconButton(
                    icon: Icons.refresh_rounded,
                    onTap: onRefresh,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha:0.09),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: AppColors.white.withValues(alpha:0.13)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 55,
                      height: 55,
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha:0.12),
                        borderRadius: BorderRadius.circular(19),
                      ),
                      child: const Icon(
                        Icons.receipt_long_outlined,
                        color: AppColors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'Review customer reservations and update pickup status.',
                        style: TextStyle(
                          color: AppColors.white.withValues(alpha:0.82),
                          fontSize: 14.5,
                          height: 1.45,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _HeaderStatCard(
                      title: 'Total',
                      value: '$total',
                      icon: Icons.receipt_long_outlined,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _HeaderStatCard(
                      title: 'Pending',
                      value: '$pending',
                      icon: Icons.schedule_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _HeaderStatCard(
                      title: 'Confirmed',
                      value: '$confirmed',
                      icon: Icons.verified_rounded,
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

class _PremiumEmptyReservations extends StatelessWidget {
  final Future<void> Function() onRefresh;

  const _PremiumEmptyReservations({
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 38, 18, 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          const EmptyStateWidget(
            icon: Icons.receipt_long_outlined,
            title: 'No reservations yet',
            subtitle:
            'Customer reservations for your active listings will appear here.',
          ),
          const SizedBox(height: 16),
          const _ProviderTipCard(),
          const SizedBox(height: 16),
          _RefreshReservationsButton(onTap: onRefresh),
        ],
      ),
    );
  }
}

class _ProviderTipCard extends StatelessWidget {
  const _ProviderTipCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.ecoLimeSoft,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primary.withValues(alpha:0.10)),
        boxShadow: [
          BoxShadow(
            color: AppColors.greenShadow.withValues(alpha:0.35),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha:0.10),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.lightbulb_outline_rounded,
              color: AppColors.primaryDark,
              size: 24,
            ),
          ),
          const SizedBox(width: 13),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Provider tip',
                  style: TextStyle(
                    color: AppColors.textDark,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Keep listings active, use clear photos, and update pickup times to receive more reservations.',
                  style: TextStyle(
                    color: AppColors.textMedium,
                    fontSize: 12.7,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RefreshReservationsButton extends StatelessWidget {
  final Future<void> Function() onTap;

  const _RefreshReservationsButton({
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primaryDark,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          height: 56,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: AppColors.greenShadow,
                blurRadius: 18,
                offset: const Offset(0, 9),
              ),
            ],
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.refresh_rounded, color: AppColors.white, size: 22),
              SizedBox(width: 9),
              Text(
                'Refresh reservations',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 15,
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

class _ReservationCard extends StatelessWidget {
  final OrderModel order;
  final String foodTitle;
  final String foodCategory;
  final String? imagePath;
  final Color statusColor;
  final Future<void> Function() onConfirm;
  final Future<void> Function() onComplete;
  final Future<void> Function() onCancel;

  const _ReservationCard({
    required this.order,
    required this.foodTitle,
    required this.foodCategory,
    required this.imagePath,
    required this.statusColor,
    required this.onConfirm,
    required this.onComplete,
    required this.onCancel,
  });

  bool _hasValidImage() {
    if (imagePath == null) return false;
    final path = imagePath!.trim();
    if (path.isEmpty) return false;
    return File(path).existsSync();
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = _hasValidImage();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: AppColors.primary.withValues(alpha:0.10),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.greenShadow.withValues(alpha:0.45),
            blurRadius: 22,
            offset: const Offset(0, 11),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ReservationImage(
                imagePath: imagePath,
                hasImage: hasImage,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _StatusBadge(label: order.status, color: statusColor),
                    const SizedBox(height: 9),
                    Text(
                      foodTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.25,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$foodCategory • Quantity: ${order.quantity}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textMedium,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Reserved by User #${order.userId}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textLight,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      order.createdAt,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textLight,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: _CardActionButton(
                  label: 'Confirm',
                  icon: Icons.check_circle_outline_rounded,
                  color: AppColors.primary,
                  filled: true,
                  onTap: onConfirm,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _CardActionButton(
                  label: 'Complete',
                  icon: Icons.done_all_rounded,
                  color: AppColors.success,
                  onTap: onComplete,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _CardActionButton(
                  label: 'Cancel',
                  icon: Icons.close_rounded,
                  color: AppColors.error,
                  onTap: onCancel,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReservationImage extends StatelessWidget {
  final String? imagePath;
  final bool hasImage;

  const _ReservationImage({
    required this.imagePath,
    required this.hasImage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 68,
      height: 72,
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.primary.withValues(alpha:0.10),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.greenShadow.withValues(alpha:0.35),
            blurRadius: 14,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: hasImage
            ? Image.file(
          File(imagePath!),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
          const _ReservationImageFallback(),
        )
            : const _ReservationImageFallback(),
      ),
    );
  }
}

class _ReservationImageFallback extends StatelessWidget {
  const _ReservationImageFallback();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: AppColors.softGradient,
      ),
      child: Center(
        child: Icon(
          Icons.fastfood_outlined,
          color: AppColors.primaryDark,
          size: 28,
        ),
      ),
    );
  }
}

class _CardActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final Future<void> Function() onTap;
  final bool filled;

  const _CardActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? color : color.withValues(alpha:0.10),
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: SizedBox(
          height: 54,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: filled ? AppColors.white : color,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: filled ? AppColors.white : color,
                  fontWeight: FontWeight.w900,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderStatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _HeaderStatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha:0.105),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.white.withValues(alpha:0.14),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha:0.08),
            blurRadius: 18,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.white.withValues(alpha:0.9), size: 18),
          const SizedBox(height: 7),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 20,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            style: TextStyle(
              color: AppColors.white.withValues(alpha:0.68),
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusBadge({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha:0.11),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withValues(alpha:0.13)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w900,
          fontSize: 11.5,
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final Future<void> Function() onTap;

  const _HeaderIconButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white.withValues(alpha:0.13),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(
            icon,
            color: AppColors.white,
            size: 21,
          ),
        ),
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  final double size;
  final double opacity;

  const _GlowCircle({
    required this.size,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha:opacity),
        shape: BoxShape.circle,
      ),
    );
  }
}