import 'dart:io';

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class FoodCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String price;
  final String? imagePath;
  final IconData icon;
  final VoidCallback? onTap;
  final bool isFavorite;
  final VoidCallback? onFavoriteTap;
  final String? badgeText;

  const FoodCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.price,
    this.imagePath,
    this.icon = Icons.fastfood,
    this.onTap,
    this.isFavorite = false,
    this.onFavoriteTap,
    this.badgeText,
  });

  // check if image path is stored locally
  bool _isFilePath(String path) => File(path).existsSync();

  // check if image comes from assets folder
  bool _isAssetPath(String path) => path.startsWith('assets/');

  @override
  Widget build(BuildContext context) {
    final hasImage =
        imagePath != null &&
            imagePath!.trim().isNotEmpty;

    return Material(
      color: Colors.transparent,

      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),

        child: Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(10),

          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: AppColors.border,
            ),
            boxShadow: const [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          ),

          child: Row(
            children: [
              Stack(
                children: [
                  Container(
                    width: 78,
                    height: 78,

                    decoration: BoxDecoration(
                      borderRadius:
                      BorderRadius.circular(20),
                      color: AppColors.primarySoft,
                    ),

                    child: ClipRRect(
                      borderRadius:
                      BorderRadius.circular(20),

                      // load local image, asset image, or fallback icon
                      child: hasImage
                          ? (_isFilePath(imagePath!)
                          ? Image.file(
                        File(imagePath!),
                        fit: BoxFit.cover,
                        errorBuilder:
                            (_, __, ___) =>
                            _ImageFallback(
                              icon: icon,
                            ),
                      )
                          : _isAssetPath(
                        imagePath!,
                      )
                          ? Image.asset(
                        imagePath!,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (_, __, ___) =>
                            _ImageFallback(
                              icon: icon,
                            ),
                      )
                          : _ImageFallback(
                        icon: icon,
                      ))
                          : _ImageFallback(
                        icon: icon,
                      ),
                    ),
                  ),

                  // favorite toggle button
                  if (onFavoriteTap != null)
                    Positioned(
                      top: 6,
                      right: 6,

                      child: GestureDetector(
                        onTap: onFavoriteTap,

                        child: Container(
                          width: 26,
                          height: 26,

                          decoration: BoxDecoration(
                            color: Colors.white
                                .withValues(
                              alpha: 0.96,
                            ),
                            shape: BoxShape.circle,
                          ),

                          child: Icon(
                            isFavorite
                                ? Icons.favorite_rounded
                                : Icons
                                .favorite_border_rounded,
                            size: 16,
                            color: isFavorite
                                ? Colors.redAccent
                                : AppColors.primaryDark,
                          ),
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(width: 12),

              Expanded(
                child: ConstrainedBox(
                  constraints:
                  const BoxConstraints(
                    minHeight: 78,
                  ),

                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment:
                    CrossAxisAlignment.start,

                    children: [
                      // optional badge section
                      if (badgeText != null &&
                          badgeText!
                              .trim()
                              .isNotEmpty) ...[
                        Container(
                          padding:
                          const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),

                          decoration: BoxDecoration(
                            color:
                            const Color(0xFFE8F5E9),
                            borderRadius:
                            BorderRadius.circular(
                              30,
                            ),
                          ),

                          child: Text(
                            badgeText!,
                            style: const TextStyle(
                              color:
                              AppColors.primaryDark,
                              fontSize: 10,
                              fontWeight:
                              FontWeight.w800,
                            ),
                          ),
                        ),

                        const SizedBox(height: 4),
                      ],

                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,

                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                          color: AppColors.textDark,
                        ),
                      ),

                      const SizedBox(height: 3),

                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,

                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textMedium,
                        ),
                      ),

                      const SizedBox(height: 4),

                      // food price section
                      Text(
                        price,
                        style: const TextStyle(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 8),

              // navigation arrow button
              Container(
                width: 32,
                height: 32,

                decoration: const BoxDecoration(
                  color: AppColors.primaryDark,
                  shape: BoxShape.circle,
                ),

                child: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 13,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  final IconData icon;

  const _ImageFallback({
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primarySoft,

      // fallback icon when image is missing
      child: Icon(
        icon,
        color: AppColors.primaryDark,
        size: 30,
      ),
    );
  }
}