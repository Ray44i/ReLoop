import 'dart:io';

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'package:reloop/core/theme/app_colors.dart';
import 'package:reloop/models/food_item_model.dart';
import 'package:reloop/models/provider_map_info.dart';
import 'package:reloop/models/store_model.dart';

class NearbyDealsSheet extends StatelessWidget {
  final List<FoodItem> filteredFoods;
  final List<StoreModel> stores;
  final int? selectedFoodId;
  final LatLng distanceCenter;
  final FoodItem? selectedFood;
  final StoreModel? selectedStore;
  final LatLng selectedPoint;
  final ProviderMapInfo Function(StoreModel store) mapInfoFromStore;
  final StoreModel? Function(List<StoreModel> stores, FoodItem food) storeForFood;
  final bool Function(StoreModel? store) hasStoreImage;
  final IconData Function(String category) iconForCategory;
  final double Function(LatLng a, LatLng b) calculateDistanceKm;
  final String Function(double km) formatDistance;
  final void Function(FoodItem food, LatLng point) onSelectFood;
  final VoidCallback onFocusSelected;
  final VoidCallback onViewSelectedDeal;

  const NearbyDealsSheet({
    super.key,
    required this.filteredFoods,
    required this.stores,
    required this.selectedFoodId,
    required this.distanceCenter,
    required this.selectedFood,
    required this.selectedStore,
    required this.selectedPoint,
    required this.mapInfoFromStore,
    required this.storeForFood,
    required this.hasStoreImage,
    required this.iconForCategory,
    required this.calculateDistanceKm,
    required this.formatDistance,
    required this.onSelectFood,
    required this.onFocusSelected,
    required this.onViewSelectedDeal,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return DraggableScrollableSheet(
      initialChildSize: 0.22,
      minChildSize: 0.16,
      maxChildSize: 0.64,
      snap: true,
      snapSizes: const [0.16, 0.36, 0.64],
      builder: (context, scrollController) {
        return Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 18 + bottomPadding),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.97),
              borderRadius: BorderRadius.circular(34),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.75),
                width: 1.3,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 32,
                  offset: const Offset(0, -10),
                ),
                BoxShadow(
                  color: AppColors.primaryDark.withValues(alpha: 0.10),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: CustomScrollView(
              controller: scrollController,
              physics: const BouncingScrollPhysics(),
              slivers: [
                const SliverToBoxAdapter(child: SizedBox(height: 10)),
                const SliverToBoxAdapter(child: _DragHandle()),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: _Header(count: filteredFoods.length),
                  ),
                ),
                if (selectedFood != null && selectedStore != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: _SelectedMiniCard(
                        food: selectedFood!,
                        store: selectedStore!,
                        hasLogo: hasStoreImage(selectedStore),
                        distanceText: formatDistance(
                          calculateDistanceKm(distanceCenter, selectedPoint),
                        ),
                        icon: iconForCategory(selectedStore!.category),
                        onFocus: onFocusSelected,
                        onViewDeal: onViewSelectedDeal,
                      ),
                    ),
                  ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 160),
                  sliver: SliverList.separated(
                    itemCount: filteredFoods.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final food = filteredFoods[index];
                      final store = storeForFood(stores, food);

                      if (store == null) return const SizedBox.shrink();

                      final point = LatLng(store.latitude, store.longitude);
                      final isSelected = food.id == selectedFoodId;

                      return _DealListTile(
                        food: food,
                        store: store,
                        hasLogo: hasStoreImage(store),
                        isSelected: isSelected,
                        distanceText: formatDistance(
                          calculateDistanceKm(distanceCenter, point),
                        ),
                        iconForCategory: iconForCategory,
                        onTap: () => onSelectFood(food, point),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SelectedMiniCard extends StatelessWidget {
  final FoodItem food;
  final StoreModel store;
  final bool hasLogo;
  final String distanceText;
  final IconData icon;
  final VoidCallback onFocus;
  final VoidCallback onViewDeal;

  const _SelectedMiniCard({
    required this.food,
    required this.store,
    required this.hasLogo,
    required this.distanceText,
    required this.icon,
    required this.onFocus,
    required this.onViewDeal,
  });

  @override
  Widget build(BuildContext context) {
    final saved = food.originalPrice - food.discountedPrice;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primarySoft.withValues(alpha: 0.72),
            AppColors.primaryMist.withValues(alpha: 0.95),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: AppColors.primaryDark.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        children: [
          _StoreLogo(
            store: store,
            hasLogo: hasLogo,
            isSelected: true,
            icon: icon,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  store.storeName.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.primaryDark,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  food.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textMedium,
                    fontSize: 12.4,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 7),
                Wrap(
                  spacing: 6,
                  runSpacing: 5,
                  children: [
                    _MiniPill(icon: Icons.near_me_rounded, text: distanceText),
                    _MiniPill(icon: Icons.schedule_rounded, text: food.expiryTime),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primaryDark,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryDark.withValues(alpha: 0.22),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Text(
                  '\$${food.discountedPrice.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 13.5,
                  ),
                ),
              ),
              if (saved > 0) ...[
                const SizedBox(height: 4),
                Text(
                  'save \$${saved.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: AppColors.textLight,
                    fontWeight: FontWeight.w800,
                    fontSize: 10,
                  ),
                ),
              ],
              const SizedBox(height: 7),
              Row(
                children: [
                  _SmallActionButton(
                    icon: Icons.center_focus_strong_rounded,
                    onTap: onFocus,
                  ),
                  const SizedBox(width: 6),
                  _SmallActionButton(
                    icon: Icons.arrow_forward_rounded,
                    filled: true,
                    onTap: onViewDeal,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SmallActionButton extends StatelessWidget {
  final IconData icon;
  final bool filled;
  final VoidCallback onTap;

  const _SmallActionButton({
    required this.icon,
    required this.onTap,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? AppColors.primaryDark : Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 31,
          height: 31,
          child: Icon(
            icon,
            size: 17,
            color: filled ? Colors.white : AppColors.primaryDark,
          ),
        ),
      ),
    );
  }
}

class _DealListTile extends StatelessWidget {
  final FoodItem food;
  final StoreModel store;
  final bool hasLogo;
  final bool isSelected;
  final String distanceText;
  final IconData Function(String category) iconForCategory;
  final VoidCallback onTap;

  const _DealListTile({
    required this.food,
    required this.store,
    required this.hasLogo,
    required this.isSelected,
    required this.distanceText,
    required this.iconForCategory,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final saveAmount = food.originalPrice - food.discountedPrice;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(23),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 230),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primarySoft : const Color(0xFFFCFFFC),
            borderRadius: BorderRadius.circular(23),
            border: Border.all(
              color: isSelected ? AppColors.primaryDark : AppColors.borderSoft,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              _StoreLogo(
                store: store,
                hasLogo: hasLogo,
                isSelected: isSelected,
                icon: iconForCategory(store.category),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: _DealInfo(
                  food: food,
                  store: store,
                  isSelected: isSelected,
                  distanceText: distanceText,
                ),
              ),
              const SizedBox(width: 8),
              _PriceAndSelect(
                price: food.discountedPrice,
                saveAmount: saveAmount,
                isSelected: isSelected,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoreLogo extends StatelessWidget {
  final StoreModel store;
  final bool hasLogo;
  final bool isSelected;
  final IconData icon;

  const _StoreLogo({
    required this.store,
    required this.hasLogo,
    required this.isSelected,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: isSelected ? 50 : 46,
      height: isSelected ? 50 : 46,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? AppColors.primaryDark : Colors.white,
          width: 2,
        ),
      ),
      child: ClipOval(
        child: hasLogo
            ? Image.file(
          File(store.imagePath!.trim()),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _StoreFallback(icon: icon),
        )
            : _StoreFallback(icon: icon),
      ),
    );
  }
}

class _DealInfo extends StatelessWidget {
  final FoodItem food;
  final StoreModel store;
  final bool isSelected;
  final String distanceText;

  const _DealInfo({
    required this.food,
    required this.store,
    required this.isSelected,
    required this.distanceText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          store.storeName.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: isSelected ? AppColors.primaryDark : AppColors.textDark,
            fontSize: 13.2,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          food.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textMedium,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 5,
          children: [
            _MiniPill(icon: Icons.near_me_rounded, text: distanceText),
            _MiniPill(icon: Icons.schedule_rounded, text: food.expiryTime),
          ],
        ),
      ],
    );
  }
}

class _PriceAndSelect extends StatelessWidget {
  final double price;
  final double saveAmount;
  final bool isSelected;

  const _PriceAndSelect({
    required this.price,
    required this.saveAmount,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryDark : AppColors.primarySoft,
            borderRadius: BorderRadius.circular(17),
          ),
          child: Text(
            '\$${price.toStringAsFixed(2)}',
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.primaryDark,
              fontWeight: FontWeight.w900,
              fontSize: 13,
            ),
          ),
        ),
        if (saveAmount > 0) ...[
          const SizedBox(height: 4),
          Text(
            'save \$${saveAmount.toStringAsFixed(0)}',
            style: const TextStyle(
              color: AppColors.textLight,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
        const SizedBox(height: 6),
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: 21,
          height: 21,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryDark : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: isSelected ? AppColors.primaryDark : AppColors.borderSoft,
              width: 1.4,
            ),
          ),
          child: isSelected
              ? const Icon(Icons.check_rounded, color: Colors.white, size: 14)
              : const Icon(
            Icons.arrow_forward_ios_rounded,
            color: AppColors.textLight,
            size: 9,
          ),
        ),
      ],
    );
  }
}

class _MiniPill extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MiniPill({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: AppColors.primaryDark),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              color: AppColors.textLight,
              fontSize: 10.4,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _StoreFallback extends StatelessWidget {
  final IconData icon;

  const _StoreFallback({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primarySoft,
      child: Icon(
        icon,
        color: AppColors.primaryDark,
        size: 22,
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final int count;

  const _Header({required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 39,
          height: 39,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primaryDark, AppColors.primary],
            ),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.eco_rounded,
            color: Colors.white,
            size: 21,
          ),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Nearby Deals',
                style: TextStyle(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w900,
                  fontSize: 16.5,
                ),
              ),
              SizedBox(height: 1),
              Text(
                'Drag up to browse all offers',
                style: TextStyle(
                  color: AppColors.textLight,
                  fontWeight: FontWeight.w700,
                  fontSize: 11.2,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.borderSoft),
          ),
          child: Text(
            '$count deals',
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w900,
              fontSize: 11.8,
            ),
          ),
        ),
      ],
    );
  }
}

class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 44,
        height: 5,
        decoration: BoxDecoration(
          color: AppColors.borderSoft,
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}