import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:latlong2/latlong.dart';

import 'package:reloop/core/theme/app_colors.dart';
import 'package:reloop/logic/providers/auth_provider.dart';
import 'package:reloop/logic/providers/food_provider.dart';
import 'package:reloop/logic/providers/store_provider.dart';
import 'package:reloop/models/food_item_model.dart';
import 'package:reloop/models/store_model.dart';
import 'package:reloop/widgets/home/home_featured.dart';
import 'package:reloop/widgets/home/home_header.dart';
import 'package:reloop/widgets/home/home_list_section.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController =
  TextEditingController();

  String _selectedCategory = 'All';
  bool _showNearbyOnly = false;

  // maximum nearby distance radius
  static const double _nearbyRadiusKm = 5;

  @override
  void initState() {
    super.initState();

    _searchController.addListener(() => setState(() {}));

    // load foods and stores after page opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _refreshPage();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // reload foods and stores
  Future<void> _refreshPage() async {
    final userId =
        context.read<AuthProvider>().currentUser?.id;

    final foodProvider = context.read<FoodProvider>();
    final storeProvider = context.read<StoreProvider>();

    if (userId == null) {
      await foodProvider.loadFoods();
    } else {
      await foodProvider.loadHomeData(userId);
    }

    await storeProvider.loadAllStores();
  }

  // find store related to selected food item
  StoreModel? _storeForFood(
      List<StoreModel> stores,
      FoodItem food,
      ) {
    for (final store in stores) {
      if (store.providerId == food.providerId) {
        return store;
      }
    }

    return null;
  }

  // calculate distance between user and store
  double _distanceKm(LatLng a, LatLng b) {
    const distance = Distance();

    return distance.as(
      LengthUnit.Kilometer,
      a,
      b,
    );
  }

  // filter nearby foods based on user location
  List<FoodItem> _nearbyFoods({
    required List<FoodItem> foods,
    required List<StoreModel> stores,
    required double? userLat,
    required double? userLng,
  }) {
    if (userLat == null || userLng == null) {
      return foods;
    }

    final userPoint = LatLng(userLat, userLng);

    final nearby = foods.where((food) {
      final store = _storeForFood(stores, food);

      if (store == null) return false;

      final km = _distanceKm(
        userPoint,
        LatLng(store.latitude, store.longitude),
      );

      return km <= _nearbyRadiusKm;
    }).toList();

    // sort nearby foods by shortest distance
    nearby.sort((a, b) {
      final storeA = _storeForFood(stores, a);
      final storeB = _storeForFood(stores, b);

      if (storeA == null || storeB == null) return 0;

      final d1 = _distanceKm(
        userPoint,
        LatLng(storeA.latitude, storeA.longitude),
      );

      final d2 = _distanceKm(
        userPoint,
        LatLng(storeB.latitude, storeB.longitude),
      );

      return d1.compareTo(d2);
    });

    return nearby;
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final foodProvider = context.watch<FoodProvider>();
    final storeProvider = context.watch<StoreProvider>();

    final user = authProvider.currentUser;
    final locationName = user?.locationName;
    final stores = storeProvider.stores;

    // get only available food items
    final availableFoods = foodProvider.foods
        .where((food) => food.isAvailable)
        .toList();

    final nearbyFoods = _nearbyFoods(
      foods: availableFoods,
      stores: stores,
      userLat: user?.latitude,
      userLng: user?.longitude,
    );

    // switch between all deals and nearby deals
    final List<FoodItem> visibleFoods =
    _showNearbyOnly ? nearbyFoods : availableFoods;

    final isLoading =
        foodProvider.isLoading || storeProvider.isLoading;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.softGradient,
        ),
        child: RefreshIndicator(
          color: AppColors.primaryDark,
          backgroundColor: Colors.white,
          onRefresh: _refreshPage,
          child: isLoading
              ? const Center(
            child: CircularProgressIndicator(
              color: AppColors.primaryDark,
            ),
          )
              : CustomScrollView(
            physics:
            const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: HomeHeader(
                  userName: user?.name,
                  searchController: _searchController,
                  onRefresh: _refreshPage,
                ),
              ),

              SliverToBoxAdapter(
                child: _LocationBanner(
                  locationName: locationName,
                  nearbyCount: nearbyFoods.length,
                  totalCount: availableFoods.length,
                  showNearbyOnly: _showNearbyOnly,
                ),
              ),

              SliverToBoxAdapter(
                child: _HomeDealToggle(
                  showNearbyOnly: _showNearbyOnly,
                  nearbyCount: nearbyFoods.length,
                  totalCount: availableFoods.length,
                  hasLocation: user?.latitude != null &&
                      user?.longitude != null,
                  onAllTap: () {
                    setState(() {
                      _showNearbyOnly = false;
                    });
                  },
                  onNearbyTap: () {
                    setState(() {
                      _showNearbyOnly = true;
                    });
                  },
                ),
              ),

              SliverToBoxAdapter(
                child: HomeFeatured(
                  foods: visibleFoods,
                  sectionTitle: _showNearbyOnly
                      ? 'Best Deal Near You'
                      : 'Best Deal Today',
                  smallSectionTitle: _showNearbyOnly
                      ? 'Near You'
                      : 'Featured Deals',
                ),
              ),

              HomeListSection(
                foods: visibleFoods,
                showNearbyOnly: _showNearbyOnly,
                searchController: _searchController,
                selectedCategory: _selectedCategory,
                onCategoryChanged: (category) {
                  setState(() {
                    _selectedCategory = category;
                  });
                },
              ),

              const SliverToBoxAdapter(
                child: SizedBox(height: 105),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// location info banner
class _LocationBanner extends StatelessWidget {
  final String? locationName;
  final int nearbyCount;
  final int totalCount;
  final bool showNearbyOnly;

  const _LocationBanner({
    required this.locationName,
    required this.nearbyCount,
    required this.totalCount,
    required this.showNearbyOnly,
  });

  @override
  Widget build(BuildContext context) {
    final hasLocation = locationName != null &&
        locationName!.trim().isNotEmpty;

    final subtitle = hasLocation
        ? showNearbyOnly
        ? '$locationName • $nearbyCount nearby deals'
        : '$locationName • viewing all $totalCount deals'
        : 'Choose your area from Profile to see nearby deals.';

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 14),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.86),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.10),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDark.withValues(
                alpha: 0.08,
              ),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                gradient: AppColors.mainGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.location_on_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    hasLocation
                        ? showNearbyOnly
                        ? 'Deals near you'
                        : 'Showing all deals'
                        : 'Set your location',
                    style: const TextStyle(
                      color: AppColors.textDark,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textMedium,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),

            Icon(
              hasLocation
                  ? Icons.verified_rounded
                  : Icons.arrow_forward_ios_rounded,
              color: hasLocation
                  ? AppColors.primary
                  : AppColors.textMedium,
              size: hasLocation ? 22 : 16,
            ),
          ],
        ),
      ),
    );
  }
}

// top filter buttons for all and nearby deals
class _HomeDealToggle extends StatelessWidget {
  final bool showNearbyOnly;
  final int nearbyCount;
  final int totalCount;
  final bool hasLocation;
  final VoidCallback onAllTap;
  final VoidCallback onNearbyTap;

  const _HomeDealToggle({
    required this.showNearbyOnly,
    required this.nearbyCount,
    required this.totalCount,
    required this.hasLocation,
    required this.onAllTap,
    required this.onNearbyTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
      child: Row(
        children: [
          _HomeFilterChip(
            label: 'All Deals',
            count: totalCount,
            selected: !showNearbyOnly,
            onTap: onAllTap,
          ),

          const SizedBox(width: 10),

          _HomeFilterChip(
            label: 'Nearby',
            count: nearbyCount,
            selected: showNearbyOnly,
            onTap: hasLocation ? onNearbyTap : () {},
          ),
        ],
      ),
    );
  }
}

// animated filter chip used in home page
class _HomeFilterChip extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _HomeFilterChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(
            vertical: 13,
          ),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primaryDark
                : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected
                  ? AppColors.primaryDark
                  : AppColors.primary.withValues(
                alpha: 0.14,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryDark.withValues(
                  alpha: selected ? 0.16 : 0.06,
                ),
                blurRadius: 14,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Text(
            '$label ($count)',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected
                  ? Colors.white
                  : AppColors.primaryDark,
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}