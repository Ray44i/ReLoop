import 'package:flutter/material.dart';
import 'package:reloop/core/theme/app_colors.dart';

import 'order_details_sheet.dart';
import 'order_helpers.dart';

class OrderCard extends StatelessWidget {
  final String orderCode;
  final String title;
  final String subtitle;
  final String? imagePath;
  final int quantity;
  final String dateText;
  final String status;
  final Color statusColor;
  final IconData statusIcon;
  final String totalPrice;
  final String unitPrice;
  final bool showCancelButton;
  final VoidCallback? onCancel;

  const OrderCard({
    super.key,
    required this.orderCode,
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.quantity,
    required this.dateText,
    required this.status,
    required this.statusColor,
    required this.statusIcon,
    required this.totalPrice,
    required this.unitPrice,
    this.showCancelButton = false,
    this.onCancel,
  });

  // open order details bottom sheet
  void _showDetails(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.transparent,
      isScrollControlled: true,
      builder: (_) => OrderDetailsSheet(
        orderCode: orderCode,
        title: title,
        quantity: quantity,
        dateText: dateText,
        status: status,
        statusColor: statusColor,
        statusIcon: statusIcon,
        totalPrice: totalPrice,
        unitPrice: unitPrice,
        imagePath: imagePath,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.96, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: child,
        );
      },

      child: PressableCard(
        onTap: () => _showDetails(context),

        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                AppColors.white,
                AppColors.backgroundSoft,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: AppColors.borderSoft,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow.withValues(alpha: 0.62),
                blurRadius: 28,
                spreadRadius: -6,
                offset: const Offset(0, 16),
              ),

              // colored glow based on order status
              BoxShadow(
                color: statusColor.withValues(alpha: 0.10),
                blurRadius: 26,
                offset: const Offset(0, 8),
              ),
            ],
          ),

          child: Column(
            children: [
              Row(
                children: [
                  // order food image
                  OrderImage(
                    imagePath: imagePath,
                    size: 86,
                  ),

                  const SizedBox(width: 14),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        _PremiumStatusBadge(
                          status: status,
                          color: statusColor,
                          icon: statusIcon,
                        ),

                        const SizedBox(height: 16),

                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textDark,
                            letterSpacing: 0.8,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.7,
                            height: 1.35,
                            color: AppColors.textMedium,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  // price section
                  Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding:
                        const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius:
                          BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.primaryDark
                                .withValues(alpha: 0.05),
                          ),
                        ),
                        child: Text(
                          totalPrice,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        unitPrice,
                        style: const TextStyle(
                          fontSize: 10.8,
                          color: AppColors.textMedium,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 15),

              // quantity and date section
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primaryMist,
                      AppColors.primarySoft.withValues(alpha: 0.45),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius:
                  BorderRadius.circular(25),
                  border: Border.all(
                    color: AppColors.white.withValues(alpha: 0.65),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.shopping_bag_outlined,
                      color: AppColors.primaryDark,
                      size: 19,
                    ),

                    const SizedBox(width: 7),

                    Text(
                      'Qty $quantity',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: AppColors.textDark,
                      ),
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: Text(
                        dateText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.4,
                          color: AppColors.textMedium,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),

                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.primaryDark,
                        borderRadius:
                        BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryDark
                                .withValues(alpha: 0.32),
                            blurRadius: 14,
                            offset: const Offset(0, 7),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_forward_rounded,
                        color: AppColors.white,
                        size: 25,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 13),

              // bottom order code section
              Row(
                children: [
                  const Icon(
                    Icons.receipt_long_rounded,
                    color: AppColors.primaryDark,
                    size: 21,
                  ),

                  const SizedBox(width: 8),

                  Text(
                    orderCode,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: AppColors.textDark,
                    ),
                  ),

                  const Spacer(),

                  const Text(
                    'View Details',
                    style: TextStyle(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w900,
                    ),
                  ),

                  const SizedBox(width: 4),

                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.primaryDark,
                  ),
                ],
              ),

              // cancel order button only for pending orders
              if (showCancelButton) ...[
                const SizedBox(height: 14),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: onCancel,
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 20,
                    ),
                    label: const Text('Cancel Order'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: BorderSide(
                        color: AppColors.error
                            .withValues(alpha: 0.45),
                      ),
                      backgroundColor:
                      AppColors.white.withValues(alpha: 0.78),
                      padding:
                      const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(18),
                      ),
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PremiumStatusBadge extends StatelessWidget {
  final String status;
  final Color color;
  final IconData icon;

  const _PremiumStatusBadge({
    required this.status,
    required this.color,
    required this.icon,
  });

  bool get _isPending =>
      status.toLowerCase().trim() == 'pending';

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: color.withValues(alpha: 0.16),
        ),
      ),

      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // animate pending status icon
          _isPending
              ? TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.86, end: 1),
            duration:
            const Duration(milliseconds: 850),
            curve: Curves.easeInOut,
            builder: (context, value, child) {
              return Transform.scale(
                scale: value,
                child: child,
              );
            },
            child: Icon(
              icon,
              size: 14,
              color: color,
            ),
          )
              : Icon(
            icon,
            size: 14,
            color: color,
          ),

          const SizedBox(width: 5),

          Text(
            formatOrderStatus(status),
            style: TextStyle(
              color: color,
              fontSize: 11.4,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}