import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../logic/providers/auth_provider.dart';
import '../../logic/providers/food_provider.dart';
import '../common/profile_page.dart';
import 'favorites_page.dart';
import 'home_page.dart';
import 'map_view_page.dart';
import 'orders_page.dart';

class ConsumerNavPage extends StatefulWidget {
  final int initialIndex;

  const ConsumerNavPage({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<ConsumerNavPage> createState() =>
      _ConsumerNavPageState();
}

class _ConsumerNavPageState
    extends State<ConsumerNavPage> {
  late int _selectedIndex;

  final List<Widget> _pages = const [
    HomePage(),
    FavoritesPage(),
    OrdersPage(),
    MapViewPage(),
    ProfilePage(),
  ];

  final List<_NavItemData> _items = const [
    _NavItemData(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    _NavItemData(
      label: 'Favorites',
      icon: Icons.favorite_border_rounded,
      selectedIcon: Icons.favorite_rounded,
    ),
    _NavItemData(
      label: 'Orders',
      icon: Icons.receipt_long_outlined,
      selectedIcon:
      Icons.receipt_long_rounded,
    ),
    _NavItemData(
      label: 'Map',
      icon: Icons.location_on_outlined,
      selectedIcon:
      Icons.location_on_rounded,
    ),
    _NavItemData(
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      selectedIcon:
      Icons.person_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();

    _selectedIndex = widget.initialIndex;

    // load needed data for first opened tab
    Future.microtask(() async {
      if (!mounted) return;

      await _loadDataForTab(
        _selectedIndex,
      );
    });
  }

  // load data based on selected bottom nav tab
  Future<void> _loadDataForTab(
      int index,
      ) async {
    final userId = context
        .read<AuthProvider>()
        .currentUser
        ?.id;

    final foodProvider =
    context.read<FoodProvider>();

    if (userId == null) {
      await foodProvider.loadFoods();
      return;
    }

    // home and favorites need both foods + favorites
    if (index == 0 || index == 1) {
      await foodProvider.loadHomeData(
        userId,
      );
      return;
    }

    // orders page only needs foods
    if (index == 2) {
      await foodProvider.loadFoods();
    }
  }

  Future<void> _onItemTapped(
      int index,
      ) async {
    if (_selectedIndex == index) return;

    setState(() {
      _selectedIndex = index;
    });

    await _loadDataForTab(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: AnimatedSwitcher(
        duration: const Duration(
          milliseconds: 280,
        ),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder:
            (child, animation) {
          final slideAnimation =
          Tween<Offset>(
            begin: const Offset(0.03, 0),
            end: Offset.zero,
          ).animate(animation);

          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: slideAnimation,
              child: child,
            ),
          );
        },
        child: KeyedSubtree(
          key: ValueKey<int>(
            _selectedIndex,
          ),
          child: _pages[_selectedIndex],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin:
          const EdgeInsets.fromLTRB(
            18,
            0,
            18,
            14,
          ),
          padding:
          const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withValues(
              alpha: 0.96,
            ),
            borderRadius:
            BorderRadius.circular(34),
            border: Border.all(
              color: AppColors.borderSoft,
              width: 1,
            ),
            boxShadow: const [
              BoxShadow(
                color: AppColors.greenShadow,
                blurRadius: 28,
                offset: Offset(0, 14),
              ),
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 18,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment:
            MainAxisAlignment
                .spaceBetween,
            children: List.generate(
              _items.length,
                  (index) {
                final item = _items[index];

                final isSelected =
                    _selectedIndex ==
                        index;

                return Expanded(
                  child: _PremiumNavItem(
                    item: item,
                    isSelected:
                    isSelected,
                    onTap: () =>
                        _onItemTapped(
                          index,
                        ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _PremiumNavItem
    extends StatelessWidget {
  final _NavItemData item;
  final bool isSelected;
  final VoidCallback onTap;

  const _PremiumNavItem({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: 0,
        end: isSelected ? 1 : 0,
      ),
      duration: const Duration(
        milliseconds: 260,
      ),
      curve: Curves.easeOutBack,
      builder:
          (context, value, child) {
        return InkWell(
          onTap: onTap,
          borderRadius:
          BorderRadius.circular(28),
          splashColor:
          AppColors.primarySoft,
          highlightColor: AppColors
              .primarySoft
              .withValues(alpha: 0.5),
          child: AnimatedContainer(
            duration: const Duration(
              milliseconds: 260,
            ),
            curve: Curves.easeOutCubic,
            padding:
            const EdgeInsets.symmetric(
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primarySoft
                  : Colors.transparent,
              borderRadius:
              BorderRadius.circular(
                28,
              ),
            ),
            child: Column(
              mainAxisSize:
              MainAxisSize.min,
              children: [
                Transform.scale(
                  scale:
                  1 + (value * 0.12),
                  child: Icon(
                    isSelected
                        ? item.selectedIcon
                        : item.icon,
                    color: isSelected
                        ? AppColors
                        .primaryDark
                        : AppColors
                        .textMedium,
                    size: isSelected
                        ? 27
                        : 25,
                  ),
                ),
                const SizedBox(
                  height: 4,
                ),
                AnimatedDefaultTextStyle(
                  duration:
                  const Duration(
                    milliseconds: 220,
                  ),
                  curve: Curves.easeOut,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight:
                    isSelected
                        ? FontWeight
                        .w900
                        : FontWeight
                        .w700,
                    color: isSelected
                        ? AppColors
                        .primaryDark
                        : AppColors
                        .textMedium,
                    letterSpacing: -0.1,
                  ),
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow:
                    TextOverflow
                        .ellipsis,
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

class _NavItemData {
  final String label;
  final IconData icon;
  final IconData selectedIcon;

  const _NavItemData({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });
}