import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../models/food_item_model.dart';

class ListingCard extends StatelessWidget {
  final FoodItem food;
  final VoidCallback onDelete;
  final VoidCallback onToggleAvailability;

  const ListingCard({
    super.key,
    required this.food,
    required this.onDelete,
    required this.onToggleAvailability,
  });

  bool _hasValidImage(String? path) {
    if (path == null || path.trim().isEmpty) return false;

    return File(path.trim()).existsSync();
  }

  // calculate discount percentage from original and discounted price
  int get _discountPercent {
    if (food.originalPrice <= 0) return 0;

    final discount =
    ((food.originalPrice - food.discountedPrice) / food.originalPrice * 100)
        .round();

    return discount.clamp(0, 100);
  }

  void _openEditPage(BuildContext context) {
    Navigator.pushNamed(
      context,
      AppRoutes.addFood,
      arguments: food,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAvailable = food.isAvailable;
    final hasImage = _hasValidImage(food.imagePath);

    return Material(
      color: AppColors.transparent,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: () => _openEditPage(context),
        child: Ink(
          decoration: BoxDecoration(
            color: const Color(0xFFF8FBF7),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.10),
              width: 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryDark.withValues(alpha: 0.08),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TopImage(
                hasImage: hasImage,
                imagePath: food.imagePath,
                discountPercent: _discountPercent,
                isAvailable: isAvailable,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(15, 14, 15, 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FoodDetails(food: food),
                    const SizedBox(height: 14),
                    _ActionRow(
                      isAvailable: isAvailable,
                      onToggleAvailability: onToggleAvailability,
                      onEdit: () => _openEditPage(context),
                      onDelete: onDelete,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopImage extends StatelessWidget {
  final bool hasImage;
  final String? imagePath;
  final int discountPercent;
  final bool isAvailable;

  const _TopImage({
    required this.hasImage,
    required this.imagePath,
    required this.discountPercent,
    required this.isAvailable,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 148,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(28),
            ),
            child: hasImage
                ? Image.file(
              File(imagePath!),
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const _ImageFallback(),
            )
                : const _ImageFallback(),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              gradient: LinearGradient(
                colors: [
                  AppColors.black.withValues(alpha: 0.03),
                  AppColors.black.withValues(alpha: 0.04),
                  AppColors.black.withValues(alpha: 0.24),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          Positioned(
            left: 12,
            top: 12,
            child: _StatusPill(isAvailable: isAvailable),
          ),
          if (discountPercent > 0)
            Positioned(
              right: 12,
              top: 12,
              child: _DiscountPill(discountPercent),
            ),
        ],
      ),
    );
  }
}

class _FoodDetails extends StatelessWidget {
  final FoodItem food;

  const _FoodDetails({
    required this.food,
  });

  @override
  Widget build(BuildContext context) {
    final lowStock = food.quantity <= 2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          food.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.textDark,
            fontSize: 18,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.35,
          ),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            const Icon(
              Icons.storefront_outlined,
              size: 15,
              color: AppColors.textMedium,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '${food.category} • Pickup ${food.expiryTime}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textMedium,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 13),
        Row(
          children: [
            Text(
              '\$${food.discountedPrice.toStringAsFixed(2)}',
              style: const TextStyle(
                color: AppColors.primaryDark,
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(width: 7),
            Text(
              '\$${food.originalPrice.toStringAsFixed(2)}',
              style: const TextStyle(
                color: AppColors.textLight,
                decoration: TextDecoration.lineThrough,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(
                color: lowStock
                    ? AppColors.warningSoft
                    : AppColors.primarySoft.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: lowStock
                      ? AppColors.warning.withValues(alpha: 0.18)
                      : AppColors.primary.withValues(alpha: 0.10),
                ),
              ),
              child: Text(
                lowStock
                    ? 'Only ${food.quantity} left'
                    : '${food.quantity} left',
                style: TextStyle(
                  color: lowStock ? AppColors.warning : AppColors.primaryDark,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ActionRow extends StatelessWidget {
  final bool isAvailable;
  final VoidCallback onToggleAvailability;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ActionRow({
    required this.isAvailable,
    required this.onToggleAvailability,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _PillAction(
            label: isAvailable ? 'Pause' : 'Activate',
            icon: isAvailable ? Icons.pause_rounded : Icons.play_arrow_rounded,
            color: isAvailable ? AppColors.primaryDark : AppColors.primary,
            onTap: onToggleAvailability,
          ),
        ),
        const SizedBox(width: 10),
        _IconAction(
          icon: Icons.edit_outlined,
          color: AppColors.primaryDark,
          background: AppColors.primarySoft.withValues(alpha: 0.75),
          onTap: onEdit,
        ),
        const SizedBox(width: 10),
        _IconAction(
          icon: Icons.delete_outline_rounded,
          color: AppColors.error,
          background: AppColors.error.withValues(alpha: 0.08),
          onTap: onDelete,
        ),
      ],
    );
  }
}

class _PillAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _PillAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.18),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 19,
                color: AppColors.white,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconAction extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color background;
  final VoidCallback onTap;

  const _IconAction({
    required this.icon,
    required this.color,
    required this.background,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(
            icon,
            size: 22,
            color: color,
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final bool isAvailable;

  const _StatusPill({
    required this.isAvailable,
  });

  @override
  Widget build(BuildContext context) {
    final color = isAvailable ? AppColors.success : AppColors.error;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(99),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.18),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 7),
          Text(
            isAvailable ? 'Live' : 'Paused',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _DiscountPill extends StatelessWidget {
  final int discountPercent;

  const _DiscountPill(this.discountPercent);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primaryDark.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(99),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Text(
        '$discountPercent% OFF',
        style: const TextStyle(
          color: AppColors.white,
          fontWeight: FontWeight.w900,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFEAF4E8),
            Color(0xFFDDEDD8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(
        child: Icon(
          Icons.fastfood_outlined,
          color: AppColors.primaryDark,
          size: 38,
        ),
      ),
    );
  }
}