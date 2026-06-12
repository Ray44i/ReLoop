import 'package:flutter/material.dart';
import 'package:reloop/core/theme/app_colors.dart';

class HomeHeader extends StatelessWidget {
  final String? userName;
  final TextEditingController searchController;
  final Future<void> Function() onRefresh;

  const HomeHeader({
    super.key,
    required this.userName,
    required this.searchController,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    // show default name if user name is missing
    final name = userName == null || userName!.trim().isEmpty
        ? 'Food saver'
        : userName!.trim();

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 18 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        height: 375,
        margin: const EdgeInsets.only(bottom: 16),
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(38),
          ),
          image: DecorationImage(
            image: AssetImage('assets/images/home_header_banner2.png'),
            fit: BoxFit.cover,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.greenShadow,
              blurRadius: 28,
              offset: Offset(0, 14),
            ),
          ],
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(38),
            ),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.18),
                Colors.black.withValues(alpha: 0.08),
                Colors.black.withValues(alpha: 0.68),
              ],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(40),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.22),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.eco_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                          const SizedBox(width: 7),
                          Text(
                            'Hi, $name',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    _HeaderCircleButton(
                      icon: Icons.refresh_rounded,
                      onTap: () async => onRefresh(),
                    ),
                  ],
                ),
                const Spacer(),
                const Text(
                  'Save food.\nSave money.',
                  style: TextStyle(
                    fontSize: 39,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    height: 1.04,
                    letterSpacing: -1.2,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Discover discounted meals and products\nnear you before they go to waste.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.86),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    height: 1.42,
                  ),
                ),
                const SizedBox(height: 22),

                // search field used by home list section
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.97),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.22),
                        blurRadius: 22,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: searchController,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search rescued food...',
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppColors.primaryDark,
                      ),
                      suffixIcon: searchController.text.isEmpty
                          ? const Icon(
                        Icons.tune_rounded,
                        color: AppColors.textMedium,
                      )
                          : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        color: AppColors.textMedium,
                        onPressed: searchController.clear,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 17,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderCircleButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          height: 48,
          width: 48,
          child: Icon(
            icon,
            color: AppColors.primaryDark,
            size: 26,
          ),
        ),
      ),
    );
  }
}