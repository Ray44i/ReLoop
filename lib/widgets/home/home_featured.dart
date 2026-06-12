import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:reloop/core/routes/app_routes.dart';
import 'package:reloop/core/theme/app_colors.dart';
import 'package:reloop/logic/providers/auth_provider.dart';
import 'package:reloop/logic/providers/food_provider.dart';
import 'package:reloop/models/food_item_model.dart';
import 'package:reloop/widgets/section_title.dart';

class HomeFeatured extends StatelessWidget {
  final List<FoodItem> foods;
  final String sectionTitle;
  final String smallSectionTitle;

  const HomeFeatured({
    super.key,
    required this.foods,
    this.sectionTitle = 'Best Deal Today',
    this.smallSectionTitle = 'Featured Deals',
  });

  // calculate discount percentage for the deal badge
  double _discountPercent(FoodItem food) {
    if (food.originalPrice <= 0) return 0;

    final discount =
        ((food.originalPrice - food.discountedPrice) / food.originalPrice) *
            100;

    return discount.clamp(0, 100);
  }

  // show rating only when the food has reviews
  double? _ratingForFood(FoodItem food) {
    if (food.ratingCount <= 0) return null;
    return food.rating;
  }

  // add or remove food from user favorites
  Future<void> _toggleFavorite(
      BuildContext context,
      FoodItem food,
      ) async {
    final userId = context.read<AuthProvider>().currentUser?.id;

    if (userId == null || food.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please sign in first'),
        ),
      );
      return;
    }

    await context.read<FoodProvider>().toggleFavorite(
      userId: userId,
      foodItemId: food.id!,
    );

    if (!context.mounted) return;

    final nowFavorite = context.read<FoodProvider>().isFavorite(
      userId,
      food.id!,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          nowFavorite ? 'Added to favorites' : 'Removed from favorites',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (foods.isEmpty) {
      return const SizedBox.shrink();
    }

    final userId = context.watch<AuthProvider>().currentUser?.id;
    final foodProvider = context.watch<FoodProvider>();

    // highest discount item is shown as the featured deal
    final sortedFoods = [...foods]
      ..sort(
            (a, b) => _discountPercent(b).compareTo(_discountPercent(a)),
      );

    final featuredFood = sortedFoods.first;

    final nearYouFoods = foods.length > 1
        ? foods.where((food) => food.id != featuredFood.id).take(4).toList()
        : foods.take(1).toList();

    final featuredIsFav = userId != null && featuredFood.id != null
        ? foodProvider.isFavorite(userId, featuredFood.id!)
        : false;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            title: sectionTitle,
            actionText: '${_discountPercent(featuredFood).round()}% off',
          ),
          const SizedBox(height: 12),
          _FeaturedDealCard(
            food: featuredFood,
            rating: _ratingForFood(featuredFood),
            discountPercent: _discountPercent(featuredFood).round(),
            isFavorite: featuredIsFav,
            onFavoriteTap: () => _toggleFavorite(context, featuredFood),
            onTap: () {
              Navigator.pushNamed(
                context,
                AppRoutes.foodDetail,
                arguments: featuredFood.id,
              );
            },
          ),
          const SizedBox(height: 14),
          Text(
            smallSectionTitle,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 175,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: nearYouFoods.length,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final food = nearYouFoods[index];

                final isFav = userId != null && food.id != null
                    ? foodProvider.isFavorite(userId, food.id!)
                    : false;

                return _NearbyFoodCard(
                  food: food,
                  rating: _ratingForFood(food),
                  isFavorite: isFav,
                  onFavoriteTap: () => _toggleFavorite(context, food),
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      AppRoutes.foodDetail,
                      arguments: food.id,
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }
}

class _FeaturedDealCard extends StatelessWidget {
  final FoodItem food;
  final double? rating;
  final int discountPercent;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;

  const _FeaturedDealCard({
    required this.food,
    required this.rating,
    required this.discountPercent,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    final savings = food.originalPrice - food.discountedPrice;

    return _PressableCard(
      onTap: onTap,
      borderRadius: 30,
      child: Container(
        height: 190,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          boxShadow: const [
            BoxShadow(
              color: AppColors.greenShadow,
              blurRadius: 24,
              offset: Offset(0, 12),
            ),
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: Stack(
            children: [
              Positioned.fill(
                child: _FoodBackgroundImage(
                  imagePath: food.imagePath,
                  fallbackIcon: Icons.fastfood_rounded,
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerRight,
                      end: Alignment.centerLeft,
                      colors: [
                        AppColors.black.withValues(alpha: 0.70),
                        AppColors.black.withValues(alpha: 0.38),
                        AppColors.black.withValues(alpha: 0.10),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 14,
                right: 14,
                child: _FavoriteCircleButton(
                  isFavorite: isFavorite,
                  onTap: onFavoriteTap,
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              _Badge(text: '$discountPercent% OFF'),
                              if (rating != null) ...[
                                const SizedBox(width: 8),
                                _RatingBadge(rating: rating!),
                              ],
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            food.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w900,
                              color: AppColors.white,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '${food.category} • ${food.expiryTime}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.white.withValues(alpha: 0.84),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '\$${food.discountedPrice.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Save \$${savings.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: AppColors.white.withValues(alpha: 0.76),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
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

class _NearbyFoodCard extends StatelessWidget {
  final FoodItem food;
  final double? rating;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;

  const _NearbyFoodCard({
    required this.food,
    required this.rating,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    return _PressableCard(
      onTap: onTap,
      borderRadius: 30,
      child: Container(
        width: 170,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow.withValues(alpha: 0.6),
              blurRadius: 22,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: Stack(
            children: [
              Positioned.fill(
                child: _FoodBackgroundImage(
                  imagePath: food.imagePath,
                  fallbackIcon: Icons.fastfood_rounded,
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        AppColors.black.withValues(alpha: 0.60),
                        AppColors.black.withValues(alpha: 0.15),
                        AppColors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryDark,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Text(
                    '\$${food.discountedPrice.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
              if (rating != null)
                Positioned(
                  top: 58,
                  left: 12,
                  child: _RatingBadge(
                    rating: rating!,
                    compact: true,
                  ),
                ),
              Positioned(
                top: 12,
                right: 12,
                child: _FavoriteCircleButton(
                  isFavorite: isFavorite,
                  onTap: onFavoriteTap,
                  small: true,
                ),
              ),
              if (food.quantity > 0)
                Positioned(
                  bottom: 14,
                  right: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Text(
                      '${food.quantity} left',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: 14,
                right: 14,
                bottom: 36,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      food.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${food.category} • ${food.expiryTime}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.white.withValues(alpha: 0.84),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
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

class _RatingBadge extends StatelessWidget {
  final double rating;
  final bool compact;

  const _RatingBadge({
    required this.rating,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 9 : 11,
        vertical: compact ? 6 : 7,
      ),
      decoration: BoxDecoration(
        color: AppColors.warmYellowSoft.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: AppColors.warmYellow.withValues(alpha: 0.72),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.star_rounded,
            size: compact ? 15 : 16,
            color: AppColors.orangeDark,
          ),
          const SizedBox(width: 4),
          Text(
            rating.toStringAsFixed(1),
            style: TextStyle(
              color: AppColors.primaryDeep,
              fontWeight: FontWeight.w900,
              fontSize: compact ? 11.5 : 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _FavoriteCircleButton extends StatelessWidget {
  final bool isFavorite;
  final VoidCallback onTap;
  final bool small;

  const _FavoriteCircleButton({
    required this.isFavorite,
    required this.onTap,
    this.small = false,
  });

  @override
  Widget build(BuildContext context) {
    final size = small ? 42.0 : 50.0;
    final iconSize = small ? 23.0 : 27.0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.96),
          shape: BoxShape.circle,
        ),
        child: Icon(
          isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          color: isFavorite ? AppColors.error : AppColors.primaryDark,
          size: iconSize,
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;

  const _Badge({
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: AppColors.white.withValues(alpha: 0.18),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.white,
          fontWeight: FontWeight.w900,
          fontSize: 11,
        ),
      ),
    );
  }
}

// load image from file path or asset path
class _FoodBackgroundImage extends StatelessWidget {
  final String? imagePath;
  final IconData fallbackIcon;

  const _FoodBackgroundImage({
    required this.imagePath,
    required this.fallbackIcon,
  });

  bool _isAssetImage(String? path) {
    if (path == null || path.trim().isEmpty) return false;
    return path.trim().startsWith('assets/');
  }

  bool _isFileImage(String? path) {
    if (path == null || path.trim().isEmpty) return false;
    return File(path.trim()).existsSync();
  }

  @override
  Widget build(BuildContext context) {
    final path = imagePath?.trim();

    if (_isFileImage(path)) {
      return Image.file(
        File(path!),
        fit: BoxFit.cover,
        alignment: Alignment.center,
        errorBuilder: (_, __, ___) => _ImageFallback(icon: fallbackIcon),
      );
    }

    if (_isAssetImage(path)) {
      return Image.asset(
        path!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _ImageFallback(icon: fallbackIcon),
      );
    }

    return _ImageFallback(icon: fallbackIcon);
  }
}

class _ImageFallback extends StatelessWidget {
  final IconData icon;

  const _ImageFallback({
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primarySoft,
      child: Icon(
        icon,
        color: AppColors.primaryDark,
        size: 46,
      ),
    );
  }
}

// gives food cards a small press animation
class _PressableCard extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final double borderRadius;

  const _PressableCard({
    required this.child,
    required this.onTap,
    required this.borderRadius,
  });

  @override
  State<_PressableCard> createState() => _PressableCardState();
}

class _PressableCardState extends State<_PressableCard> {
  double _scale = 1;

  void _setPressed(bool pressed) {
    setState(() {
      _scale = pressed ? 0.96 : 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 130),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}