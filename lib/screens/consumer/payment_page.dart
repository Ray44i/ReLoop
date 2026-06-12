import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/services/sound_service.dart';
import '../../core/theme/app_colors.dart';
import '../../logic/providers/auth_provider.dart';
import '../../logic/providers/food_provider.dart';
import '../../logic/providers/order_provider.dart';
import '../../logic/providers/payment_provider.dart';
import '../../models/food_item_model.dart';
import '../../models/order_model.dart';
import '../../widgets/payment/payment_widgets.dart';

enum PaymentMethod { card, cash, wallet }

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final _cardHolderController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();

  static const double _serviceFee = 0.50;

  bool _isPaying = false;
  int _quantity = 1;

  PaymentMethod _selectedMethod = PaymentMethod.card;

  @override
  void dispose() {
    _cardHolderController.dispose();
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  bool _hasImage(String? path) {
    if (path == null || path.trim().isEmpty) {
      return false;
    }

    return File(path).existsSync();
  }

  void _showSnack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: AppColors.primaryDark,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(18, 0, 18, 18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    );
  }

  String get _paymentLabel {
    switch (_selectedMethod) {
      case PaymentMethod.card:
        return 'Card Payment';

      case PaymentMethod.cash:
        return 'Cash on Pickup';

      case PaymentMethod.wallet:
        return 'Wallet';
    }
  }

  bool _validateCardFields() {
    final holder = _cardHolderController.text.trim();

    final number =
    _cardNumberController.text.replaceAll(' ', '');

    final expiry = _expiryController.text.trim();

    final cvv = _cvvController.text.trim();

    if (holder.isEmpty) {
      _showSnack('Enter card holder name');
      return false;
    }

    if (number.length != 16) {
      _showSnack('Card number must be 16 digits');
      return false;
    }

    if (!RegExp(r'^\d{2}/\d{2}$')
        .hasMatch(expiry)) {
      _showSnack('Expiry must be MM/YY');
      return false;
    }

    if (cvv.length != 3) {
      _showSnack('CVV must be 3 digits');
      return false;
    }

    return true;
  }

  Future<void> _completePayment(
      FoodItem food,
      ) async {
    if (_isPaying) return;

    if (_selectedMethod ==
        PaymentMethod.card &&
        !_validateCardFields()) {
      return;
    }

    final authProvider =
    context.read<AuthProvider>();

    final orderProvider =
    context.read<OrderProvider>();

    final paymentProvider =
    context.read<PaymentProvider>();

    final foodProvider =
    context.read<FoodProvider>();

    final user = authProvider.currentUser;

    if (user == null || user.id == null) {
      _showSnack('Please login first');
      return;
    }

    setState(() => _isPaying = true);

    try {
      final order = OrderModel(
        userId: user.id!,
        foodItemId: food.id!,
        quantity: _quantity,
        status: 'Pending',
        createdAt:
        DateTime.now().toIso8601String(),
      );

      final orderId =
      await orderProvider.addOrder(order);

      if (orderId == null) {
        _showSnack('Order failed');
        return;
      }

      final transactionRef =
          'RLP-${DateTime.now().millisecondsSinceEpoch}';

      await paymentProvider.addPayment(
        orderId: orderId,
        userId: user.id!,
        method: _paymentLabel,
        amount:
        (food.discountedPrice *
            _quantity) +
            _serviceFee,
        status: 'Paid',
        transactionRef: transactionRef,
      );

      await Future.delayed(
        const Duration(milliseconds: 300),
      );

      await foodProvider.loadHomeData(
        user.id!,
      );

      if (!mounted) return;

      HapticFeedback.lightImpact();

      await SoundService.play(
        'payment_success.mp3',
      );

      if (!mounted) return;

      _showSuccessDialog(
        food,
        transactionRef,
      );
    } finally {
      if (mounted) {
        setState(() => _isPaying = false);
      }
    }
  }

  // FIXED SUCCESS DIALOG
  void _showSuccessDialog(
      FoodItem food,
      String transactionRef,
      ) {
    final ecoSaved =
    (_quantity * 0.5).toStringAsFixed(1);

    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor:
      AppColors.black.withValues(
        alpha: 0.4,
      ),
      transitionDuration:
      const Duration(milliseconds: 350),

      pageBuilder: (_, __, ___) {
        return SafeArea(
          child: Center(
            child: Material(
              color: Colors.transparent,

              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight:
                  MediaQuery.of(context)
                      .size
                      .height *
                      0.88,
                ),

                child: Container(
                  margin:
                  const EdgeInsets.symmetric(
                    horizontal: 24,
                  ),

                  padding:
                  const EdgeInsets.all(24),

                  decoration: BoxDecoration(
                    color: AppColors.surface,

                    borderRadius:
                    BorderRadius.circular(
                      34,
                    ),

                    border: Border.all(
                      color: AppColors.border,
                    ),

                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.shadow,
                        blurRadius: 28,
                        offset: Offset(0, 12),
                      ),
                    ],
                  ),

                  child: SingleChildScrollView(
                    physics:
                    const BouncingScrollPhysics(),

                    child: Column(
                      mainAxisSize:
                      MainAxisSize.min,

                      children: [
                        Container(
                          width: 92,
                          height: 92,

                          decoration:
                          const BoxDecoration(
                            gradient:
                            AppColors
                                .limeGradient,
                            shape:
                            BoxShape.circle,
                          ),

                          child: const Icon(
                            Icons.check_rounded,
                            color: AppColors
                                .primaryDeep,
                            size: 52,
                          ),
                        ),

                        const SizedBox(
                          height: 20,
                        ),

                        const Text(
                          'Order Confirmed!',
                          textAlign:
                          TextAlign.center,
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight:
                            FontWeight.w900,
                            color: AppColors
                                .textDark,
                          ),
                        ),

                        const SizedBox(
                          height: 10,
                        ),

                        Text(
                          '${food.title} has been reserved successfully.',
                          textAlign:
                          TextAlign.center,
                          style:
                          const TextStyle(
                            color: AppColors
                                .textMedium,
                            height: 1.4,
                          ),
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        Text(
                          'Transaction: $transactionRef',
                          textAlign:
                          TextAlign.center,
                          style:
                          const TextStyle(
                            fontSize: 12,
                            color: AppColors
                                .textLight,
                          ),
                        ),

                        const SizedBox(
                          height: 16,
                        ),

                        Container(
                          width:
                          double.infinity,

                          padding:
                          const EdgeInsets.all(
                            14,
                          ),

                          decoration:
                          BoxDecoration(
                            color: AppColors
                                .primarySoft,

                            borderRadius:
                            BorderRadius.circular(
                              20,
                            ),
                          ),

                          child: Text(
                            'You saved about $ecoSaved kg of food 🌱',
                            textAlign:
                            TextAlign.center,
                            style:
                            const TextStyle(
                              color: AppColors
                                  .primaryDark,
                              fontWeight:
                              FontWeight
                                  .w800,
                              height: 1.3,
                            ),
                          ),
                        ),

                        const SizedBox(
                          height: 22,
                        ),

                        SizedBox(
                          width:
                          double.infinity,
                          height: 52,

                          child:
                          ElevatedButton(
                            onPressed:
                                () async {
                              await SoundService
                                  .play(
                                'swipe.mp3',
                              );

                              if (!mounted) {
                                return;
                              }

                              Navigator.pop(
                                context,
                              );

                              Navigator
                                  .pushReplacementNamed(
                                context,
                                AppRoutes
                                    .orders,
                              );
                            },

                            style:
                            ElevatedButton.styleFrom(
                              backgroundColor:
                              AppColors
                                  .primaryDark,

                              foregroundColor:
                              AppColors
                                  .white,

                              shape:
                              RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(
                                  20,
                                ),
                              ),

                              elevation: 0,
                            ),

                            child: const Text(
                              'View Orders',
                              style:
                              TextStyle(
                                fontWeight:
                                FontWeight
                                    .w900,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(
                          height: 10,
                        ),

                        SizedBox(
                          width:
                          double.infinity,
                          height: 52,

                          child:
                          OutlinedButton(
                            onPressed:
                                () async {
                              await SoundService
                                  .play(
                                'swipe.mp3',
                              );

                              if (!mounted) {
                                return;
                              }

                              Navigator.pop(
                                context,
                              );

                              Navigator
                                  .pushReplacementNamed(
                                context,
                                AppRoutes
                                    .consumerNav,
                              );
                            },

                            style:
                            OutlinedButton.styleFrom(
                              foregroundColor:
                              AppColors
                                  .primaryDark,

                              side:
                              const BorderSide(
                                color: AppColors
                                    .primaryDark,
                                width: 1.4,
                              ),

                              shape:
                              RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(
                                  20,
                                ),
                              ),
                            ),

                            child: const Text(
                              'Back to Home',
                              style:
                              TextStyle(
                                fontWeight:
                                FontWeight
                                    .w900,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },

      transitionBuilder:
          (_, animation, __, child) {
        return ScaleTransition(
          scale: CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutBack,
          ),

          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
    );
  }

  Future<void> _increaseQuantity(
      FoodItem food,
      ) async {
    if (_quantity >= food.quantity) return;

    await SoundService.play('click.mp3');

    if (!mounted) return;

    setState(() => _quantity++);
  }

  Future<void> _decreaseQuantity() async {
    if (_quantity <= 1) return;

    await SoundService.play('click.mp3');

    if (!mounted) return;

    setState(() => _quantity--);
  }

  Future<void> _changePaymentMethod(
      PaymentMethod method,
      ) async {
    if (_selectedMethod == method) return;

    await SoundService.play('swipe.mp3');

    if (!mounted) return;

    setState(
          () => _selectedMethod = method,
    );
  }

  Future<void> _goBackToHome() async {
    await SoundService.play('swipe.mp3');

    if (!mounted) return;

    Navigator.pushReplacementNamed(
      context,
      AppRoutes.consumerNav,
    );
  }

  @override
  Widget build(BuildContext context) {
    final foodId = ModalRoute.of(context)
        ?.settings
        .arguments as int?;

    final food = foodId != null
        ? context
        .watch<FoodProvider>()
        .getFoodById(foodId)
        : null;

    if (food == null) {
      return const Scaffold(
        body: Center(
          child: Text('No item selected'),
        ),
      );
    }

    final total =
        (food.discountedPrice * _quantity) +
            _serviceFee;

    return Scaffold(
      backgroundColor:
      AppColors.background,

      body: SafeArea(
        child: Column(
          children: [
            _CheckoutHeader(
              onBack: _goBackToHome,
            ),

            Expanded(
              child: SingleChildScrollView(
                padding:
                const EdgeInsets.all(18),

                child: Column(
                  children: [
                    PaymentOrderSummaryCard(
                      food: food,
                      hasImage: _hasImage(
                        food.imagePath,
                      ),
                    ),

                    const SizedBox(
                      height: 16,
                    ),

                    PaymentQuantityCard(
                      quantity: _quantity,
                      maxQuantity:
                      food.quantity,

                      onDecrease:
                      _quantity > 1
                          ? _decreaseQuantity
                          : null,

                      onIncrease:
                      _quantity <
                          food.quantity
                          ? () =>
                          _increaseQuantity(
                            food,
                          )
                          : null,
                    ),

                    const SizedBox(
                      height: 16,
                    ),

                    PaymentMethodSelector(
                      selectedMethod:
                      _selectedMethod,

                      onChanged:
                      _changePaymentMethod,
                    ),

                    const SizedBox(
                      height: 16,
                    ),

                    if (_selectedMethod ==
                        PaymentMethod.card)
                      PaymentCardDetails(
                        cardHolderController:
                        _cardHolderController,

                        cardNumberController:
                        _cardNumberController,

                        expiryController:
                        _expiryController,

                        cvvController:
                        _cvvController,
                      ),

                    const SizedBox(
                      height: 16,
                    ),

                    EcoImpactCard(
                      ecoSavedKg:
                      _quantity * 0.5,
                    ),

                    const SizedBox(
                      height: 16,
                    ),

                    PaymentSummaryCard(
                      itemTotal:
                      food.discountedPrice *
                          _quantity,

                      serviceFee:
                      _serviceFee,

                      total: total,
                      quantity: _quantity,
                    ),

                    const SizedBox(
                      height: 20,
                    ),

                    _PayButton(
                      total: total,
                      methodLabel:
                      _paymentLabel,

                      isPaying:
                      _isPaying,

                      onPressed: () async {
                        await SoundService
                            .play(
                          'success.mp3',
                        );

                        if (!mounted) {
                          return;
                        }

                        await _completePayment(
                          food,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckoutHeader extends StatelessWidget {
  final Future<void> Function() onBack;

  const _CheckoutHeader({
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
      const EdgeInsets.fromLTRB(
        16,
        48,
        16,
        24,
      ),

      decoration: const BoxDecoration(
        gradient: AppColors.mainGradient,

        borderRadius:
        BorderRadius.vertical(
          bottom: Radius.circular(32),
        ),
      ),

      child: Row(
        children: [
          IconButton(
            onPressed: onBack,

            icon: const Icon(
              Icons.arrow_back,
              color: AppColors.white,
            ),
          ),

          const Expanded(
            child: Text(
              'Checkout',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.white,
                fontSize: 22,
              ),
            ),
          ),

          const SizedBox(width: 48),
        ],
      ),
    );
  }
}

class _PayButton extends StatelessWidget {
  final double total;
  final String methodLabel;
  final bool isPaying;
  final Future<void> Function() onPressed;

  const _PayButton({
    required this.total,
    required this.methodLabel,
    required this.isPaying,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed:
      isPaying ? null : onPressed,

      style: ElevatedButton.styleFrom(
        backgroundColor:
        AppColors.primaryDark,

        minimumSize:
        const Size(double.infinity, 55),
      ),

      child: isPaying
          ? const CircularProgressIndicator(
        color: Colors.white,
      )
          : Text(
        'Confirm • ${total.toStringAsFixed(2)}',
      ),
    );
  }
}

class ExpiryDateInputFormatter
    extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    String digits = newValue.text
        .replaceAll(RegExp(r'[^0-9]'), '');

    if (digits.length > 4) {
      digits = digits.substring(0, 4);
    }

    String formatted = digits;

    if (digits.length >= 3) {
      formatted =
      '${digits.substring(0, 2)}/${digits.substring(2)}';
    }

    return TextEditingValue(
      text: formatted,

      selection:
      TextSelection.collapsed(
        offset: formatted.length,
      ),
    );
  }
}