import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../logic/providers/auth_provider.dart';
import '../../logic/providers/food_provider.dart';
import '../../logic/providers/order_provider.dart';
import '../../models/order_model.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/orders/order_card.dart';
import '../../widgets/orders/order_helpers.dart';
import '../../widgets/orders/orders_header.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  bool _pageLoading = true;
  bool _showHistory = false;

  @override
  void initState() {
    super.initState();

    // load user orders when page opens
    Future.microtask(_loadPage);
  }

  Future<void> _loadPage() async {
    if (!mounted) return;

    setState(() => _pageLoading = true);

    final currentUser =
        context.read<AuthProvider>().currentUser;

    await context.read<FoodProvider>().loadFoods();

    if (!mounted) return;

    if (currentUser?.id != null) {
      await context
          .read<OrderProvider>()
          .loadOrders(currentUser!.id!);
    }

    if (!mounted) return;

    setState(() => _pageLoading = false);
  }

  // generate simple order reference code
  String _orderCode(OrderModel order) {
    return '#RL-${(order.id ?? 0).toString().padLeft(4, '0')}';
  }

  // confirm order cancellation before updating status
  Future<void> _confirmCancelOrder(
      OrderModel order,
      ) async {
    final authProvider =
    context.read<AuthProvider>();

    final orderProvider =
    context.read<OrderProvider>();

    final userId =
        authProvider.currentUser?.id;

    if (userId == null || order.id == null) {
      return;
    }

    final shouldCancel =
    await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor:
          AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(24),
          ),
          title: const Text(
            'Cancel order?',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: AppColors.textDark,
            ),
          ),
          content: const Text(
            'This order will be marked as cancelled. You will still see it in your order history.',
            style: TextStyle(
              color: AppColors.textMedium,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
          actionsPadding:
          const EdgeInsets.fromLTRB(
            16,
            0,
            16,
            16,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              child: const Text(
                'Keep Order',
                style: TextStyle(
                  color:
                  AppColors.primaryDark,
                  fontWeight:
                  FontWeight.w800,
                ),
              ),
            ),
            ElevatedButton(
              style:
              ElevatedButton.styleFrom(
                backgroundColor:
                AppColors.error,
                foregroundColor:
                Colors.white,
                elevation: 0,
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                shape:
                RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(
                    14,
                  ),
                ),
              ),
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              child: const Text(
                'Cancel Order',
                style: TextStyle(
                  fontWeight:
                  FontWeight.w900,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (shouldCancel != true) return;

    await orderProvider.cancelOrder(
      order: order,
      userId: userId,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Order cancelled successfully',
        ),
        backgroundColor:
        AppColors.primaryDark,
        behavior:
        SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius:
          BorderRadius.circular(16),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser =
        context.watch<AuthProvider>().currentUser;

    final orderProvider =
    context.watch<OrderProvider>();

    final foodProvider =
    context.watch<FoodProvider>();

    final allOrders = orderProvider.orders;

    // active orders still in progress
    final activeOrders =
    allOrders.where((order) {
      final status =
      order.status.toLowerCase().trim();

      return status == 'pending' ||
          status == 'confirmed';
    }).toList();

    // completed and cancelled orders
    final historyOrders =
    allOrders.where((order) {
      final status =
      order.status.toLowerCase().trim();

      return status == 'completed' ||
          status == 'cancelled';
    }).toList();

    final visibleOrders = _showHistory
        ? historyOrders
        : activeOrders;

    return Scaffold(
      backgroundColor:
      const Color(0xFFF5F7F3),
      body: Stack(
        children: [
          const _SoftOrdersBackground(),
          Column(
            children: [
              OrdersHeader(
                orderCount:
                visibleOrders.length,
                isHistory: _showHistory,
              ),

              Padding(
                padding:
                const EdgeInsets.fromLTRB(
                  18,
                  14,
                  18,
                  0,
                ),
                child: Container(
                  padding:
                  const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: Colors.white
                        .withValues(alpha: 0.75),
                    borderRadius:
                    BorderRadius.circular(
                      22,
                    ),
                    border: Border.all(
                      color:
                      AppColors.borderSoft,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child:
                        _OrdersTabButton(
                          label: 'Active',
                          selected:
                          !_showHistory,
                          onTap: () {
                            setState(() {
                              _showHistory =
                              false;
                            });
                          },
                        ),
                      ),

                      const SizedBox(width: 8),

                      Expanded(
                        child:
                        _OrdersTabButton(
                          label: 'History',
                          selected:
                          _showHistory,
                          onTap: () {
                            setState(() {
                              _showHistory =
                              true;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Expanded(
                child:
                currentUser?.id == null
                    ? const Center(
                  child: Text(
                    'Please sign in to view orders.',
                    style:
                    TextStyle(
                      color:
                      AppColors
                          .textMedium,
                      fontWeight:
                      FontWeight
                          .w700,
                    ),
                  ),
                )
                    : _pageLoading ||
                    orderProvider
                        .isLoading
                    ? const Center(
                  child:
                  CircularProgressIndicator(
                    color:
                    AppColors
                        .primaryDark,
                  ),
                )
                    : visibleOrders
                    .isEmpty
                    ? EmptyStateWidget(
                  icon: _showHistory
                      ? Icons
                      .history_rounded
                      : Icons
                      .receipt_long_outlined,
                  title: _showHistory
                      ? 'No history yet'
                      : 'No active orders',
                  subtitle: _showHistory
                      ? 'Completed and cancelled orders will appear here.'
                      : 'Start exploring and save your first food deal.',
                )
                    : RefreshIndicator(
                  color: AppColors
                      .primaryDark,
                  onRefresh:
                  _loadPage,
                  child:
                  ListView.builder(
                    physics:
                    const BouncingScrollPhysics(),
                    padding:
                    EdgeInsets.fromLTRB(
                      18,
                      18,
                      18,
                      visibleOrders
                          .length <=
                          1
                          ? 180
                          : 240,
                    ),
                    itemCount:
                    visibleOrders
                        .length,
                    itemBuilder:
                        (
                        context,
                        index,
                        ) {
                      final order =
                      visibleOrders[
                      index];

                      final food =
                      foodProvider
                          .getFoodById(
                        order
                            .foodItemId,
                      );

                      final unitPrice =
                          food?.discountedPrice ??
                              0.0;

                      final totalPrice =
                          unitPrice *
                              order
                                  .quantity;

                      // allow cancellation only for pending orders
                      final canCancel =
                          !_showHistory &&
                              order.status
                                  .toLowerCase() ==
                                  'pending';

                      return _AnimatedOrderItem(
                        index:
                        index,
                        child:
                        Padding(
                          padding:
                          const EdgeInsets.only(
                            bottom:
                            18,
                          ),
                          child:
                          OrderCard(
                            orderCode:
                            _orderCode(
                              order,
                            ),
                            title:
                            food?.title ??
                                'Food item',
                            subtitle:
                            food !=
                                null
                                ? '${food.category} • Pick up by ${food.expiryTime}'
                                : 'Food details are loading',
                            imagePath:
                            food?.imagePath,
                            quantity:
                            order.quantity,
                            dateText:
                            formatOrderDate(
                              order
                                  .createdAt,
                            ),
                            status:
                            order
                                .status,
                            statusColor:
                            orderStatusColor(
                              order
                                  .status,
                            ),
                            statusIcon:
                            orderStatusIcon(
                              order
                                  .status,
                            ),
                            totalPrice:
                            food !=
                                null
                                ? '\$${totalPrice.toStringAsFixed(2)}'
                                : '-',
                            unitPrice:
                            food !=
                                null
                                ? '\$${unitPrice.toStringAsFixed(2)} each'
                                : '',
                            showCancelButton:
                            canCancel,
                            onCancel:
                                () => _confirmCancelOrder(
                              order,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrdersTabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _OrdersTabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration:
        const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding:
        const EdgeInsets.symmetric(
          vertical: 13,
        ),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primaryDark
              : Colors.transparent,
          borderRadius:
          BorderRadius.circular(18),
          boxShadow: selected
              ? [
            BoxShadow(
              color: AppColors
                  .primaryDark
                  .withValues(
                alpha: 0.18,
              ),
              blurRadius: 16,
              offset:
              const Offset(0, 8),
            ),
          ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected
                ? Colors.white
                : AppColors.textDark,
            fontWeight: FontWeight.w900,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

class _SoftOrdersBackground
    extends StatelessWidget {
  const _SoftOrdersBackground();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: 280,
            right: -70,
            child: _GlowBlob(
              size: 210,
              color: AppColors.primarySoft
                  .withValues(alpha: 0.42),
            ),
          ),
          Positioned(
            top: 520,
            left: -90,
            child: _GlowBlob(
              size: 190,
              color: AppColors.ecoLimeSoft
                  .withValues(alpha: 0.34),
            ),
          ),
          Positioned(
            bottom: 70,
            right: -50,
            child: _GlowBlob(
              size: 170,
              color: AppColors.primaryMist
                  .withValues(alpha: 0.55),
            ),
          ),
        ],
      ),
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
        boxShadow: [
          BoxShadow(
            color:
            color.withValues(alpha: 0.55),
            blurRadius: 55,
            spreadRadius: 18,
          ),
        ],
      ),
    );
  }
}

class _AnimatedOrderItem
    extends StatelessWidget {
  final Widget child;
  final int index;

  const _AnimatedOrderItem({
    required this.child,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration:
      Duration(milliseconds: 430 + (index * 75)),
      curve: Curves.easeOutCubic,
      builder: (
          context,
          value,
          child,
          ) {
        return Transform.translate(
          offset: Offset(
            0,
            30 * (1 - value),
          ),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}