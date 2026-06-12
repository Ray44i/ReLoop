import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:reloop/core/routes/app_routes.dart';
import 'package:reloop/core/theme/app_colors.dart';
import 'package:reloop/logic/providers/auth_provider.dart';
import 'package:reloop/logic/providers/food_provider.dart';
import 'package:reloop/models/food_item_model.dart';
import 'package:reloop/widgets/empty_state_widget.dart';
import 'package:reloop/widgets/food_card.dart';
import 'package:reloop/widgets/section_title.dart';

class HomeListSection extends StatelessWidget {
  final List<FoodItem> foods;
  final bool showNearbyOnly;
  final TextEditingController searchController;
  final String selectedCategory;
  final ValueChanged<String> onCategoryChanged;

  const HomeListSection({
    super.key,
    required this.foods,
    required this.showNearbyOnly,
    required this.searchController,
    required this.selectedCategory,
    required this.onCategoryChanged,
  });

  List<String> get _categories => const [
    'All',
    'Bakery',
    'Cafe',
    'Grocery',
    'Meals',
  ];

  @override
  Widget build(BuildContext context) {
    final searchText = searchController.text.toLowerCase().trim();
    final userId = context.watch<AuthProvider>().currentUser?.id;
    final foodProvider = context.watch<FoodProvider>();

    final filteredFoods = foods.where((food) {
      final matchesSearch =
          food.title.toLowerCase().contains(searchText) ||
              food.category.toLowerCase().contains(searchText) ||
              food.description.toLowerCase().contains(searchText);

      final matchesCategory = selectedCategory == 'All' ||
          food.category.toLowerCase() == selectedCategory.toLowerCase();

      return matchesSearch && matchesCategory;
    }).toList();

    return SliverList(
      delegate: SliverChildListDelegate([
        const SizedBox(height: 4),

        SizedBox(
          height: 44,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final category = _categories[index];
              final selected = selectedCategory == category;

              return GestureDetector(
                onTap: () => onCategoryChanged(category),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.primaryDark
                        : AppColors.surface.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: selected
                          ? AppColors.primaryDark
                          : AppColors.border.withValues(alpha: 0.85),
                    ),
                    boxShadow: selected
                        ? [
                      BoxShadow(
                        color: AppColors.greenShadow.withValues(
                          alpha: 0.35,
                        ),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ]
                        : null,
                  ),
                  child: Text(
                    category,
                    style: TextStyle(
                      color: selected ? AppColors.white : AppColors.textDark,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 24),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: SectionTitle(
            title: showNearbyOnly ? 'Nearby Listings' : 'Available Listings',
            actionText: '${filteredFoods.length} items',
          ),
        ),

        const SizedBox(height: 14),

        if (filteredFoods.isEmpty)
          Padding(
            padding: const EdgeInsets.all(18),
            child: EmptyStateWidget(
              icon: showNearbyOnly
                  ? Icons.location_off_rounded
                  : Icons.fastfood_rounded,
              title: showNearbyOnly
                  ? 'No nearby deals found'
                  : 'No items found',
              subtitle: showNearbyOnly
                  ? 'Try viewing all deals or update your location from Profile'
                  : 'Try another search or category',
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              children: filteredFoods.map((food) {
                final isFav = userId != null && food.id != null
                    ? foodProvider.isFavorite(userId, food.id!)
                    : false;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: FoodCard(
                    title: food.title,
                    subtitle: '${food.category} • ${food.expiryTime}',
                    price: '\$${food.discountedPrice.toStringAsFixed(2)}',
                    imagePath: food.imagePath,
                    badgeText:
                    food.quantity > 0 ? '${food.quantity} left' : null,
                    isFavorite: isFav,
                    onFavoriteTap: () async {
                      if (userId == null || food.id == null) return;

                      await context.read<FoodProvider>().toggleFavorite(
                        userId: userId,
                        foodItemId: food.id!,
                      );
                    },
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.foodDetail,
                        arguments: food.id,
                      );
                    },
                  ),
                );
              }).toList(),
            ),
          ),

        const SizedBox(height: 160),
      ]),
    );
  }
}