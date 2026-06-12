import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import 'package:reloop/core/routes/app_routes.dart';
import 'package:reloop/core/theme/app_colors.dart';
import 'package:reloop/logic/providers/auth_provider.dart';
import 'package:reloop/logic/providers/food_provider.dart';
import 'package:reloop/logic/providers/store_provider.dart';
import 'package:reloop/models/food_item_model.dart';
import 'package:reloop/models/provider_map_info.dart';
import 'package:reloop/models/store_model.dart';
import 'package:reloop/widgets/map/empty_map_state.dart';
import 'package:reloop/widgets/map/map_top_filter_panel.dart';
import 'package:reloop/widgets/map/map_zoom_controls.dart';
import 'package:reloop/widgets/map/nearby_deals_sheet.dart';

class MapViewPage extends StatefulWidget {
  const MapViewPage({super.key});

  @override
  State<MapViewPage> createState() => _MapViewPageState();
}

class _MapViewPageState extends State<MapViewPage> {
  final MapController _mapController = MapController();

  final LatLng _fallbackCenter = const LatLng(41.0082, 28.9784);

  int? _selectedFoodId;
  String _selectedCategory = 'All';
  LatLng? _currentMapCenter;

  final List<String> _categories = const [
    'All',
    'Bakery',
    'Cafe',
    'Grocery',
    'Restaurant',
  ];

  @override
  void initState() {
    super.initState();

    // load foods and stores when map opens
    Future.microtask(() async {
      if (!mounted) return;
      await context.read<FoodProvider>().loadFoods();

      if (!mounted) return;
      await context.read<StoreProvider>().loadAllStores();

      if (!mounted) return;
      _goToSavedUserLocation();
    });
  }

  LatLng _smartCenterFromStores(List<StoreModel> stores) {
    final validStores = stores.where((store) {
      return store.latitude != 0 && store.longitude != 0;
    }).toList();

    if (validStores.isEmpty) return _fallbackCenter;

    final lat = validStores
        .map((store) => store.latitude)
        .reduce((a, b) => a + b) /
        validStores.length;

    final lng = validStores
        .map((store) => store.longitude)
        .reduce((a, b) => a + b) /
        validStores.length;

    return LatLng(lat, lng);
  }

  // move map to saved user location from profile
  void _goToSavedUserLocation() {
    final user = context.read<AuthProvider>().currentUser;

    if (user?.latitude == null || user?.longitude == null) return;

    final savedLocation = LatLng(user!.latitude!, user.longitude!);

    setState(() => _currentMapCenter = savedLocation);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _mapController.move(savedLocation, 14);
    });
  }

  // get current device location
  Future<void> _goToNearbyCenter(List<StoreModel> stores) async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (!mounted) return;

        _showMapSnack(
          message: 'Location permission is needed to show nearby deals.',
          isError: true,
        );
        return;
      }

      final serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        if (!mounted) return;

        _showMapSnack(
          message: 'Please turn on location services first.',
          isError: true,
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final userLocation = LatLng(
        position.latitude,
        position.longitude,
      );

      if (!mounted) return;

      setState(() => _currentMapCenter = userLocation);
      _mapController.move(userLocation, 14);

      _showMapSnack(
        message: 'Showing deals around your location',
      );
    } catch (_) {
      if (!mounted) return;

      _showMapSnack(
        message: 'Could not get your location right now.',
        isError: true,
      );
    }
  }

  void _showMapSnack({
    required String message,
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? AppColors.error : AppColors.primaryDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  double _calculateDistanceKm(LatLng a, LatLng b) {
    const distance = Distance();
    return distance.as(LengthUnit.Kilometer, a, b);
  }

  String _formatDistance(double km) {
    if (km < 0.1) return 'nearby';
    if (km < 1) return '${(km * 1000).round()} m';

    return '${km.toStringAsFixed(1)} km';
  }

  void _selectFood(FoodItem food, LatLng point, {double zoom = 15.5}) {
    setState(() {
      _selectedFoodId = food.id;
      _currentMapCenter = point;
    });

    _mapController.move(point, zoom);
  }

  void _openSelectedFoodDetail(FoodItem? selectedFood) {
    if (selectedFood == null || selectedFood.id == null) {
      _showMapSnack(
        message: 'This listing is not available right now',
        isError: true,
      );
      return;
    }

    Navigator.pushNamed(
      context,
      AppRoutes.foodDetail,
      arguments: selectedFood.id,
    );
  }

  Color _markerColorForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'bakery':
        return const Color(0xFF8A6A24);
      case 'cafe':
        return const Color(0xFF2D6A2E);
      case 'grocery':
        return const Color(0xFF4F7D2B);
      case 'restaurant':
        return const Color(0xFF1F5A32);
      default:
        return AppColors.primaryDark;
    }
  }

  IconData _iconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'bakery':
        return Icons.bakery_dining_outlined;
      case 'cafe':
        return Icons.local_cafe_outlined;
      case 'grocery':
        return Icons.local_grocery_store_outlined;
      case 'restaurant':
        return Icons.restaurant_outlined;
      default:
        return Icons.storefront_outlined;
    }
  }

  StoreModel? _storeForFood(List<StoreModel> stores, FoodItem food) {
    for (final store in stores) {
      if (store.providerId == food.providerId) return store;
    }

    return null;
  }

  bool _hasStoreImage(StoreModel? store) {
    if (store?.imagePath == null) return false;

    final path = store!.imagePath!.trim();
    if (path.isEmpty) return false;

    return File(path).existsSync();
  }

  ProviderMapInfo _mapInfoFromStore(StoreModel store) {
    return ProviderMapInfo(
      businessName: store.storeName,
      address: store.locationName,
      category: store.category,
      point: LatLng(store.latitude, store.longitude),
      icon: _iconForCategory(store.category),
      color: AppColors.primarySoft,
      imagePath: store.imagePath,
    );
  }

  Widget _buildPremiumMarker({
    required FoodItem food,
    required StoreModel store,
    required bool isSelected,
    required Color markerColor,
  }) {
    final hasLogo = _hasStoreImage(store);

    return AnimatedScale(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutBack,
      scale: isSelected ? 1.08 : 1,
      child: SizedBox(
        width: isSelected ? 92 : 82,
        height: isSelected ? 100 : 90,
        child: Stack(
          alignment: Alignment.topCenter,
          clipBehavior: Clip.none,
          children: [
            if (isSelected)
              Positioned(
                top: 52,
                child: Container(
                  width: 42,
                  height: 12,
                  decoration: BoxDecoration(
                    color: markerColor.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                        color: markerColor.withValues(alpha: 0.18),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),
            Positioned(
              top: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: markerColor,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: markerColor.withValues(alpha: 0.32),
                      blurRadius: 13,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Text(
                  '\$${food.discountedPrice.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11.3,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 30,
              child: Container(
                width: isSelected ? 58 : 52,
                height: isSelected ? 58 : 52,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? markerColor : Colors.white,
                    width: isSelected ? 3 : 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: markerColor.withValues(
                        alpha: isSelected ? 0.32 : 0.18,
                      ),
                      blurRadius: isSelected ? 17 : 11,
                      offset: const Offset(0, 7),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: hasLogo
                      ? Image.file(
                    File(store.imagePath!.trim()),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) {
                      return _MarkerFallbackIcon(
                        icon: _iconForCategory(store.category),
                        color: markerColor,
                      );
                    },
                  )
                      : _MarkerFallbackIcon(
                    icon: _iconForCategory(store.category),
                    color: markerColor,
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              child: Icon(
                Icons.arrow_drop_down_rounded,
                color: markerColor,
                size: isSelected ? 30 : 25,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // filter food markers by category and distance
  List<FoodItem> _getFilteredFoods({
    required List<FoodItem> allFoods,
    required List<StoreModel> stores,
    required LatLng distanceCenter,
  }) {
    final availableFoods = allFoods.where((food) {
      final store = _storeForFood(stores, food);
      return food.isAvailable && store != null;
    }).toList();

    final filteredFoods = _selectedCategory == 'All'
        ? availableFoods
        : availableFoods.where((food) {
      final store = _storeForFood(stores, food);
      if (store == null) return false;

      return store.category.toLowerCase() ==
          _selectedCategory.toLowerCase() ||
          food.category.toLowerCase() == _selectedCategory.toLowerCase();
    }).toList();

    final nearbyFoods = filteredFoods.where((food) {
      final store = _storeForFood(stores, food);
      if (store == null) return false;

      final distanceKm = _calculateDistanceKm(
        distanceCenter,
        LatLng(store.latitude, store.longitude),
      );

      return distanceKm <= 5;
    }).toList();

    nearbyFoods.sort((a, b) {
      final storeA = _storeForFood(stores, a);
      final storeB = _storeForFood(stores, b);

      if (storeA == null || storeB == null) return 0;

      final d1 = _calculateDistanceKm(
        distanceCenter,
        LatLng(storeA.latitude, storeA.longitude),
      );

      final d2 = _calculateDistanceKm(
        distanceCenter,
        LatLng(storeB.latitude, storeB.longitude),
      );

      return d1.compareTo(d2);
    });

    return nearbyFoods;
  }

  FoodItem? _getSelectedFood(List<FoodItem> filteredFoods) {
    if (filteredFoods.isEmpty) return null;

    final selected = filteredFoods.where(
          (food) => food.id == _selectedFoodId,
    );

    if (selected.isNotEmpty) return selected.first;

    return filteredFoods.first;
  }

  // create map markers for visible food deals
  List<Marker> _buildMarkers({
    required List<FoodItem> filteredFoods,
    required List<StoreModel> stores,
    required int? activeSelectedFoodId,
  }) {
    return filteredFoods
        .map((food) {
      final store = _storeForFood(stores, food);
      if (store == null) return null;

      final point = LatLng(store.latitude, store.longitude);
      final isSelected = food.id == activeSelectedFoodId;
      final markerColor = _markerColorForCategory(store.category);

      return Marker(
        point: point,
        width: isSelected ? 94 : 84,
        height: isSelected ? 102 : 92,
        alignment: Alignment.topCenter,
        child: GestureDetector(
          onTap: () => _selectFood(food, point),
          child: _buildPremiumMarker(
            food: food,
            store: store,
            isSelected: isSelected,
            markerColor: markerColor,
          ),
        ),
      );
    })
        .whereType<Marker>()
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final foodProvider = context.watch<FoodProvider>();
    final storeProvider = context.watch<StoreProvider>();

    final stores = storeProvider.stores;
    final user = context.watch<AuthProvider>().currentUser;

    final savedUserLocation = user?.latitude != null && user?.longitude != null
        ? LatLng(user!.latitude!, user.longitude!)
        : null;

    final centerForDistance =
        savedUserLocation ?? _currentMapCenter ?? _smartCenterFromStores(stores);

    final filteredFoods = _getFilteredFoods(
      allFoods: foodProvider.foods,
      stores: stores,
      distanceCenter: centerForDistance,
    );

    final selectedFood = _getSelectedFood(filteredFoods);

    final selectedStore =
    selectedFood == null ? null : _storeForFood(stores, selectedFood);

    final selectedPoint = savedUserLocation ??
        _currentMapCenter ??
        (selectedStore == null
            ? _fallbackCenter
            : LatLng(selectedStore.latitude, selectedStore.longitude));

    final activeSelectedFoodId = selectedFood?.id;

    final markers = _buildMarkers(
      filteredFoods: filteredFoods,
      stores: stores,
      activeSelectedFoodId: activeSelectedFoodId,
    );

    final isLoading = foodProvider.isLoading || storeProvider.isLoading;

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF5),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(98),
        child: Container(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top,
            left: 18,
            right: 14,
            bottom: 10,
          ),
          decoration: BoxDecoration(
            gradient: AppColors.mainGradient,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(30),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryDark.withValues(alpha: 0.18),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                top: 4,
                right: 10,
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                    child: const Icon(
                      Icons.map_rounded,
                      color: Colors.white,
                      size: 23,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Nearby Food',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user?.locationName == null
                              ? 'Set your location from Profile'
                              : 'Deals near ${user!.locationName}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                    child: IconButton(
                      tooltip: 'Near me',
                      onPressed: () => _goToNearbyCenter(stores),
                      icon: const Icon(
                        Icons.my_location_rounded,
                        color: Colors.white,
                        size: 21,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: AppColors.primaryDark,
        ),
      )
          : filteredFoods.isEmpty
          ? EmptyMapState(
        onReset: () {
          setState(() {
            _selectedCategory = 'All';
            _selectedFoodId = null;
          });
        },
      )
          : Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: selectedPoint,
              initialZoom: 12.5,
              onPositionChanged: (position, hasGesture) {
                if (hasGesture) {
                  _currentMapCenter = position.center;
                }
              },
              onTap: (_, __) => FocusScope.of(context).unfocus(),
            ),
            children: [
              TileLayer(
                urlTemplate:
                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.reloop',
              ),
              MarkerLayer(markers: markers),
            ],
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.center,
                    colors: [
                      AppColors.primarySoft.withValues(alpha: 0.16),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          MapTopFilterPanel(
            categories: _categories,
            selectedCategory: _selectedCategory,
            onCategorySelected: (category) {
              setState(() {
                _selectedCategory = category;
                _selectedFoodId = null;
              });
            },
          ),
          MapZoomControls(
            mapController: _mapController,
            onNearMe: () => _goToNearbyCenter(stores),
          ),
          NearbyDealsSheet(
            filteredFoods: filteredFoods,
            stores: stores,
            selectedFoodId: activeSelectedFoodId,
            distanceCenter: centerForDistance,
            selectedFood: selectedFood,
            selectedStore: selectedStore,
            selectedPoint: selectedPoint,
            mapInfoFromStore: _mapInfoFromStore,
            storeForFood: _storeForFood,
            hasStoreImage: _hasStoreImage,
            iconForCategory: _iconForCategory,
            calculateDistanceKm: _calculateDistanceKm,
            formatDistance: _formatDistance,
            onSelectFood: _selectFood,
            onFocusSelected: () {
              setState(() => _currentMapCenter = selectedPoint);
              _mapController.move(selectedPoint, 16.5);
            },
            onViewSelectedDeal: () {
              _openSelectedFoodDetail(selectedFood);
            },
          ),
        ],
      ),
    );
  }
}

class _MarkerFallbackIcon extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _MarkerFallbackIcon({
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primarySoft,
      child: Icon(
        icon,
        color: color,
        size: 25,
      ),
    );
  }
}