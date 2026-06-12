import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

typedef CategoryIconBuilder = IconData Function(String category);

class AddFoodHeroCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final File? selectedImage;
  final VoidCallback onBack;
  final VoidCallback onImageTap;
  final int discountPercent;
  final double price;

  const AddFoodHeroCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.selectedImage,
    required this.onBack,
    required this.onImageTap,
    required this.discountPercent,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = selectedImage != null && selectedImage!.existsSync();

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.primaryDeep,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.18),
            blurRadius: 22,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -34,
            bottom: -38,
            child: Icon(
              Icons.eco_rounded,
              size: 128,
              color: AppColors.white.withValues(alpha: 0.04),
            ),
          ),
          Column(
            children: [
              Row(
                children: [
                  _HeroIconButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    onTap: onBack,
                  ),
                  const Spacer(),
                  _HeroBadge(
                    text: discountPercent > 0
                        ? '$discountPercent% OFF'
                        : 'New Deal',
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 25,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.65,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            subtitle,
                            style: TextStyle(
                              color: AppColors.white.withValues(alpha: 0.68),
                              fontSize: 12.8,
                              height: 1.35,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 13),
                          Row(
                            children: [
                              const Icon(
                                Icons.local_offer_outlined,
                                color: AppColors.ecoLime,
                                size: 17,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  price > 0
                                      ? '\$${price.toStringAsFixed(2)} deal price'
                                      : 'Set your rescued price',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: AppColors.white.withValues(
                                      alpha: 0.78,
                                    ),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: onImageTap,
                    child: Container(
                      width: 102,
                      height: 116,
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: AppColors.white.withValues(alpha: 0.12),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: hasImage
                            ? Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.file(
                              selectedImage!,
                              fit: BoxFit.cover,
                            ),
                            Positioned(
                              right: 8,
                              bottom: 8,
                              child: Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: AppColors.black.withValues(
                                    alpha: 0.46,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.edit_outlined,
                                  color: AppColors.white,
                                  size: 15,
                                ),
                              ),
                            ),
                          ],
                        )
                            : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_a_photo_outlined,
                              color: AppColors.white,
                              size: 27,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Photo',
                              style: TextStyle(
                                color: AppColors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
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

class AddFoodSectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const AddFoodSectionTitle({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17.6,
              fontWeight: FontWeight.w900,
              color: AppColors.textDark,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12.4,
              color: AppColors.textMedium,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class AddFoodFormCard extends StatelessWidget {
  final List<Widget> children;

  const AddFoodFormCard({
    super.key,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: _cardDecoration(22),
      child: Column(children: children),
    );
  }
}

class AddFoodTextField extends StatelessWidget {
  final TextEditingController controller;
  final String labelText;
  final String hintText;
  final IconData prefixIcon;
  final int maxLines;
  final TextInputType keyboardType;

  const AddFoodTextField({
    super.key,
    required this.controller,
    required this.labelText,
    required this.hintText,
    required this.prefixIcon,
    this.maxLines = 1,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    final isMulti = maxLines > 1;

    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      cursorColor: AppColors.primaryDark,
      style: const TextStyle(
        color: AppColors.textDark,
        fontSize: 14.2,
        fontWeight: FontWeight.w800,
      ),
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        alignLabelWithHint: isMulti,
        prefixIcon: Padding(
          padding: EdgeInsets.only(
            left: 14,
            right: 10,
            top: isMulti ? 11 : 0,
          ),
          child: Icon(
            prefixIcon,
            color: AppColors.primaryDark,
            size: 22,
          ),
        ),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 46,
          minHeight: 42,
        ),
        labelStyle: const TextStyle(
          color: AppColors.textMedium,
          fontWeight: FontWeight.w800,
          fontSize: 13.5,
        ),
        hintStyle: TextStyle(
          color: AppColors.textMedium.withValues(alpha: 0.62),
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        filled: true,
        fillColor: AppColors.card,
        contentPadding: EdgeInsets.symmetric(
          horizontal: 12,
          vertical: isMulti ? 13 : 0,
        ),
        constraints: BoxConstraints(
          minHeight: isMulti ? 92 : 52,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: AppColors.primaryDark.withValues(alpha: 0.16),
            width: 1.1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: AppColors.primaryDark,
            width: 1.4,
          ),
        ),
      ),
    );
  }
}

class AddFoodCategorySelector extends StatelessWidget {
  final List<String> categories;
  final String selectedCategory;
  final CategoryIconBuilder iconForCategory;
  final ValueChanged<String> onSelected;

  const AddFoodCategorySelector({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.iconForCategory,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 9,
      runSpacing: 9,
      children: categories.map((category) {
        final isSelected = category == selectedCategory;

        return Material(
          color: AppColors.transparent,
          borderRadius: BorderRadius.circular(15),
          child: InkWell(
            onTap: () => onSelected(category),
            borderRadius: BorderRadius.circular(15),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryDark : AppColors.card,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primaryDark
                      : AppColors.primaryDark.withValues(alpha: 0.10),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    iconForCategory(category),
                    size: 15.5,
                    color: isSelected ? AppColors.white : AppColors.primaryDark,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    category,
                    style: TextStyle(
                      color: isSelected ? AppColors.white : AppColors.textDark,
                      fontWeight: FontWeight.w900,
                      fontSize: 12.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class AddFoodPriceInsight extends StatelessWidget {
  final int discountPercent;
  final double savedAmount;

  const AddFoodPriceInsight({
    super.key,
    required this.discountPercent,
    required this.savedAmount,
  });

  @override
  Widget build(BuildContext context) {
    final hasDiscount = discountPercent > 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: AppColors.primaryDark.withValues(alpha: 0.07),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.local_offer_outlined,
            color: AppColors.primaryDark,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              hasDiscount
                  ? '$discountPercent% OFF • saves \$${savedAmount.toStringAsFixed(2)}'
                  : 'Tip: 30%–50% discount works best.',
              style: const TextStyle(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w900,
                height: 1.25,
                fontSize: 12.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AddFoodPreviewSummary extends StatelessWidget {
  final File? image;
  final String title;
  final String category;
  final String expiry;
  final double price;
  final double originalPrice;
  final int quantity;
  final int discountPercent;

  const AddFoodPreviewSummary({
    super.key,
    required this.image,
    required this.title,
    required this.category,
    required this.expiry,
    required this.price,
    required this.originalPrice,
    required this.quantity,
    required this.discountPercent,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = image != null && image!.existsSync();
    final previewTitle = title.trim().isEmpty ? 'Listing preview' : title;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primaryDeep,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.18),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.white.withValues(alpha: 0.10),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: hasImage
                  ? Image.file(image!, fit: BoxFit.cover)
                  : const Icon(
                Icons.fastfood_outlined,
                color: AppColors.white,
                size: 27,
              ),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (discountPercent > 0) _DarkDiscountBadge(discountPercent),
                if (discountPercent > 0) const SizedBox(height: 7),
                Text(
                  previewTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$category • $expiry',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.white.withValues(alpha: 0.64),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  '$quantity left',
                  style: TextStyle(
                    color: AppColors.ecoLime.withValues(alpha: 0.95),
                    fontWeight: FontWeight.w900,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                price > 0 ? '\$${price.toStringAsFixed(2)}' : '\$0.00',
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (originalPrice > 0)
                Text(
                  '\$${originalPrice.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: AppColors.white.withValues(alpha: 0.45),
                    decoration: TextDecoration.lineThrough,
                    fontWeight: FontWeight.w700,
                    fontSize: 11.5,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeroIconButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(
            icon,
            color: AppColors.white,
            size: 19,
          ),
        ),
      ),
    );
  }
}

class _HeroBadge extends StatelessWidget {
  final String text;

  const _HeroBadge({
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.ecoLime.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: AppColors.ecoLime.withValues(alpha: 0.22),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.white,
          fontSize: 11.5,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _DarkDiscountBadge extends StatelessWidget {
  final int discountPercent;

  const _DarkDiscountBadge(this.discountPercent);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.ecoLime.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        '$discountPercent% OFF',
        style: const TextStyle(
          color: AppColors.white,
          fontWeight: FontWeight.w900,
          fontSize: 10.5,
        ),
      ),
    );
  }
}

BoxDecoration _cardDecoration(double radius) {
  return BoxDecoration(
    color: AppColors.card,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(
      color: AppColors.primaryDark.withValues(alpha: 0.08),
    ),
    boxShadow: [
      BoxShadow(
        color: AppColors.primaryDark.withValues(alpha: 0.022),
        blurRadius: 9,
        offset: const Offset(0, 4),
      ),
    ],
  );
}