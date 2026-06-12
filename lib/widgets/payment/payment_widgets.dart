import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../models/food_item_model.dart';
import '../../screens/consumer/payment_page.dart';

class PaymentOrderSummaryCard extends StatelessWidget {
  final FoodItem food;
  final bool hasImage;

  const PaymentOrderSummaryCard({
    super.key,
    required this.food,
    required this.hasImage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: paymentCardDecoration(),

      child: Row(
        children: [
          // food image section
          Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(24),
            ),

            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),

              // show uploaded image if available
              child: hasImage
                  ? Image.file(
                File(food.imagePath!),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                const PaymentImageFallback(),
              )
                  : const PaymentImageFallback(),
            ),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  food.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textDark,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  '${food.category} • Pick up by ${food.expiryTime}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textMedium,
                    fontSize: 14,
                    height: 1.3,
                  ),
                ),

                const SizedBox(height: 10),

                // remaining quantity indicator
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius:
                    BorderRadius.circular(30),
                  ),
                  child: Text(
                    '${food.quantity} left',
                    style: const TextStyle(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          Text(
            '\$${food.discountedPrice.toStringAsFixed(2)}',
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class PaymentQuantityCard extends StatelessWidget {
  final int quantity;
  final int maxQuantity;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;

  const PaymentQuantityCard({
    super.key,
    required this.quantity,
    required this.maxQuantity,
    required this.onDecrease,
    required this.onIncrease,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      decoration: paymentCardDecoration(),

      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              color: AppColors.primaryDark,
              size: 20,
            ),
          ),

          const SizedBox(width: 12),

          const Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  'Quantity',
                  style: TextStyle(
                    color: AppColors.textDark,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                SizedBox(height: 2),

                Text(
                  'How many packs?',
                  style: TextStyle(
                    color: AppColors.textMedium,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // decrease quantity button
          _QtyButton(
            icon: Icons.remove_rounded,
            onTap: onDecrease,
          ),

          SizedBox(
            width: 34,
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textDark,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),

          // increase quantity button
          _QtyButton(
            icon: Icons.add_rounded,
            onTap: onIncrease,
          ),
        ],
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _QtyButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),

      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: enabled
              ? AppColors.primaryDark
              : AppColors.border,
          borderRadius: BorderRadius.circular(11),
        ),

        child: Icon(
          icon,
          color: enabled
              ? AppColors.white
              : AppColors.textMedium,
          size: 18,
        ),
      ),
    );
  }
}

class PaymentMethodSelector extends StatelessWidget {
  final PaymentMethod selectedMethod;
  final ValueChanged<PaymentMethod> onChanged;

  const PaymentMethodSelector({
    super.key,
    required this.selectedMethod,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: paymentCardDecoration(),

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          const Text(
            'Payment Method',
            style: TextStyle(
              color: AppColors.textDark,
              fontSize: 19,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: _PaymentMethodTile(
                  title: 'Card',
                  icon: Icons.credit_card_rounded,
                  selected:
                  selectedMethod ==
                      PaymentMethod.card,
                  onTap: () =>
                      onChanged(PaymentMethod.card),
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: _PaymentMethodTile(
                  title: 'Cash',
                  icon: Icons.payments_rounded,
                  selected:
                  selectedMethod ==
                      PaymentMethod.cash,
                  onTap: () =>
                      onChanged(PaymentMethod.cash),
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: _PaymentMethodTile(
                  title: 'Wallet',
                  icon:
                  Icons.account_balance_wallet_rounded,
                  selected:
                  selectedMethod ==
                      PaymentMethod.wallet,
                  onTap: () =>
                      onChanged(PaymentMethod.wallet),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _PaymentMethodTile({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),

      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),

        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: 16,
            horizontal: 8,
          ),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primarySoft
                : AppColors.surface,
            borderRadius:
            BorderRadius.circular(22),
            border: Border.all(
              color: selected
                  ? AppColors.primaryDark
                  : AppColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),

          child: Column(
            children: [
              Icon(
                icon,
                color: selected
                    ? AppColors.primaryDark
                    : AppColors.textMedium,
                size: 27,
              ),

              const SizedBox(height: 8),

              Text(
                title,
                style: TextStyle(
                  color: selected
                      ? AppColors.primaryDark
                      : AppColors.textDark,
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PaymentCardDetails extends StatelessWidget {
  final TextEditingController cardHolderController;
  final TextEditingController cardNumberController;
  final TextEditingController expiryController;
  final TextEditingController cvvController;

  const PaymentCardDetails({
    super.key,
    required this.cardHolderController,
    required this.cardNumberController,
    required this.expiryController,
    required this.cvvController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: paymentCardDecoration(),

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.credit_card_rounded,
                color: AppColors.primaryDark,
              ),

              SizedBox(width: 10),

              Text(
                'Card Details',
                style: TextStyle(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w900,
                  fontSize: 21,
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          PaymentInput(
            controller: cardHolderController,
            hint: 'Card Holder Name',
            icon: Icons.person_outline_rounded,
            textCapitalization:
            TextCapitalization.words,
          ),

          const SizedBox(height: 14),

          // card number input
          PaymentInput(
            controller: cardNumberController,
            hint: 'Card Number',
            icon: Icons.credit_card_rounded,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter
                  .digitsOnly,
              LengthLimitingTextInputFormatter(
                16,
              ),
            ],
            suffix: const Text(
              'VISA  MC',
              style: TextStyle(
                color: AppColors.primaryDark,
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: PaymentInput(
                  controller: expiryController,
                  hint: 'MM/YY',
                  icon:
                  Icons.calendar_month_outlined,
                  keyboardType:
                  TextInputType.number,
                  inputFormatters: [
                    // auto format expiry date
                    ExpiryDateInputFormatter(),
                  ],
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: PaymentInput(
                  controller: cvvController,
                  hint: 'CVV',
                  icon: Icons.lock_outline_rounded,
                  keyboardType:
                  TextInputType.number,
                  obscureText: true,
                  inputFormatters: [
                    FilteringTextInputFormatter
                        .digitsOnly,
                    LengthLimitingTextInputFormatter(
                      3,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          const PaymentInfoCard(
            icon: Icons.verified_user_outlined,
            title: 'Your payment is secure',
            subtitle:
            'This is a safe demo checkout. Card details are only used for validation and are not stored.',
          ),
        ],
      ),
    );
  }
}

class PaymentInfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const PaymentInfoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(22),
      ),

      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(
              color: AppColors.primaryDark,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: AppColors.surface,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textMedium,
                    height: 1.35,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          const Icon(
            Icons.lock_rounded,
            color: AppColors.primaryDark,
          ),
        ],
      ),
    );
  }
}

class EcoImpactCard extends StatelessWidget {
  final double ecoSavedKg;

  const EcoImpactCard({
    super.key,
    required this.ecoSavedKg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.primarySoft,
            AppColors.ecoLimeSoft,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: AppColors.border,
        ),
      ),

      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: const BoxDecoration(
              color: AppColors.primaryDark,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.eco_rounded,
              color: AppColors.white,
              size: 30,
            ),
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Text(
              'Eco Impact: you save about ${ecoSavedKg.toStringAsFixed(1)}kg of food waste with this order.',
              style: const TextStyle(
                color: AppColors.primaryDark,
                fontSize: 15,
                height: 1.35,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PaymentSummaryCard extends StatelessWidget {
  final double itemTotal;
  final double serviceFee;
  final double total;
  final int quantity;

  const PaymentSummaryCard({
    super.key,
    required this.itemTotal,
    required this.serviceFee,
    required this.total,
    required this.quantity,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: paymentCardDecoration(),

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          const Text(
            'Payment Summary',
            style: TextStyle(
              color: AppColors.textDark,
              fontWeight: FontWeight.w900,
              fontSize: 19,
            ),
          ),

          const SizedBox(height: 18),

          PaymentSummaryRow(
            label: 'Quantity',
            value: '$quantity pack(s)',
          ),

          const SizedBox(height: 12),

          PaymentSummaryRow(
            label: 'Item Total',
            value:
            '\$${itemTotal.toStringAsFixed(2)}',
          ),

          const SizedBox(height: 12),

          PaymentSummaryRow(
            label: 'Service Fee',
            value:
            '\$${serviceFee.toStringAsFixed(2)}',
            showInfo: true,
          ),

          const Padding(
            padding: EdgeInsets.symmetric(
              vertical: 16,
            ),
            child: Divider(
              color: AppColors.border,
            ),
          ),

          // final total price
          PaymentSummaryRow(
            label: 'Total',
            value:
            '\$${total.toStringAsFixed(2)}',
            isTotal: true,
          ),
        ],
      ),
    );
  }
}

class PaymentInput extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final Widget? suffix;
  final List<TextInputFormatter>? inputFormatters;
  final bool obscureText;
  final TextCapitalization textCapitalization;

  const PaymentInput({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.suffix,
    this.inputFormatters,
    this.obscureText = false,
    this.textCapitalization =
        TextCapitalization.none,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      inputFormatters: inputFormatters,
      textCapitalization: textCapitalization,

      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          color: AppColors.textMedium,
          fontWeight: FontWeight.w500,
        ),

        prefixIcon: Icon(
          icon,
          color: AppColors.textMedium,
        ),

        suffixIcon: suffix == null
            ? null
            : Padding(
          padding:
          const EdgeInsets.only(right: 12),
          child: suffix,
        ),

        suffixIconConstraints:
        const BoxConstraints(
          minWidth: 0,
          minHeight: 0,
        ),

        filled: true,
        fillColor: AppColors.surface,

        contentPadding:
        const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius:
          BorderRadius.circular(22),
          borderSide: const BorderSide(
            color: AppColors.border,
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius:
          BorderRadius.circular(22),
          borderSide: const BorderSide(
            color: AppColors.primaryDark,
            width: 1.4,
          ),
        ),
      ),
    );
  }
}

class PaymentSummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;
  final bool showInfo;

  const PaymentSummaryRow({
    super.key,
    required this.label,
    required this.value,
    this.isTotal = false,
    this.showInfo = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            color: isTotal
                ? AppColors.textDark
                : AppColors.textMedium,
            fontSize: isTotal ? 17 : 15,
            fontWeight: isTotal
                ? FontWeight.w900
                : FontWeight.w600,
          ),
        ),

        if (showInfo) ...[
          const SizedBox(width: 5),

          const Icon(
            Icons.info_outline_rounded,
            size: 16,
            color: AppColors.textMedium,
          ),
        ],

        const Spacer(),

        Text(
          value,
          style: TextStyle(
            color: isTotal
                ? AppColors.primaryDark
                : AppColors.textDark,
            fontSize: isTotal ? 28 : 16,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class PaymentImageFallback extends StatelessWidget {
  const PaymentImageFallback({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primarySoft,

      // fallback icon if food image is missing
      child: const Icon(
        Icons.fastfood_rounded,
        color: AppColors.primaryDark,
        size: 32,
      ),
    );
  }
}

// reusable payment card decoration
BoxDecoration paymentCardDecoration() {
  return BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(30),
    border: Border.all(
      color: AppColors.border,
    ),
    boxShadow: const [
      BoxShadow(
        color: AppColors.shadow,
        blurRadius: 18,
        offset: Offset(0, 8),
      ),
    ],
  );
}