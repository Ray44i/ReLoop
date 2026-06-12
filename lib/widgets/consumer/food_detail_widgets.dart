import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class FoodHeroImage extends StatelessWidget {
  final String? imagePath;

  const FoodHeroImage({
    super.key,
    required this.imagePath,
  });

  bool _isFileImage(String? path) {
    if (path == null || path.trim().isEmpty) {
      return false;
    }

    return File(path.trim()).existsSync();
  }

  bool _isAssetImage(String? path) {
    if (path == null || path.trim().isEmpty) {
      return false;
    }

    return path.trim().startsWith('assets/');
  }

  @override
  Widget build(BuildContext context) {
    final path = imagePath?.trim();

    // load image from local device storage
    if (_isFileImage(path)) {
      return Image.file(
        File(path!),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
        const HeroFallback(),
      );
    }

    // load image from app assets
    if (_isAssetImage(path)) {
      return Image.asset(
        path!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
        const HeroFallback(),
      );
    }

    return const HeroFallback();
  }
}

class HeroFallback extends StatelessWidget {
  const HeroFallback({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primaryDark,
      child: const Icon(
        Icons.fastfood_rounded,
        color: Colors.white,
        size: 90,
      ),
    );
  }
}

class CircleActionButton extends StatelessWidget {
  final IconData icon;
  final Future<void> Function() onTap;
  final Color? iconColor;

  const CircleActionButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(
        alpha: 0.96,
      ),
      shape: const CircleBorder(),
      elevation: 5,
      shadowColor: AppColors.black.withValues(
        alpha: 0.20,
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 50,
          height: 50,
          child: Center(
            child: Icon(
              icon,
              color:
              iconColor ?? Colors.black87,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }
}

class HeroChip extends StatelessWidget {
  final IconData? icon;
  final String label;
  final bool isDark;

  const HeroChip({
    super.key,
    this.icon,
    required this.label,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final chipColor = isDark
        ? AppColors.primaryDark.withValues(
      alpha: 0.85,
    )
        : Colors.white.withValues(
      alpha: 0.68,
    );

    final textColor = isDark
        ? Colors.white
        : AppColors.primaryDark;

    return Container(
      padding:
      const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: chipColor,
        borderRadius:
        BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              color: textColor,
              size: 16,
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w900,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class InfoChip extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;

  const InfoChip({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
      const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: AppColors.ecoLimeSoft,
        borderRadius:
        BorderRadius.circular(22),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 20,
            color: AppColors.primaryDark,
          ),
          const SizedBox(width: 9),
          Text(
            subtitle == null
                ? title
                : '$title\n$subtitle',
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w900,
              fontSize: 13,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class PriceCard extends StatelessWidget {
  final double price;
  final double originalPrice;
  final double savings;

  const PriceCard({
    super.key,
    required this.price,
    required this.originalPrice,
    required this.savings,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(28),
        border: Border.all(
          color: AppColors.border,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                const Text(
                  'Deal Price',
                  style: TextStyle(
                    fontSize: 15,
                    color: AppColors.textLight,
                    fontWeight:
                    FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '\$${price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 38,
                    fontWeight:
                    FontWeight.w900,
                    color:
                    AppColors.primaryDark,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Original: \$${originalPrice.toStringAsFixed(2)}',
                  style: const TextStyle(
                    decoration:
                    TextDecoration
                        .lineThrough,
                    color:
                    AppColors.textLight,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 112,
            padding:
            const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 16,
            ),
            decoration: BoxDecoration(
              color: AppColors.ecoLimeSoft,
              borderRadius:
              BorderRadius.circular(
                24,
              ),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.local_offer_outlined,
                  color:
                  AppColors.primaryDark,
                  size: 34,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Save',
                  style: TextStyle(
                    color:
                    AppColors.primaryDark,
                    fontWeight:
                    FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '\$${savings.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color:
                    AppColors.primaryDark,
                    fontWeight:
                    FontWeight.w900,
                    fontSize: 19,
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

class ReviewCard extends StatelessWidget {
  final double? rating;
  final int reviewCount;
  final bool canRate;
  final VoidCallback? onRateTap;

  const ReviewCard({
    super.key,
    required this.rating,
    required this.reviewCount,
    required this.canRate,
    required this.onRateTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasRating =
        rating != null && reviewCount > 0;

    final fullStars =
    hasRating ? rating!.floor() : 0;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(28),
        border: Border.all(
          color: AppColors.border,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          if (hasRating) ...[
            Row(
              children: [
                RatingBadge(
                  rating: rating!,
                ),
                const Spacer(),
                Text(
                  '$reviewCount Reviews',
                  style: const TextStyle(
                    color:
                    AppColors.textMedium,
                    fontWeight:
                    FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Text(
              'Customers love the freshness, portion size, and quick pickup experience.',
              style: TextStyle(
                fontSize: 15,
                height: 1.5,
                color: AppColors.textMedium,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: List.generate(
                5,
                    (index) => Padding(
                  padding:
                  const EdgeInsets.only(
                    right: 4,
                  ),
                  child: Icon(
                    index < fullStars
                        ? Icons.star_rounded
                        : Icons
                        .star_border_rounded,
                    color: AppColors.orange,
                    size: 24,
                  ),
                ),
              ),
            ),
          ] else ...[
            const Text(
              'No ratings yet',
              style: TextStyle(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w900,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Complete an order first, then you can rate this rescued food.',
              style: TextStyle(
                fontSize: 14.5,
                height: 1.45,
                color: AppColors.textMedium,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton.icon(
              onPressed:
              canRate ? onRateTap : null,
              icon: const Icon(
                Icons.star_rounded,
              ),
              label: Text(
                canRate
                    ? (hasRating
                    ? 'Add your rating'
                    : 'Rate this food')
                    : 'Complete an order to rate',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor:
                AppColors.primaryDark,
                disabledForegroundColor:
                AppColors.textLight,
                side: BorderSide(
                  color: canRate
                      ? AppColors
                      .primaryDark
                      : AppColors.border,
                ),
                shape:
                RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(
                    20,
                  ),
                ),
                textStyle: const TextStyle(
                  fontWeight:
                  FontWeight.w900,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RatingBadge extends StatelessWidget {
  final double rating;

  const RatingBadge({
    super.key,
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
      const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: AppColors.warmYellowSoft
            .withValues(alpha: 0.98),
        borderRadius:
        BorderRadius.circular(999),
        border: Border.all(
          color: AppColors.warmYellow
              .withValues(alpha: 0.75),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.orange
                .withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.star_rounded,
            size: 18,
            color: AppColors.orangeDark,
          ),
          const SizedBox(width: 5),
          Text(
            rating.toStringAsFixed(1),
            style: const TextStyle(
              color: AppColors.primaryDeep,
              fontWeight: FontWeight.w900,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class EcoCard extends StatelessWidget {
  const EcoCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.ecoLimeSoft,
        borderRadius:
        BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.primaryDark
              .withValues(alpha: 0.08),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration:
            const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.eco_outlined,
              color:
              AppColors.primaryDark,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  'Good for you. Good for the planet.',
                  style: TextStyle(
                    color:
                    AppColors.primaryDark,
                    fontWeight:
                    FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'By rescuing this food, you help reduce food waste and support sustainability.',
                  style: TextStyle(
                    color:
                    AppColors.textMedium,
                    height: 1.35,
                    fontSize: 13,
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