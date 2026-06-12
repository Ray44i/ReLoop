import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/services/sound_service.dart';
import '../../core/theme/app_colors.dart';
import '../../logic/providers/auth_provider.dart';
import '../../logic/providers/food_provider.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  @override
  void initState() {
    super.initState();

    // load favorite food items when page opens
    Future.microtask(_loadPage);
  }

  Future<void> _loadPage() async {
    if (!mounted) return;

    final userId = context.read<AuthProvider>().currentUser?.id;

    if (userId != null) {
      await context.read<FoodProvider>().loadHomeData(userId);
    }
  }

  // refresh favorites list
  Future<void> _refresh(int userId) async {
    await context.read<FoodProvider>().loadHomeData(userId);
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AuthProvider>().currentUser?.id;
    final foodProvider = context.watch<FoodProvider>();

    if (userId == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Text('Please login again'),
        ),
      );
    }

    final favoriteFoods = foodProvider.favoriteFoods;

    return Scaffold(
      backgroundColor: AppColors.creamSoft,
      body: Column(
        children: [
          _FavoritesHeader(count: favoriteFoods.length),
          Expanded(
            child: foodProvider.isLoading
                ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryDark,
              ),
            )
                : favoriteFoods.isEmpty
                ? const _EmptyState()
                : RefreshIndicator(
              color: AppColors.primaryDark,
              backgroundColor: AppColors.surface,
              onRefresh: () => _refresh(userId),
              child: GridView.builder(
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                padding: const EdgeInsets.fromLTRB(
                  18,
                  22,
                  18,
                  120,
                ),
                itemCount: favoriteFoods.length,
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 18,
                  childAspectRatio: 0.72,
                ),
                itemBuilder: (context, index) {
                  final food = favoriteFoods[index];

                  return _AnimatedFavoriteCard(
                    index: index,
                    child: _FavoriteCard(
                      food: food,
                      userId: userId,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FavoritesHeader extends StatelessWidget {
  final int count;

  const _FavoritesHeader({
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.of(context).padding.top + 18,
        20,
        26,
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
          const Positioned(
            top: 4,
            right: 22,
            child: _GlowCircle(
              size: 105,
              opacity: 0.10,
            ),
          ),
          const Positioned(
            bottom: -20,
            left: -12,
            child: _GlowCircle(
              size: 78,
              opacity: 0.08,
            ),
          ),
          Column(
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.9, end: 1),
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutBack,
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: value,
                    child: child,
                  );
                },
                child: const Text(
                  'Favorites',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 31,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.7,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: AppColors.white.withValues(alpha: 0.20),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.favorite_rounded,
                      color: AppColors.white,
                      size: 17,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      count == 0
                          ? 'Save your favorite food deals'
                          : '$count saved food item${count == 1 ? '' : 's'}',
                      style: TextStyle(
                        color: AppColors.white.withValues(alpha: 0.92),
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AnimatedFavoriteCard extends StatelessWidget {
  final int index;
  final Widget child;

  const _AnimatedFavoriteCard({
    required this.index,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 390 + (index * 70)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 26 * (1 - value)),
            child: Transform.scale(
              scale: 0.96 + (0.04 * value),
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  final food;
  final int userId;

  const _FavoriteCard({
    required this.food,
    required this.userId,
  });

  // remove item from favorites
  Future<void> _removeFavorite(BuildContext context) async {
    await context.read<FoodProvider>().toggleFavorite(
      userId: userId,
      foodItemId: food.id,
    );

    await SoundService.play('popup.mp3');

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Removed from favorites'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primaryDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  // open food details page
  Future<void> _openDetails(BuildContext context) async {
    await SoundService.play('swipe.mp3');

    if (!context.mounted) return;

    Navigator.pushNamed(
      context,
      AppRoutes.foodDetail,
      arguments: food.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    return _PressableCard(
      onTap: () => _openDetails(context),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(34),
          border: Border.all(color: AppColors.borderSoft),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDark.withValues(alpha: 0.10),
              blurRadius: 30,
              spreadRadius: 1,
              offset: const Offset(0, 16),
            ),
            BoxShadow(
              color: AppColors.white.withValues(alpha: 0.55),
              blurRadius: 10,
              offset: const Offset(-3, -3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Expanded(
              flex: 6,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: _FoodImage(path: food.imagePath),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            AppColors.black.withValues(alpha: 0.52),
                            AppColors.black.withValues(alpha: 0.16),
                            AppColors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: _HeartButton(
                      onTap: () => _removeFavorite(context),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    bottom: 12,
                    child: _PriceBadge(
                      price: food.discountedPrice,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      food.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textDark,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${food.category} • ${food.expiryTime}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textMedium,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        if (food.quantity > 0)
                          _QuantityBadge(quantity: food.quantity),
                        const Spacer(),
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: AppColors.primaryMist,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryDark.withValues(
                                  alpha: 0.10,
                                ),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.arrow_forward_rounded,
                            color: AppColors.primaryDark,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// handle press animation for favorite cards
class _PressableCard extends StatefulWidget {
  final Widget child;
  final Future<void> Function() onTap;

  const _PressableCard({
    required this.child,
    required this.onTap,
  });

  @override
  State<_PressableCard> createState() => _PressableCardState();
}

class _PressableCardState extends State<_PressableCard> {
  double _scale = 1;
  bool _isBusy = false;

  void _setPressed(bool pressed) {
    if (!mounted) return;

    setState(() {
      _scale = pressed ? 0.955 : 1;
    });
  }

  Future<void> _handleTap() async {
    if (_isBusy) return;

    setState(() => _isBusy = true);

    await widget.onTap();

    if (!mounted) return;

    setState(() {
      _isBusy = false;
      _scale = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: _handleTap,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 130),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

class _HeartButton extends StatefulWidget {
  final Future<void> Function() onTap;

  const _HeartButton({
    required this.onTap,
  });

  @override
  State<_HeartButton> createState() => _HeartButtonState();
}

class _HeartButtonState extends State<_HeartButton> {
  double _scale = 1;
  bool _isBusy = false;

  void _press(bool value) {
    if (!mounted) return;

    setState(() => _scale = value ? 0.86 : 1);
  }

  Future<void> _handleTap() async {
    if (_isBusy) return;

    setState(() => _isBusy = true);

    await widget.onTap();

    if (!mounted) return;

    setState(() {
      _isBusy = false;
      _scale = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _press(true),
      onTapUp: (_) => _press(false),
      onTapCancel: () => _press(false),
      onTap: _handleTap,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutBack,
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.96),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withValues(alpha: 0.18),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: _isBusy
              ? const Padding(
            padding: EdgeInsets.all(12),
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.error,
            ),
          )
              : const Icon(
            Icons.favorite_rounded,
            color: AppColors.error,
            size: 22,
          ),
        ),
      ),
    );
  }
}

class _PriceBadge extends StatelessWidget {
  final double price;

  const _PriceBadge({
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryDark,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.38),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Text(
        '\$${price.toStringAsFixed(2)}',
        style: const TextStyle(
          color: AppColors.white,
          fontWeight: FontWeight.w900,
          fontSize: 12.5,
        ),
      ),
    );
  }
}

class _QuantityBadge extends StatelessWidget {
  final int quantity;

  const _QuantityBadge({
    required this.quantity,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: AppColors.primarySoft.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Text(
        '$quantity left',
        style: const TextStyle(
          color: AppColors.primaryDark,
          fontWeight: FontWeight.w900,
          fontSize: 10.5,
        ),
      ),
    );
  }
}

class _FoodImage extends StatelessWidget {
  final String? path;

  const _FoodImage({
    required this.path,
  });

  bool _isFile(String? value) {
    if (value == null || value.trim().isEmpty) return false;

    return File(value.trim()).existsSync();
  }

  bool _isAsset(String? value) {
    if (value == null || value.trim().isEmpty) return false;

    return value.trim().startsWith('assets/');
  }

  @override
  Widget build(BuildContext context) {
    final cleanPath = path?.trim();

    if (_isFile(cleanPath)) {
      return Image.file(
        File(cleanPath!),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const _FoodFallback(),
      );
    }

    if (_isAsset(cleanPath)) {
      return Image.asset(
        cleanPath!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const _FoodFallback(),
      );
    }

    return const _FoodFallback();
  }
}

// fallback image shown if food image is missing
class _FoodFallback extends StatelessWidget {
  const _FoodFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primarySoft,
      child: const Icon(
        Icons.fastfood_rounded,
        color: AppColors.primaryDark,
        size: 38,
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

// animated empty state for no favorites
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.92, end: 1),
          duration: const Duration(milliseconds: 520),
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
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryDark.withValues(alpha: 0.13),
                      blurRadius: 22,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.favorite_border_rounded,
                  color: AppColors.primaryDark,
                  size: 44,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'No favorites yet',
                style: TextStyle(
                  color: AppColors.textDark,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Save meals you like and find them here later.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textMedium,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}