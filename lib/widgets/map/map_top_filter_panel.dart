import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:reloop/core/theme/app_colors.dart';

class MapTopFilterPanel extends StatelessWidget {
  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;

  const MapTopFilterPanel({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  // return icon based on selected food category
  IconData _iconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'bakery':
        return Icons.bakery_dining_rounded;
      case 'cafe':
        return Icons.local_cafe_rounded;
      case 'grocery':
        return Icons.local_grocery_store_rounded;
      case 'restaurant':
        return Icons.restaurant_rounded;
      default:
        return Icons.auto_awesome_rounded;
    }
  }

  // small description shown in the hero filter card
  String _subtitleForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'bakery':
        return 'Fresh bakery bags and sweet daily deals';
      case 'cafe':
        return 'Coffee shops with fresh leftover offers';
      case 'grocery':
        return 'Market items close to expiry but still fresh';
      case 'restaurant':
        return 'Ready meals from verified local restaurants';
      default:
        return 'Save food, save money, and discover nearby deals';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 14,
      left: 16,
      right: 16,
      child: Column(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 480),
            curve: Curves.easeOutBack,
            builder: (context, value, child) {
              return Opacity(
                opacity: value.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, 18 * (1 - value)),
                  child: Transform.scale(
                    scale: 0.97 + (0.03 * value),
                    child: child,
                  ),
                ),
              );
            },
            child: _HeroInfoCard(
              selectedCategory: selectedCategory,
              subtitle: _subtitleForCategory(selectedCategory),
              icon: _iconForCategory(selectedCategory),
            ),
          ),
          const SizedBox(height: 10),
          _CategorySelector(
            categories: categories,
            selectedCategory: selectedCategory,
            iconForCategory: _iconForCategory,
            onCategorySelected: onCategorySelected,
          ),
        ],
      ),
    );
  }
}

class _HeroInfoCard extends StatelessWidget {
  final String selectedCategory;
  final String subtitle;
  final IconData icon;

  const _HeroInfoCard({
    required this.selectedCategory,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isAll =
        selectedCategory.toLowerCase() == 'all';

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 13,
          sigmaY: 13,
        ),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.78),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryDark.withValues(alpha: 0.13),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              _AnimatedIconBubble(icon: icon),
              const SizedBox(width: 11),

              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: Column(
                    key: ValueKey(selectedCategory),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isAll
                            ? 'Save food around you'
                            : '$selectedCategory deals nearby',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textDark,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textMedium,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 9),

              // verified badge shown beside category info
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: AppColors.borderSoft,
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.verified_rounded,
                      color: AppColors.primaryDark,
                      size: 14,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Verified',
                      style: TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 10.8,
                        fontWeight: FontWeight.w900,
                      ),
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

class _AnimatedIconBubble extends StatelessWidget {
  final IconData icon;

  const _AnimatedIconBubble({
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.94, end: 1),
      duration: const Duration(milliseconds: 850),
      curve: Curves.easeInOut,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: child,
        );
      },
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primaryDark,
              AppColors.primary,
            ],
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDark.withValues(alpha: 0.22),
              blurRadius: 15,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 22,
        ),
      ),
    );
  }
}

class _CategorySelector extends StatelessWidget {
  final List<String> categories;
  final String selectedCategory;
  final IconData Function(String category) iconForCategory;
  final ValueChanged<String> onCategorySelected;

  const _CategorySelector({
    required this.categories,
    required this.selectedCategory,
    required this.iconForCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 49,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: categories.length + 1,
        separatorBuilder: (_, __) =>
        const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == categories.length) {
            return const SizedBox(width: 12);
          }

          final category = categories[index];

          final isSelected =
              selectedCategory == category;

          return TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: Duration(
              milliseconds: 340 + (index * 50),
            ),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Transform.translate(
                offset: Offset(
                  16 * (1 - value),
                  0,
                ),
                child: Opacity(
                  opacity: value,
                  child: child,
                ),
              );
            },
            child: _CategoryChip(
              category: category,
              icon: iconForCategory(category),
              isSelected: isSelected,
              onTap: () =>
                  onCategorySelected(category),
            ),
          );
        },
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String category;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.category,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: isSelected,
      button: true,
      label: '$category filter',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 230),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primaryDark
                  : Colors.white.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: isSelected
                    ? AppColors.primaryDark
                    : Colors.white.withValues(alpha: 0.75),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: isSelected
                      ? AppColors.primaryDark.withValues(alpha: 0.24)
                      : Colors.black.withValues(alpha: 0.07),
                  blurRadius: isSelected ? 17 : 11,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.white.withValues(alpha: 0.16)
                        : AppColors.primarySoft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 15,
                    color: isSelected
                        ? Colors.white
                        : AppColors.primaryDark,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  category,
                  style: TextStyle(
                    color: isSelected
                        ? Colors.white
                        : AppColors.textDark,
                    fontSize: 13.2,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.1,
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