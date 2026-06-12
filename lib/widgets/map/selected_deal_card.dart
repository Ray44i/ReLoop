import 'dart:io';

import 'package:flutter/material.dart';

import 'package:reloop/core/theme/app_colors.dart';
import 'package:reloop/models/food_item_model.dart';
import 'package:reloop/models/provider_map_info.dart';
import 'package:reloop/widgets/map/map_info_chip.dart';

class SelectedDealCard extends StatelessWidget {
  final FoodItem food;
  final ProviderMapInfo provider;
  final String distanceText;
  final VoidCallback onFocus;
  final VoidCallback onViewDeal;

  const SelectedDealCard({
    super.key,
    required this.food,
    required this.provider,
    required this.distanceText,
    required this.onFocus,
    required this.onViewDeal,
  });

  bool get _hasProviderImage {
    return provider.imagePath != null &&
        provider.imagePath!.trim().isNotEmpty &&
        File(provider.imagePath!.trim()).existsSync();
  }

  @override
  Widget build(BuildContext context) {
    final discounted = food.discountedPrice;
    final saved = food.originalPrice - food.discountedPrice;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.96, end: 1),
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: child,
        );
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.97),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.75),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDark.withValues(alpha: 0.12),
              blurRadius: 24,
              offset: const Offset(0, -4),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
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
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        provider.color,
                        AppColors.primarySoft,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(21),
                    border: Border.all(
                      color: Colors.white,
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryDark.withValues(alpha: 0.12),
                        blurRadius: 15,
                        offset: const Offset(0, 7),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(17),
                    child: _hasProviderImage
                        ? Image.file(
                      File(provider.imagePath!.trim()),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          _ProviderFallback(icon: provider.icon),
                    )
                        : _ProviderFallback(icon: provider.icon),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        provider.businessName.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          color: AppColors.textDark,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        food.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textMedium,
                          fontSize: 13.4,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),

                      // show distance from current map/user location
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: AppColors.textLight,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              distanceText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textLight,
                                fontSize: 11.7,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 9),

                // price and savings section
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.borderSoft),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '\$${discounted.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w900,
                          fontSize: 16.5,
                          letterSpacing: -0.4,
                        ),
                      ),
                      if (saved > 0) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Save \$${saved.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: AppColors.textMedium,
                            fontWeight: FontWeight.w700,
                            fontSize: 10.2,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // quick deal information chips
            Row(
              children: [
                Expanded(
                  child: MapInfoChip(
                    icon: Icons.category_outlined,
                    label: food.category,
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: MapInfoChip(
                    icon: Icons.access_time_outlined,
                    label: food.expiryTime,
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: MapInfoChip(
                    icon: Icons.inventory_2_outlined,
                    label: '${food.quantity} left',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // map focus and view deal actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onFocus,
                    icon: const Icon(Icons.center_focus_strong_rounded),
                    label: const Text('Focus'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      foregroundColor: AppColors.primaryDark,
                      side: BorderSide(
                        color: AppColors.primaryDark.withValues(alpha: 0.7),
                        width: 1.3,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onViewDeal,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: const Text('View Deal'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryDark,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProviderFallback extends StatelessWidget {
  final IconData icon;

  const _ProviderFallback({
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primarySoft,
      child: Icon(
        icon,
        color: AppColors.primaryDark,
        size: 28,
      ),
    );
  }
}