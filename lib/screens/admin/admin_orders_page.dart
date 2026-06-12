import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../core/services/sound_service.dart';
import '../../core/theme/app_colors.dart';
import '../../logic/providers/food_provider.dart';
import '../../logic/providers/order_provider.dart';
import '../../models/order_model.dart';
import '../../widgets/admin/admin_orders_widgets.dart';

class AdminOrdersPage extends StatefulWidget {
  const AdminOrdersPage({super.key});

  @override
  State<AdminOrdersPage> createState() => _AdminOrdersPageState();
}

class _AdminOrdersPageState extends State<AdminOrdersPage> {
  String selectedFilter = 'All';

  @override
  void initState() {
    super.initState();

    // Load all food and order data after the page is initialized.
    Future.microtask(_refreshPage);
  }

  Future<void> _refreshPage() async {
    if (!mounted) return;

    final foodProvider = context.read<FoodProvider>();
    final orderProvider = context.read<OrderProvider>();

    await foodProvider.loadFoods();
    await orderProvider.loadAllOrders();
  }

  Future<void> _refreshWithSound() async {
    await SoundService.play('click.mp3');

    if (!mounted) return;
    await _refreshPage();
  }

  Future<void> _goBack() async {
    await SoundService.play('swipe.mp3');

    if (!mounted) return;
    Navigator.pop(context);
  }

  Future<void> _changeFilter(String value) async {
    if (selectedFilter == value) return;

    await SoundService.play('click.mp3');

    if (!mounted) return;
    setState(() => selectedFilter = value);
  }

  // Admin can update active orders to completed or cancelled.
  Future<void> _updateStatus(OrderModel order, String newStatus) async {
    if (order.id == null) return;

    await context.read<OrderProvider>().updateOrderStatusAsAdmin(
      order.id!,
      newStatus,
    );

    await SoundService.play('notification.mp3');

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Order status updated to $newStatus'),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  // Groups pending and confirmed orders under the same filter for easier review.
  List<OrderModel> _applyFilter(List<OrderModel> orders) {
    if (selectedFilter == 'All') return orders;

    if (selectedFilter == 'Pending') {
      return orders.where((order) {
        final status = order.status.toLowerCase();

        return status == 'pending' || status == 'confirmed';
      }).toList();
    }

    return orders.where((order) {
      return order.status.toLowerCase() == selectedFilter.toLowerCase();
    }).toList();
  }

  String _formatOrderDate(String createdAt) {
    try {
      return DateFormat('dd MMM • hh:mm a').format(
        DateTime.parse(createdAt),
      );
    } catch (_) {
      return 'Unknown date';
    }
  }

  bool _canAdminUpdateOrder(String status) {
    final lowerStatus = status.toLowerCase();

    return lowerStatus == 'pending' || lowerStatus == 'confirmed';
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();
    final foodProvider = context.watch<FoodProvider>();

    final allOrders = orderProvider.orders;
    final filteredOrders = _applyFilter(allOrders);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshWithSound,
          color: AppColors.primary,
          child: orderProvider.isLoading
              ? const Center(
            child: CircularProgressIndicator(
              color: AppColors.primary,
            ),
          )
              : CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: AdminOrdersHeader(
                  totalOrders: allOrders.length,
                  onBack: _goBack,
                  onRefresh: _refreshWithSound,
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                sliver: SliverToBoxAdapter(
                  child: AdminOrderFilterBar(
                    selectedStatus: selectedFilter,
                    onChanged: _changeFilter,
                  ),
                ),
              ),
              if (filteredOrders.isEmpty)
                const SliverPadding(
                  padding: EdgeInsets.fromLTRB(16, 10, 16, 20),
                  sliver: SliverToBoxAdapter(
                    child: AdminOrderEmptyState(),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                  sliver: SliverList.builder(
                    itemCount: filteredOrders.length,
                    itemBuilder: (context, index) {
                      final order = filteredOrders[index];
                      final food =
                      foodProvider.getFoodById(order.foodItemId);
                      final canUpdate =
                      _canAdminUpdateOrder(order.status);

                      return AdminOrderCard(
                        title: food?.title ?? 'Deleted Item',
                        subtitle: food != null
                            ? '${food.category} • Qty: ${order.quantity}'
                            : 'Food details unavailable',
                        status: order.status,
                        date: _formatOrderDate(order.createdAt),
                        onComplete: canUpdate
                            ? () => _updateStatus(order, 'Completed')
                            : null,
                        onCancel: canUpdate
                            ? () => _updateStatus(order, 'Cancelled')
                            : null,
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