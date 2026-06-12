import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class ManageHeader extends StatelessWidget {
  final int total;
  final int available;
  final int unavailable;
  final VoidCallback onBack;
  final Future<void> Function() onRefresh;

  const ManageHeader({
    super.key,
    required this.total,
    required this.available,
    required this.unavailable,
    required this.onBack,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {

    // show different message based on listing count
    final message = total == 0
        ? 'Publish your first rescued food deal.'
        : 'Control your deals, availability, and pickup visibility.';

    // stats shown in the header section
    final stats = [
      _HeaderStatData(
        value: total,
        label: 'Total',
        icon: Icons.inventory_2_outlined,
      ),
      _HeaderStatData(
        value: available,
        label: 'Active',
        icon: Icons.check_circle_outline_rounded,
      ),
      _HeaderStatData(
        value: unavailable,
        label: 'Paused',
        icon: Icons.pause_circle_outline_rounded,
      ),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 48, 18, 22),
      decoration: const BoxDecoration(
        gradient: AppColors.mainGradient,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.greenShadow,
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned(
            right: -42,
            top: -36,
            child: _GlowCircle(
              size: 128,
              opacity: 0.08,
            ),
          ),
          const Positioned(
            left: -34,
            bottom: -46,
            child: _GlowCircle(
              size: 96,
              opacity: 0.055,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // reusable top header section
              _HeaderTopBar(
                onBack: onBack,
                onRefresh: onRefresh,
              ),

              const SizedBox(height: 18),

              // reusable message card
              _HeaderMessageCard(message: message),

              const SizedBox(height: 16),

              // build header stats dynamically
              Row(
                children: List.generate(stats.length, (index) {
                  final stat = stats[index];

                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: index == 0 ? 0 : 4.5,
                        right: index == stats.length - 1 ? 0 : 4.5,
                      ),
                      child: _MiniStat(
                        value: stat.value,
                        label: stat.label,
                        icon: stat.icon,
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// reusable top header section
class _HeaderTopBar extends StatelessWidget {
  final VoidCallback onBack;
  final Future<void> Function() onRefresh;

  const _HeaderTopBar({
    required this.onBack,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _IconBtn(
          icon: Icons.arrow_back_ios_new_rounded,
          onTap: onBack,
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Text(
            'Manage Listings',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 24,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.45,
            ),
          ),
        ),
        _IconBtn(
          icon: Icons.refresh_rounded,
          onTap: onRefresh,
        ),
      ],
    );
  }
}

// reusable message card
class _HeaderMessageCard extends StatelessWidget {
  final String message;

  const _HeaderMessageCard({
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primaryDeep.withValues(alpha: 0.32),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.ecoLime.withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(17),
            ),
            child: const Icon(
              Icons.storefront_rounded,
              color: AppColors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.84),
                fontSize: 13.5,
                height: 1.35,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// model used for header stats
class _HeaderStatData {
  final int value;
  final String label;
  final IconData icon;

  const _HeaderStatData({
    required this.value,
    required this.label,
    required this.icon,
  });
}

class _MiniStat extends StatelessWidget {
  final int value;
  final String label;
  final IconData icon;

  const _MiniStat({
    required this.value,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.primaryDeep.withValues(alpha: 0.34),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.ecoLime.withValues(alpha: 0.20),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.10),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: AppColors.ecoLime,
            size: 18,
          ),
          const SizedBox(width: 7),
          Flexible(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$value',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.white.withValues(alpha: 0.78),
                    fontSize: 10.8,
                    fontWeight: FontWeight.w800,
                    height: 1,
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

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _IconBtn({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: SizedBox(
          width: 46,
          height: 46,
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
        color: AppColors.white.withValues(alpha: opacity),
        shape: BoxShape.circle,
      ),
    );
  }
}