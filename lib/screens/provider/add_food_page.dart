import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../logic/providers/auth_provider.dart';
import '../../logic/providers/food_provider.dart';
import '../../logic/providers/store_provider.dart';
import '../../models/food_item_model.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/provider/add_food_form_widgets.dart';

class AddFoodPage extends StatefulWidget {
  const AddFoodPage({super.key});

  @override
  State<AddFoodPage> createState() => _AddFoodPageState();
}

class _AddFoodPageState extends State<AddFoodPage> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _originalPriceController = TextEditingController();
  final _discountedPriceController = TextEditingController();
  final _expiryTimeController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');

  File? _selectedImage;
  FoodItem? _editingFood;

  bool _isSaving = false;
  bool _didLoadArgs = false;

  String _selectedCategory = 'Bakery';

  static const _categories = [
    'Bakery',
    'Cafe',
    'Grocery',
    'Meals',
  ];

  bool get _isEditMode => _editingFood != null;

  double? get _originalPrice {
    return double.tryParse(_originalPriceController.text.trim());
  }

  double? get _discountedPrice {
    return double.tryParse(_discountedPriceController.text.trim());
  }

  int? get _quantity {
    return int.tryParse(_quantityController.text.trim());
  }

  int get _discountPercent {
    final original = _originalPrice;
    final discounted = _discountedPrice;

    if (original == null || discounted == null || original <= 0) return 0;

    return ((original - discounted) / original * 100)
        .round()
        .clamp(0, 100);
  }

  double get _savedAmount {
    final saved = (_originalPrice ?? 0) - (_discountedPrice ?? 0);

    return saved < 0 ? 0 : saved;
  }

  @override
  void initState() {
    super.initState();

    // Update the live preview whenever form values change.
    for (final controller in [
      _titleController,
      _descriptionController,
      _originalPriceController,
      _discountedPriceController,
      _expiryTimeController,
      _quantityController,
    ]) {
      controller.addListener(_refreshPreview);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_didLoadArgs) return;
    _didLoadArgs = true;

    final args = ModalRoute.of(context)?.settings.arguments;

    // When a FoodItem is passed, the page works as an edit listing screen.
    if (args is FoodItem) {
      _loadFoodForEditing(args);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _originalPriceController.dispose();
    _discountedPriceController.dispose();
    _expiryTimeController.dispose();
    _quantityController.dispose();

    super.dispose();
  }

  void _refreshPreview() {
    if (mounted) setState(() {});
  }

  void _loadFoodForEditing(FoodItem food) {
    _editingFood = food;

    _titleController.text = food.title;
    _descriptionController.text = food.description;
    _selectedCategory =
    _categories.contains(food.category) ? food.category : 'Bakery';
    _originalPriceController.text = food.originalPrice.toString();
    _discountedPriceController.text = food.discountedPrice.toString();
    _expiryTimeController.text = food.expiryTime;
    _quantityController.text = food.quantity.toString();

    if (food.imagePath != null &&
        food.imagePath!.trim().isNotEmpty &&
        File(food.imagePath!).existsSync()) {
      _selectedImage = File(food.imagePath!);
    }
  }

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      allowMultiple: false,
    );

    if (result == null || result.files.single.path == null) return;

    final path = result.files.single.path!;
    final lowerPath = path.toLowerCase();

    final isImage = lowerPath.endsWith('.jpg') ||
        lowerPath.endsWith('.jpeg') ||
        lowerPath.endsWith('.png') ||
        lowerPath.endsWith('.webp');

    if (!isImage) {
      _showSnack('Please select an image file');
      return;
    }

    setState(() => _selectedImage = File(path));
  }

  Future<void> _saveFood() async {
    if (_isSaving) return;

    final authProvider = context.read<AuthProvider>();
    final storeProvider = context.read<StoreProvider>();
    final foodProvider = context.read<FoodProvider>();

    final user = authProvider.currentUser;

    if (user == null || user.id == null) {
      _showSnack('Provider account not found');
      return;
    }

    setState(() => _isSaving = true);

    try {
      // Providers must create a store profile before publishing listings.
      await storeProvider.loadStoreByProviderId(user.id!);

      if (!mounted) return;

      if (storeProvider.store == null) {
        _showSnack('Please create your store profile first');
        return;
      }

      final validationMessage = _validateForm();

      if (validationMessage != null) {
        _showSnack(validationMessage);
        return;
      }

      final food = FoodItem(
        id: _editingFood?.id,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _selectedCategory,
        originalPrice: _originalPrice!,
        discountedPrice: _discountedPrice!,
        providerId: user.id!,
        expiryTime: _expiryTimeController.text.trim(),
        isAvailable: _editingFood?.isAvailable ?? true,
        quantity: _quantity!,
        imagePath: _selectedImage?.path ?? _editingFood?.imagePath,
      );

      if (_isEditMode) {
        await foodProvider.updateFood(food);
      } else {
        await foodProvider.addFood(food);
      }

      if (!mounted) return;

      _showSnack(
        _isEditMode
            ? 'Listing updated successfully'
            : 'Listing added successfully',
      );

      Navigator.pop(context);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  // Validate form input before creating or updating a food listing.
  String? _validateForm() {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final expiryTime = _expiryTimeController.text.trim();

    if (title.isEmpty ||
        description.isEmpty ||
        expiryTime.isEmpty ||
        _originalPriceController.text.trim().isEmpty ||
        _discountedPriceController.text.trim().isEmpty ||
        _quantityController.text.trim().isEmpty) {
      return 'Please fill all fields';
    }

    final originalPrice = _originalPrice;
    final discountedPrice = _discountedPrice;
    final quantity = _quantity;

    if (originalPrice == null || discountedPrice == null) {
      return 'Prices must be valid numbers';
    }

    if (originalPrice <= 0 || discountedPrice <= 0) {
      return 'Prices must be greater than zero';
    }

    if (discountedPrice >= originalPrice) {
      return 'Deal price must be lower than original price';
    }

    if (quantity == null || quantity <= 0) {
      return 'Quantity must be at least 1';
    }

    return null;
  }

  void _showSnack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: AppColors.primaryDark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }

  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'bakery':
        return Icons.bakery_dining_outlined;
      case 'cafe':
        return Icons.local_cafe_outlined;
      case 'grocery':
        return Icons.local_grocery_store_outlined;
      case 'meals':
        return Icons.restaurant_outlined;
      default:
        return Icons.category_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _isEditMode ? 'Edit Listing' : 'Add Listing';

    final subtitle = _isEditMode
        ? 'Refresh your rescued food offer.'
        : 'Create a deal customers can reserve today.';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AddFoodHeroCard(
                title: title,
                subtitle: subtitle,
                selectedImage: _selectedImage,
                onBack: () => Navigator.pop(context),
                onImageTap: _pickImage,
                discountPercent: _discountPercent,
                price: _discountedPrice ?? 0,
              ),
              const SizedBox(height: 16),
              const AddFoodSectionTitle(
                title: 'Food Details',
                subtitle: 'Name, describe, and categorize your deal.',
              ),
              const SizedBox(height: 9),
              AddFoodFormCard(
                children: [
                  AddFoodTextField(
                    controller: _titleController,
                    labelText: 'Title',
                    hintText: 'Chocolate cookies',
                    prefixIcon: Icons.fastfood_outlined,
                  ),
                  const SizedBox(height: 10),
                  AddFoodTextField(
                    controller: _descriptionController,
                    labelText: 'Description',
                    hintText: 'Short food description',
                    prefixIcon: Icons.description_outlined,
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  AddFoodCategorySelector(
                    categories: _categories,
                    selectedCategory: _selectedCategory,
                    iconForCategory: _categoryIcon,
                    onSelected: (value) {
                      setState(() => _selectedCategory = value);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const AddFoodSectionTitle(
                title: 'Deal Setup',
                subtitle: 'Set price, quantity, and pickup time.',
              ),
              const SizedBox(height: 9),
              AddFoodFormCard(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: AddFoodTextField(
                          controller: _originalPriceController,
                          labelText: 'Original',
                          hintText: '\$8',
                          prefixIcon: Icons.attach_money,
                          keyboardType:
                          const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AddFoodTextField(
                          controller: _discountedPriceController,
                          labelText: 'Deal',
                          hintText: '\$4',
                          prefixIcon: Icons.discount_outlined,
                          keyboardType:
                          const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 11),
                  AddFoodPriceInsight(
                    discountPercent: _discountPercent,
                    savedAmount: _savedAmount,
                  ),
                  const SizedBox(height: 11),
                  Row(
                    children: [
                      Expanded(
                        child: AddFoodTextField(
                          controller: _quantityController,
                          labelText: 'Quantity',
                          hintText: '1',
                          prefixIcon: Icons.inventory_2_outlined,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AddFoodTextField(
                          controller: _expiryTimeController,
                          labelText: 'Pickup',
                          hintText: 'Tonight',
                          prefixIcon: Icons.access_time_outlined,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AddFoodPreviewSummary(
                image: _selectedImage,
                title: _titleController.text.trim().isEmpty
                    ? 'Listing preview'
                    : _titleController.text.trim(),
                category: _selectedCategory,
                expiry: _expiryTimeController.text.trim().isEmpty
                    ? 'Pickup time'
                    : _expiryTimeController.text.trim(),
                price: _discountedPrice ?? 0,
                originalPrice: _originalPrice ?? 0,
                quantity: _quantity ?? 1,
                discountPercent: _discountPercent,
              ),
              const SizedBox(height: 20),
              CustomButton(
                text: _isSaving
                    ? 'Saving...'
                    : _isEditMode
                    ? 'Update Listing'
                    : 'Publish Listing',
                icon: _isEditMode
                    ? Icons.save_outlined
                    : Icons.add_circle_outline,
                onPressed: _isSaving ? null : _saveFood,
              ),
            ],
          ),
        ),
      ),
    );
  }
}