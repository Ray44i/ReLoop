import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../logic/providers/auth_provider.dart';
import '../../logic/providers/store_provider.dart';
import '../../models/store_model.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class StoreProfilePage extends StatefulWidget {
  const StoreProfilePage({super.key});

  @override
  State<StoreProfilePage> createState() => _StoreProfilePageState();
}

class _StoreProfilePageState extends State<StoreProfilePage> {
  final _storeNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _categoryController = TextEditingController();
  final _locationController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();
  final _phoneController = TextEditingController();

  String? _imagePath;
  StoreModel? _currentStore;

  @override
  void initState() {
    super.initState();

    // load existing store profile when page opens
    Future.microtask(_loadStore);
  }

  Future<void> _loadStore() async {
    final authProvider = context.read<AuthProvider>();
    final storeProvider = context.read<StoreProvider>();

    final user = authProvider.currentUser;
    if (user == null || user.id == null) return;

    await storeProvider.loadStoreByProviderId(user.id!);

    if (!mounted) return;

    final store = storeProvider.store;
    if (store == null) return;

    _currentStore = store;

    _storeNameController.text = store.storeName;
    _descriptionController.text = store.description;
    _categoryController.text = store.category;
    _locationController.text = store.locationName;
    _latitudeController.text = store.latitude.toString();
    _longitudeController.text = store.longitude.toString();
    _phoneController.text = store.phone;
    _imagePath = store.imagePath;

    setState(() {});
  }

  @override
  void dispose() {
    _storeNameController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    _locationController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _phoneController.dispose();

    super.dispose();
  }

  // choose store image from device
  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      allowMultiple: false,
    );

    if (result == null || result.files.single.path == null) return;

    final path = result.files.single.path!;
    final lowerPath = path.toLowerCase();

    final isImage = [
      '.jpg',
      '.jpeg',
      '.png',
      '.webp',
    ].any(lowerPath.endsWith);

    if (!isImage) {
      _showSnack('Please select an image file');
      return;
    }

    if (!mounted) return;

    setState(() => _imagePath = path);
  }

  // validate inputs and save store data
  Future<void> _saveStore() async {
    final user = context.read<AuthProvider>().currentUser;

    if (user == null || user.id == null) {
      _showSnack('No provider user found');
      return;
    }

    final storeName = _storeNameController.text.trim();
    final description = _descriptionController.text.trim();
    final category = _categoryController.text.trim();
    final location = _locationController.text.trim();
    final phone = _phoneController.text.trim();

    final latitude = double.tryParse(_latitudeController.text.trim());
    final longitude = double.tryParse(_longitudeController.text.trim());

    if (storeName.isEmpty ||
        description.isEmpty ||
        category.isEmpty ||
        location.isEmpty ||
        phone.isEmpty ||
        latitude == null ||
        longitude == null) {
      _showSnack('Please fill all fields correctly');
      return;
    }

    final store = StoreModel(
      id: _currentStore?.id,
      providerId: user.id!,
      storeName: storeName,
      description: description,
      category: category,
      locationName: location,
      latitude: latitude,
      longitude: longitude,
      phone: phone,
      imagePath: _imagePath,
    );

    await context.read<StoreProvider>().saveStore(store);

    if (!mounted) return;

    _currentStore = context.read<StoreProvider>().store;

    _showSnack('Store profile saved successfully');

    setState(() {});
  }

  void _showSnack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          text,
          style: const TextStyle(fontWeight: FontWeight.w700),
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

  @override
  Widget build(BuildContext context) {
    final storeProvider = context.watch<StoreProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: storeProvider.isLoading
            ? const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        )
            : SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PremiumHeader(
                isEditing: _currentStore != null,
                onBack: () => Navigator.pop(context),
              ),
              const SizedBox(height: 16),
              _ImageUploadCard(
                imagePath: _imagePath,
                onTap: _pickImage,
              ),
              const SizedBox(height: 16),
              _PremiumInfoRow(
                hasImage: _imagePath != null && _imagePath!.isNotEmpty,
                isEditing: _currentStore != null,
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: 'Store Details',
                subtitle: 'Tell customers what makes your place special.',
                child: Column(
                  children: [
                    CustomTextField(
                      controller: _storeNameController,
                      labelText: 'Store Name',
                      hintText: 'Example: Green Cafe',
                      prefixIcon: Icons.storefront_outlined,
                    ),
                    const SizedBox(height: 10),
                    CustomTextField(
                      controller: _descriptionController,
                      labelText: 'Description',
                      hintText: 'Short description about your store',
                      prefixIcon: Icons.description_outlined,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 10),
                    CustomTextField(
                      controller: _categoryController,
                      labelText: 'Category',
                      hintText: 'Cafe / Bakery / Grocery / Restaurant',
                      prefixIcon: Icons.category_outlined,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _SectionCard(
                title: 'Location & Contact',
                subtitle: 'Used for nearby customers and map visibility.',
                child: Column(
                  children: [
                    CustomTextField(
                      controller: _locationController,
                      labelText: 'Location Name',
                      hintText: 'Example: Taksim, Istanbul',
                      prefixIcon: Icons.location_on_outlined,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: _latitudeController,
                            labelText: 'Latitude',
                            hintText: '41.0369',
                            prefixIcon: Icons.my_location_outlined,
                            keyboardType:
                            const TextInputType.numberWithOptions(
                              decimal: true,
                              signed: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: CustomTextField(
                            controller: _longitudeController,
                            labelText: 'Longitude',
                            hintText: '28.9850',
                            prefixIcon: Icons.map_outlined,
                            keyboardType:
                            const TextInputType.numberWithOptions(
                              decimal: true,
                              signed: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    CustomTextField(
                      controller: _phoneController,
                      labelText: 'Phone',
                      hintText: '+90 555 000 0000',
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const _MapHintCard(),
              const SizedBox(height: 18),
              CustomButton(
                text: _currentStore == null
                    ? 'Create Store Profile'
                    : 'Update Store Profile',
                icon: Icons.save_outlined,
                onPressed: _saveStore,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PremiumHeader extends StatelessWidget {
  final bool isEditing;
  final VoidCallback onBack;

  const _PremiumHeader({
    required this.isEditing,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 22),
      decoration: BoxDecoration(
        gradient: AppColors.mainGradient,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: AppColors.greenShadow,
            blurRadius: 26,
            offset: const Offset(0, 13),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned(
            top: -44,
            right: -36,
            child: _GlowCircle(size: 132, opacity: 0.08),
          ),
          const Positioned(
            bottom: -46,
            left: -32,
            child: _GlowCircle(size: 96, opacity: 0.055),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _HeaderIconButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    onTap: onBack,
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: AppColors.white.withValues(alpha: 0.16),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isEditing
                              ? Icons.verified_rounded
                              : Icons.add_business_rounded,
                          color: AppColors.ecoLime,
                          size: 17,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          isEditing ? 'Active Store' : 'New Store',
                          style: const TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              const Text(
                'Store Profile',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.9,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                isEditing
                    ? 'Update your store identity, location, and customer contact details.'
                    : 'Create your store identity so customers can find and reserve your rescued deals.',
                style: TextStyle(
                  color: AppColors.white.withValues(alpha: 0.78),
                  fontSize: 15,
                  height: 1.45,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ImageUploadCard extends StatelessWidget {
  final String? imagePath;
  final VoidCallback onTap;

  const _ImageUploadCard({
    required this.imagePath,
    required this.onTap,
  });

  bool get _hasImage {
    if (imagePath == null || imagePath!.trim().isEmpty) return false;

    return File(imagePath!.trim()).existsSync();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        height: 176,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.primarySoft,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppColors.white, width: 1.4),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 22,
              offset: const Offset(0, 11),
            ),
          ],
        ),
        child: _hasImage
            ? Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: Container(
                width: double.infinity,
                height: double.infinity,
                color: AppColors.card,
                padding: const EdgeInsets.all(10),
                child: Image.file(
                  File(imagePath!),
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const _ImageFallback(),
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: LinearGradient(
                  colors: [
                    AppColors.transparent,
                    AppColors.black.withValues(alpha: 0.30),
                  ],
                  begin: Alignment.center,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            const Positioned(
              left: 14,
              right: 14,
              bottom: 14,
              child: Row(
                children: [
                  _GlassIcon(icon: Icons.photo_camera_rounded),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Tap to change store image',
                      style: TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        )
            : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 58,
              width: 58,
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.92),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.greenShadow,
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.add_photo_alternate_outlined,
                color: AppColors.primary,
                size: 30,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Upload store image',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 16,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Logo or store photo • JPG, PNG, WEBP',
              style: TextStyle(
                color: AppColors.textMedium,
                fontWeight: FontWeight.w600,
                fontSize: 12.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PremiumInfoRow extends StatelessWidget {
  final bool hasImage;
  final bool isEditing;

  const _PremiumInfoRow({
    required this.hasImage,
    required this.isEditing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _InfoChip(
            icon: hasImage ? Icons.image_rounded : Icons.image_outlined,
            label: hasImage ? 'Image added' : 'Add image',
          ),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: _InfoChip(
            icon: Icons.map_outlined,
            label: 'Map visible',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _InfoChip(
            icon: isEditing ? Icons.verified_rounded : Icons.edit_rounded,
            label: isEditing ? 'Editable' : 'Setup',
          ),
        ),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.10),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textDark,
                fontWeight: FontWeight.w900,
                fontSize: 11.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 15, 14, 14),
      decoration: BoxDecoration(
        color: AppColors.primaryMist,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: AppColors.white.withValues(alpha: 0.95),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 18,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 7,
                height: 24,
                decoration: BoxDecoration(
                  gradient: AppColors.limeGradient,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w900,
                    fontSize: 19,
                    letterSpacing: -0.25,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Text(
              subtitle,
              style: const TextStyle(
                color: AppColors.textMedium,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(height: 13),
          child,
        ],
      ),
    );
  }
}

class _MapHintCard extends StatelessWidget {
  const _MapHintCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.ecoLimeSoft,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.09),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.location_on_outlined,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Location tip',
                  style: TextStyle(
                    color: AppColors.textDark,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Use real latitude and longitude so customers can find you on the map.',
                  style: TextStyle(
                    color: AppColors.textMedium,
                    fontSize: 12.5,
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderIconButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white.withValues(alpha: 0.13),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(
            icon,
            color: AppColors.white,
            size: 21,
          ),
        ),
      ),
    );
  }
}

class _GlassIcon extends StatelessWidget {
  final IconData icon;

  const _GlassIcon({
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      width: 38,
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.20),
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.white.withValues(alpha: 0.24),
        ),
      ),
      child: Icon(
        icon,
        color: AppColors.white,
        size: 19,
      ),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.primarySoft,
      child: Center(
        child: Icon(
          Icons.storefront_outlined,
          color: AppColors.primary,
          size: 38,
        ),
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  final double size;
  final double opacity;

  const _GlowCircle({
    required this.size,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: opacity),
        shape: BoxShape.circle,
      ),
    );
  }
}