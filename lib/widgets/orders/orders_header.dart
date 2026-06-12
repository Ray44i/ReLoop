import 'package:flutter/material.dart';

import 'package:reloop/core/routes/app_routes.dart';
import 'package:reloop/core/theme/app_colors.dart';

class OrdersHeader extends StatelessWidget {
  final int orderCount;
  final bool isHistory;

  const OrdersHeader({
    super.key,
    required this.orderCount,
    this.isHistory = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        14,
        MediaQuery.of(context).padding.top + 18,
        20,
        30,
      ),
      decoration: BoxDecoration(
        gradient: AppColors.mainGradient,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(38),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.22),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),

      child: Stack(
        children: [
          // decorative glowing background circles
          Positioned(
            top: 20,
            right: 28,
            child: _GlowCircle(
              size: 112,
              opacity: 0.06,
            ),
          ),

          Positioned(
            bottom: -18,
            left: 12,
            child: _GlowCircle(
              size: 76,
              opacity: 0.06,
            ),
          ),

          Positioned(
            bottom: -35,
            right: 85,
            child: _GlowCircle(
              size: 150,
              opacity: 0.045,
            ),
          ),

          Column(
            children: [
              Row(
                children: [
                  // return user back to main consumer navigation page
                  _HomeCircleButton(
                    onTap: () {
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        AppRoutes.consumerNav,
                            (route) => false,
                      );
                    },
                  ),

                  const Expanded(
                    child: Text(
                      'Your Orders',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.6,
                      ),
                    ),
                  ),

                  const SizedBox(width: 46),
                ],
              ),

              const SizedBox(height: 18),

              // order tracking summary section
              _TrackingPill(
                orderCount: orderCount,
                isHistory: isHistory,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HomeCircleButton extends StatelessWidget {
  final VoidCallback onTap;

  const _HomeCircleButton({
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.14),
      shape: const CircleBorder(),

      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,

        child: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.18),
            ),
          ),

          child: const Icon(
            Icons.home_rounded,
            color: AppColors.white,
            size: 24,
          ),
        ),
      ),
    );
  }
}

class _TrackingPill extends StatelessWidget {
  final int orderCount;
  final bool isHistory;

  const _TrackingPill({
    required this.orderCount,
    required this.isHistory,
  });

  @override
  Widget build(BuildContext context) {
    // dynamic text based on current orders state
    final text = isHistory
        ? orderCount == 0
        ? 'No order history yet'
        : '$orderCount past order${orderCount == 1 ? '' : 's'} saved in history'
        : orderCount == 0
        ? 'No active orders yet — start saving food today'
        : '$orderCount active order${orderCount == 1 ? '' : 's'} tracked safely';

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.92, end: 1),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,

      // smooth tracking pill entrance animation
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 16 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },

      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 10,
        ),

        constraints: BoxConstraints(
          maxWidth:
          MediaQuery.of(context).size.width - 72,
        ),

        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.20),
          ),
        ),

        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isHistory
                  ? Icons.history_rounded
                  : orderCount == 0
                  ? Icons.eco_rounded
                  : Icons.shield_outlined,
              color: Colors.white.withValues(alpha: 0.9),
              size: 18,
            ),

            const SizedBox(width: 8),

            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.90),
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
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
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: opacity),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}