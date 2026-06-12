import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class HomeModernTop extends StatelessWidget {
  final String? userName;
  final TextEditingController searchController;

  const HomeModernTop({
    super.key,
    required this.userName,
    required this.searchController,
  });

  @override
  Widget build(BuildContext context) {
    final name = userName == null || userName!.trim().isEmpty
        ? 'User'
        : userName!.trim();

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(28),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // location text shown at the top
          const Row(
            children: [
              Icon(
                Icons.location_on,
                color: Colors.white,
                size: 18,
              ),
              SizedBox(width: 6),
              Text(
                'Nearby in Istanbul',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Hi, $name 👋',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          // search input for home food list
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: TextField(
              controller: searchController,
              decoration: const InputDecoration(
                hintText: 'What do you want today?',
                prefixIcon: Icon(Icons.search),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _CategoryCircle(icon: Icons.cake, label: 'Bakery'),
              _CategoryCircle(icon: Icons.local_cafe, label: 'Cafe'),
              _CategoryCircle(
                icon: Icons.local_grocery_store,
                label: 'Grocery',
              ),
              _CategoryCircle(icon: Icons.restaurant, label: 'Meals'),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryCircle extends StatelessWidget {
  final IconData icon;
  final String label;

  const _CategoryCircle({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}