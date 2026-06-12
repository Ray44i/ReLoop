import 'package:flutter/material.dart';
import 'package:reloop/core/theme/app_colors.dart';

import 'order_helpers.dart';

class OrderDetailsSheet extends StatelessWidget {
  final String orderCode;
  final String title;
  final int quantity;
  final String dateText;
  final String status;
  final Color statusColor;
  final IconData statusIcon;
  final String totalPrice;
  final String unitPrice;
  final String? imagePath;

  const OrderDetailsSheet({
    super.key,
    required this.orderCode,
    required this.title,
    required this.quantity,
    required this.dateText,
    required this.status,
    required this.statusColor,
    required this.statusIcon,
    required this.totalPrice,
    required this.unitPrice,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.92, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 34 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: SafeArea(
        top: false,
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.82,
          ),
          padding: EdgeInsets.fromLTRB(
            22,
            14,
            22,
            bottomInset + 20,
          ),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(36),
            ),
          ),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.borderSoft,
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ImageWithGlow(imagePath: imagePath),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Order Details',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textDark,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            orderCode,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textMedium,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: _PremiumStatusBadge(
                        status: status,
                        color: statusColor,
                        icon: statusIcon,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _OrderTimeline(status: status),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        AppColors.backgroundSoft,
                        AppColors.surface,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: AppColors.borderSoft),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.black.withValues(alpha: 0.05),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _DetailRow(label: 'Item', value: title),
                      _DetailRow(label: 'Quantity', value: '$quantity'),
                      _DetailRow(label: 'Date', value: dateText),
                      _DetailRow(
                        label: 'Status',
                        value: formatOrderStatus(status),
                      ),
                      _DetailRow(label: 'Unit Price', value: unitPrice),
                      const SizedBox(height: 4),
                      Divider(
                        color: AppColors.borderSoft.withValues(alpha: 0.9),
                      ),
                      const SizedBox(height: 4),
                      _DetailRow(
                        label: 'Total',
                        value: totalPrice,
                        isTotal: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryDark,
                      foregroundColor: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Done',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ImageWithGlow extends StatelessWidget {
  final String? imagePath;

  const _ImageWithGlow({
    this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.22),
            blurRadius: 24,
          ),
        ],
      ),
      child: OrderImage(
        imagePath: imagePath,
        size: 70,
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

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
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
          Icon(
            icon,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              formatOrderStatus(status),
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w900,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderTimeline extends StatelessWidget {
  final String status;

  const _OrderTimeline({
    required this.status,
  });

  bool get _isCancelled {
    final clean = status.toLowerCase().trim();

    return clean == 'cancelled' || clean == 'canceled';
  }

  int get _activeIndex {
    final clean = status.toLowerCase().trim();

    if (clean == 'completed') return 3;
    if (clean == 'pending') return 1;

    return 0;
  }

  @override
  Widget build(BuildContext context) {
    if (_isCancelled) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: AppColors.error.withValues(alpha: 0.14),
          ),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.cancel_rounded,
              color: AppColors.error,
              size: 22,
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Order was cancelled',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: AppColors.error,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final steps = [
      _StepData('Placed', Icons.receipt_long_rounded),
      _StepData('Preparing', Icons.kitchen_rounded),
      _StepData('Ready', Icons.shopping_bag_rounded),
      _StepData('Completed', Icons.check_circle_rounded),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 12),
      decoration: BoxDecoration(
        color: AppColors.primaryMist,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(
            steps.length,
                (index) {
              final isActive = index <= _activeIndex;
              final isCurrent = index == _activeIndex;

              return SizedBox(
                width: 82,
                child: _TimelineStep(
                  step: steps[index],
                  isActive: isActive,
                  isCurrent: isCurrent,
                  isLast: index == steps.length - 1,
                  delay: Duration(milliseconds: 120 * index),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  final _StepData step;
  final bool isActive;
  final bool isCurrent;
  final bool isLast;
  final Duration delay;

  const _TimelineStep({
    required this.step,
    required this.isActive,
    required this.isCurrent,
    required this.isLast,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    final circleColor = isActive ? AppColors.primaryDark : AppColors.surface;

    final iconColor = isActive ? AppColors.white : AppColors.primaryDark;

    final lineColor = isActive ? AppColors.primaryDark : AppColors.borderSoft;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.75, end: 1),
      duration: Duration(
        milliseconds: 430 + delay.inMilliseconds,
      ),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: child,
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 3,
                  color: AppColors.transparent,
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                width: isCurrent ? 39 : 34,
                height: isCurrent ? 39 : 34,
                decoration: BoxDecoration(
                  color: circleColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isActive
                        ? AppColors.primaryDark
                        : AppColors.borderSoft,
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  step.icon,
                  color: iconColor,
                  size: isCurrent ? 19 : 17,
                ),
              ),
              Expanded(
                child: isLast
                    ? Container(
                  height: 3,
                  color: AppColors.transparent,
                )
                    : AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  height: 3,
                  decoration: BoxDecoration(
                    color: lineColor,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            step.label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w900,
              color: isActive ? AppColors.textDark : AppColors.textLight,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepData {
  final String label;
  final IconData icon;

  const _StepData(
      this.label,
      this.icon,
      );
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;

  const _DetailRow({
    required this.label,
    required this.value,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textMedium,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: isTotal ? 1 : 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isTotal ? AppColors.primaryDark : AppColors.textDark,
                fontWeight: FontWeight.w900,
                fontSize: isTotal ? 18 : 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}