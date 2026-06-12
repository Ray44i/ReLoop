import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../logic/providers/auth_provider.dart';
import '../../logic/providers/food_provider.dart';
import '../../models/food_item_model.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/provider/listing_card.dart';
import '../../widgets/provider/manage_header.dart';

class ManageListingsPage extends StatefulWidget {
  const ManageListingsPage({super.key});

  @override
  State<ManageListingsPage> createState() => _ManageListingsPageState();
}

class _ManageListingsPageState extends State<ManageListingsPage> {
  String selectedFilter = 'All';

  static const filters = [
    'All',
    'Available',
    'Unavailable',
  ];

  @override
  void initState() {
    super.initState();

    // Load provider listings after the first frame to safely access context.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _refreshPage();
    });
  }

  // Refresh only the listings owned by the currently logged-in provider.
  Future<void> _refreshPage() async {
    final user = context.read<AuthProvider>().currentUser;

    if (user?.id == null) return;

    await context.read<FoodProvider>().loadFoodsByProvider(user!.id!);
  }

  // Delete a listing and refresh provider-specific food data.
  Future<void> _deleteFood(int id) async {
    final user = context.read<AuthProvider>().currentUser;

    await context.read<FoodProvider>().deleteFood(
      id,
      providerId: user?.id,
    );

    if (!mounted) return;
    _showSnack('Listing deleted successfully');
  }

  // Toggle listing visibility between available and unavailable.
  Future<void> _toggleAvailability(FoodItem food) async {
    await context.read<FoodProvider>().updateFood(
      food.copyWith(isAvailable: !food.isAvailable),
    );

    if (!mounted) return;

    _showSnack(
      food.isAvailable
          ? 'Listing marked as unavailable'
          : 'Listing marked as available',
    );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(18),
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    );
  }

  // Apply availability filter without changing the original provider list.
  List<FoodItem> _filteredFoods(List<FoodItem> foods) {
    if (selectedFilter == 'Available') {
      return foods.where((food) => food.isAvailable).toList();
    }

    if (selectedFilter == 'Unavailable') {
      return foods.where((food) => !food.isAvailable).toList();
    }

    return foods;
  }

  @override
  Widget build(BuildContext context) {
    final foodProvider = context.watch<FoodProvider>();

    final providerFoods = foodProvider.foods;
    final filteredFoods = _filteredFoods(providerFoods);

    final total = providerFoods.length;
    final available = providerFoods.where((food) => food.isAvailable).length;
    final unavailable = total - available;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshPage,
          color: AppColors.primary,
          backgroundColor: AppColors.background,
          child: foodProvider.isLoading
              ? const Center(
            child: CircularProgressIndicator(
              color: AppColors.primary,
            ),
          )
              : CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: ManageHeader(
                  total: total,
                  available: available,
                  unavailable: unavailable,
                  onBack: () => Navigator.pop(context),
                  onRefresh: _refreshPage,
                ),
              ),
              SliverToBoxAdapter(
                child: _FilterBar(
                  filters: filters,
                  selectedFilter: selectedFilter,
                  onSelected: (filter) {
                    setState(() => selectedFilter = filter);
                  },
                ),
              ),
              if (filteredFoods.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: EmptyStateWidget(
                        icon: selectedFilter == 'All'
                            ? Icons.list_alt_outlined
                            : Icons.filter_alt_off_outlined,
                        title: selectedFilter == 'All'
                            ? 'No listings yet'
                            : 'No $selectedFilter listings',
                        subtitle: selectedFilter == 'All'
                            ? 'Add your first rescued food listing to start reaching customers.'
                            : 'Try changing the filter or update your listing availability.',
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  sliver: SliverList.separated(
                    itemCount: filteredFoods.length,
                    separatorBuilder: (_, __) =>
                    const SizedBox(height: 16),
                    itemBuilder: (_, index) {
                      final food = filteredFoods[index];

                      return ListingCard(
                        food: food,
                        onDelete: () {
                          if (food.id != null) {
                            _deleteFood(food.id!);
                          }
                        },
                        onToggleAvailability: () {
                          _toggleAvailability(food);
                        },
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  final List<String> filters;
  final String selectedFilter;
  final ValueChanged<String> onSelected;

  const _FilterBar({
    required this.filters,
    required this.selectedFilter,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      child: SizedBox(
        height: 48,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: filters.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, index) {
            final filter = filters[index];

            return _FilterChipButton(
              label: filter,
              isSelected: selectedFilter == filter,
              onTap: () => onSelected(filter),
            );
          },
        ),
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChipButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(
            horizontal: 22,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            gradient: isSelected ? AppColors.mainGradient : null,
            color: isSelected ? null : AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.12),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: isSelected ? AppColors.greenShadow : AppColors.shadow,
                blurRadius: isSelected ? 18 : 14,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? AppColors.white : AppColors.textDark,
                fontWeight: FontWeight.w900,
                fontSize: 14,
                letterSpacing: -0.1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}