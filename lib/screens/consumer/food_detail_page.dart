import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/services/sound_service.dart';
import '../../core/theme/app_colors.dart';
import '../../logic/providers/auth_provider.dart';
import '../../logic/providers/food_provider.dart';
import '../../logic/providers/order_provider.dart';
import '../../logic/providers/rating_provider.dart';
import '../../widgets/consumer/food_detail_widgets.dart';
import '../../widgets/consumer/rating_bottom_sheet.dart';

class FoodDetailPage extends StatelessWidget {
  const FoodDetailPage({super.key});

  // calculate food discount percentage
  double _discountPercent(double originalPrice, double discountedPrice) {
    if (originalPrice <= 0) return 0;

    final percent = ((originalPrice - discountedPrice) / originalPrice) * 100;

    return percent.clamp(0, 100);
  }

  void _showSnack(
      BuildContext context,
      String message,
      ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.primaryDark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  // open rating bottom sheet after completed orders
  Future<void> _openRatingSheet({
    required BuildContext context,
    required int userId,
    required int foodItemId,
    required String foodTitle,
  }) async {
    final ratingProvider = context.read<RatingProvider>();

    await SoundService.play('popup.mp3');

    if (!context.mounted) return;

    await ratingProvider.loadUserRating(
      userId: userId,
      foodItemId: foodItemId,
    );

    if (!context.mounted) return;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return RatingBottomSheet(
          userId: userId,
          foodItemId: foodItemId,
          foodTitle: foodTitle,
        );
      },
    );
  }

  // handle add/remove favorite action
  Future<void> _toggleFavorite({
    required BuildContext context,
    required int userId,
    required int foodItemId,
  }) async {
    final foodActions = context.read<FoodProvider>();

    await SoundService.play('popup.mp3');

    await foodActions.toggleFavorite(
      userId: userId,
      foodItemId: foodItemId,
    );

    if (!context.mounted) return;

    final nowFavorite = foodActions.isFavorite(
      userId,
      foodItemId,
    );

    _showSnack(
      context,
      nowFavorite ? 'Added to favorites' : 'Removed from favorites',
    );
  }

  @override
  Widget build(BuildContext context) {
    final foodId = ModalRoute.of(context)?.settings.arguments as int?;

    final foodProvider = context.watch<FoodProvider>();
    final authProvider = context.watch<AuthProvider>();

    // get current selected food item
    final food = foodId != null ? foodProvider.getFoodById(foodId) : null;
    final currentUser = authProvider.currentUser;

    if (food == null || food.id == null) {
      return const Scaffold(
        body: Center(
          child: Text('Food item not found'),
        ),
      );
    }

    // check if current food is already in favorites
    final isFavorite = currentUser != null && currentUser.id != null
        ? foodProvider.isFavorite(currentUser.id!, food.id!)
        : false;

    final savings = food.originalPrice - food.discountedPrice;

    final discountPercent = _discountPercent(
      food.originalPrice,
      food.discountedPrice,
    ).round();

    final rating = food.ratingCount > 0 ? food.rating : null;
    final reviewCount = food.ratingCount;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 390,
                  pinned: true,
                  elevation: 0,
                  backgroundColor: AppColors.primaryDark,
                  leading: Padding(
                    padding: const EdgeInsets.all(8),
                    child: CircleActionButton(
                      icon: Icons.arrow_back_rounded,
                      onTap: () async {
                        await SoundService.play('swipe.mp3');

                        if (!context.mounted) return;

                        Navigator.pop(context);
                      },
                    ),
                  ),
                  actions: [
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: CircleActionButton(
                        icon: isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        iconColor:
                        isFavorite ? Colors.redAccent : Colors.black87,
                        onTap: () async {
                          if (currentUser == null || currentUser.id == null) {
                            _showSnack(context, 'Please sign in first');
                            return;
                          }

                          await _toggleFavorite(
                            context: context,
                            userId: currentUser.id!,
                            foodItemId: food.id!,
                          );
                        },
                      ),
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        FoodHeroImage(imagePath: food.imagePath),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.08),
                                Colors.black.withValues(alpha: 0.22),
                                Colors.black.withValues(alpha: 0.82),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 22,
                          right: 22,
                          bottom: 30,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  HeroChip(
                                    icon: food.isAvailable
                                        ? Icons.check_circle_outline_rounded
                                        : Icons.cancel_outlined,
                                    label: food.isAvailable
                                        ? 'Available now'
                                        : 'Unavailable',
                                    isDark: true,
                                  ),
                                  HeroChip(
                                    label: '$discountPercent% OFF',
                                  ),
                                  if (rating != null)
                                    HeroChip(
                                      icon: Icons.star_rounded,
                                      label:
                                      '${rating.toStringAsFixed(1)} Rating',
                                    ),
                                  HeroChip(
                                    label: '${food.quantity} left',
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                food.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 34,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  height: 1.05,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${food.category} • Pick up by ${food.expiryTime}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.82),
                                  fontSize: 15,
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
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 24, 22, 118),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          food.description.trim().isEmpty
                              ? 'Fresh discounted food ready to be rescued before it goes to waste.'
                              : food.description,
                          style: const TextStyle(
                            fontSize: 15.5,
                            color: AppColors.textMedium,
                            height: 1.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            InfoChip(
                              icon: Icons.storefront_outlined,
                              title: food.category,
                            ),
                            InfoChip(
                              icon: Icons.access_time_rounded,
                              title: 'Pickup',
                              subtitle: food.expiryTime,
                            ),
                            InfoChip(
                              icon: Icons.inventory_2_outlined,
                              title: 'Qty',
                              subtitle: '${food.quantity} left',
                            ),
                            InfoChip(
                              icon: Icons.star_rounded,
                              title: 'Rating',
                              subtitle: rating == null
                                  ? 'No ratings yet'
                                  : rating.toStringAsFixed(1),
                            ),
                            InfoChip(
                              icon: food.isAvailable
                                  ? Icons.check_circle_outline_rounded
                                  : Icons.cancel_outlined,
                              title: food.isAvailable ? 'Available' : 'Closed',
                            ),
                          ],
                        ),
                        const SizedBox(height: 26),
                        PriceCard(
                          price: food.discountedPrice,
                          originalPrice: food.originalPrice,
                          savings: savings,
                        ),
                        const SizedBox(height: 18),

                        // allow rating only after completed orders
                        FutureBuilder<bool>(
                          future: currentUser == null || currentUser.id == null
                              ? Future.value(false)
                              : context
                              .read<OrderProvider>()
                              .hasCompletedOrderForFood(
                            userId: currentUser.id!,
                            foodItemId: food.id!,
                          ),
                          builder: (context, snapshot) {
                            final canRate = snapshot.data ?? false;

                            return ReviewCard(
                              rating: rating,
                              reviewCount: reviewCount,
                              canRate: canRate,
                              onRateTap: !canRate ||
                                  currentUser == null ||
                                  currentUser.id == null
                                  ? null
                                  : () => _openRatingSheet(
                                context: context,
                                userId: currentUser.id!,
                                foodItemId: food.id!,
                                foodTitle: food.title,
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 18),
                        const EcoCard(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 20),
              color: AppColors.background,
              child: SizedBox(
                height: 62,
                width: double.infinity,
                child: ElevatedButton(
                  // continue to payment page if food is available
                  onPressed: food.isAvailable
                      ? () async {
                    await SoundService.play('success.mp3');

                    if (!context.mounted) return;

                    Navigator.pushNamed(
                      context,
                      AppRoutes.payment,
                      arguments: food.id,
                    );
                  }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryDark,
                    disabledBackgroundColor: AppColors.textLight,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.payment_rounded),
                      const SizedBox(width: 12),
                      Text(
                        food.isAvailable
                            ? 'Continue to Payment'
                            : 'Currently Unavailable',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}