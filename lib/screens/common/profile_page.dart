import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../logic/providers/auth_provider.dart';
import '../../logic/providers/food_provider.dart';
import '../../widgets/profile/profile_dialog_widgets.dart';
import '../../widgets/profile/profile_page_widgets.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String selectedLanguage = 'English';

  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      if (!mounted) return;

      final user = context.read<AuthProvider>().currentUser;
      if (user != null && user.id != null) {
        await context.read<FoodProvider>().loadFavorites(user.id!);
      }
    });
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _logout() {
    context.read<AuthProvider>().logout();

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.auth,
          (_) => false,
    );
  }

  void _showSwitchAccountSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return ProfileLogoutSheet(
          icon: Icons.switch_account_rounded,
          title: 'Switch account?',
          subtitle: 'Continue using ReLoop with another role anytime.',
          buttonText: 'Switch Account',
          buttonIcon: Icons.badge_outlined,
          onLogout: _logout,
        );
      },
    );
  }

  void _showLogoutSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return ProfileLogoutSheet(
          icon: Icons.logout_rounded,
          title: 'Logout?',
          subtitle: 'You can login again anytime using your account.',
          buttonText: 'Logout',
          buttonIcon: Icons.logout_rounded,
          onLogout: _logout,
        );
      },
    );
  }

  void _openPersonalDetailsSheet() {
    final user = context.read<AuthProvider>().currentUser;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return ProfileInfoSheet(
          title: 'Personal Details',
          icon: Icons.person_rounded,
          children: [
            ProfileInfoRow(label: 'Name', value: user?.name ?? 'User'),
            ProfileInfoRow(label: 'Email', value: user?.email ?? 'Not added'),
            ProfileInfoRow(label: 'Role', value: user?.role ?? 'Consumer'),
            ProfileInfoRow(
              label: 'Location',
              value: user?.locationName ?? 'Not selected',
            ),
          ],
        );
      },
    );
  }

  void _openLanguageSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return ProfileLanguageSheet(
          selectedLanguage: selectedLanguage,
          onSelect: (language) {
            setState(() => selectedLanguage = language);
            Navigator.pop(context);
            _showSnack('Language changed to $language');
          },
        );
      },
    );
  }

  void _showRateDialog() {
    showDialog(
      context: context,
      builder: (_) {
        return const ProfileSimpleDialog(
          icon: Icons.star_rounded,
          title: 'Enjoying ReLoop?',
          message:
          'Thank you for supporting ReLoop. Your rating helps us improve the experience and continue reducing food waste.',
          buttonText: 'Maybe Later',
        );
      },
    );
  }

  void _showPrivacyDialog() {
    showDialog(
      context: context,
      builder: (_) {
        return const ProfileSimpleDialog(
          icon: Icons.privacy_tip_rounded,
          title: 'Privacy Policy',
          message:
          'ReLoop respects your privacy. Your account details, selected location, favorites, orders, and app activity are used only to improve your experience inside the application. We do not sell personal information.',
          buttonText: 'Got it',
        );
      },
    );
  }

  void _showTermsDialog() {
    showDialog(
      context: context,
      builder: (_) {
        return const ProfileSimpleDialog(
          icon: Icons.description_rounded,
          title: 'Terms of Use',
          message:
          'By using ReLoop, users agree to use the app responsibly. Food availability, prices, and pickup details depend on each provider. ReLoop helps connect consumers with discounted food deals and supports sustainable food-saving behavior.',
          buttonText: 'I Understand',
        );
      },
    );
  }

  void _openFeedbackSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return ProfileFeedbackSheet(
          onSubmit: (message) {
            Navigator.pop(context);
            _showSnack('Thank you! Your feedback was submitted.');
          },
        );
      },
    );
  }

  void _confirmDeleteAccount() {
    showDialog(
      context: context,
      builder: (_) {
        return ProfileConfirmDialog(
          icon: Icons.delete_rounded,
          title: 'Delete account?',
          message:
          'This is a demo action for the project. In a real app, this would permanently remove your profile, orders, favorites, and saved data.',
          confirmText: 'Delete',
          onConfirm: () {
            Navigator.pop(context);
            _showSnack('Delete account action is not enabled in demo.');
          },
        );
      },
    );
  }

  void _openLocationSheet() {
    final user = context.read<AuthProvider>().currentUser;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return _LocationBottomSheet(
          initialLocationName: user?.locationName,
          onSave: (locationName, latitude, longitude) async {
            await context.read<AuthProvider>().updateUserLocation(
              locationName: locationName,
              latitude: latitude,
              longitude: longitude,
            );

            if (!mounted) return;

            Navigator.pop(context);
            _showSnack('$locationName saved successfully');
          },
        );
      },
    );
  }

  void _showAboutReLoop() {
    showAboutDialog(
      context: context,
      applicationName: 'ReLoop',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(
        Icons.eco_rounded,
        color: Color(0xFF0B4D2B),
        size: 42,
      ),
      children: const [
        SizedBox(height: 12),
        Text(
          'ReLoop is a smart food rescue mobile application designed to reduce food waste by connecting users with discounted food deals from nearby stores and restaurants.',
          style: TextStyle(fontSize: 14, height: 1.5),
        ),
        SizedBox(height: 12),
        Text(
          'Consumers can explore nearby food deals, save favorites, place orders, complete payments, and rate their experiences.',
          style: TextStyle(fontSize: 14, height: 1.5),
        ),
        SizedBox(height: 10),
        Text(
          'Providers can manage food listings, reservations, store information, and track their business performance through the dashboard.',
          style: TextStyle(fontSize: 14, height: 1.5),
        ),
        SizedBox(height: 10),
        Text(
          'Administrators can monitor users, orders, and overall platform activity to ensure smooth system management.',
          style: TextStyle(fontSize: 14, height: 1.5),
        ),
        SizedBox(height: 14),
        Text(
          'Together, ReLoop helps create a more sustainable community by saving food before it goes to waste.',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final food = context.watch<FoodProvider>();

    final user = auth.currentUser;
    final savedItems = food.favorites.length;

    return Scaffold(
      backgroundColor: const Color(0xFF061F14),
      body: Stack(
        children: [
          const ProfileBackground(),
          SafeArea(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 130),
              children: [
                ProfileTopBar(onAction: _openPersonalDetailsSheet),
                const SizedBox(height: 18),
                ProfileUserCard(
                  name: user?.name ?? 'User',
                  email: user?.email ?? '',
                  onTap: _openPersonalDetailsSheet,
                ),
                const SizedBox(height: 16),
                ProfileEcoProgressCard(savedItems: savedItems),
                const SizedBox(height: 22),
                ProfileSection(
                  title: 'General',
                  children: [
                    ProfileSettingTile(
                      icon: Icons.info_rounded,
                      title: 'About ReLoop',
                      onTap: _showAboutReLoop,
                    ),
                    ProfileSettingTile(
                      icon: Icons.location_on_rounded,
                      title: 'My location',
                      trailingText: user?.locationName ?? 'Add',
                      onTap: _openLocationSheet,
                    ),
                    ProfileSettingTile(
                      icon: Icons.language_rounded,
                      title: 'Language',
                      trailingText: selectedLanguage,
                      onTap: _openLanguageSheet,
                    ),
                    ProfileSettingTile(
                      icon: Icons.star_rounded,
                      title: 'Rate us',
                      onTap: _showRateDialog,
                    ),
                    ProfileSettingTile(
                      icon: Icons.privacy_tip_rounded,
                      title: 'Privacy Policy',
                      onTap: _showPrivacyDialog,
                    ),
                    ProfileSettingTile(
                      icon: Icons.description_rounded,
                      title: 'Terms of Use',
                      onTap: _showTermsDialog,
                    ),
                    ProfileSettingTile(
                      icon: Icons.feedback_rounded,
                      title: 'Feedback',
                      onTap: _openFeedbackSheet,
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const ProfileMissionCard(),
                const SizedBox(height: 24),
                const ProfileAccountTitle(),
                const SizedBox(height: 12),
                ProfileAccountActionCard(
                  icon: Icons.swap_horiz_rounded,
                  title: 'Switch Account',
                  subtitle: 'Sign out and choose another role',
                  color: const Color(0xFF2F8F46),
                  onTap: _showSwitchAccountSheet,
                ),
                const SizedBox(height: 12),
                ProfileAccountActionCard(
                  icon: Icons.logout_rounded,
                  title: 'Logout',
                  subtitle: 'Safely leave your current session',
                  color: const Color(0xFFFFA83D),
                  onTap: _showLogoutSheet,
                ),
                const SizedBox(height: 12),
                ProfileAccountActionCard(
                  icon: Icons.delete_rounded,
                  title: 'Delete Account',
                  subtitle: 'Demo danger action for this project',
                  color: const Color(0xFFE16B4A),
                  isDanger: true,
                  onTap: _confirmDeleteAccount,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationBottomSheet extends StatefulWidget {
  final String? initialLocationName;

  final Future<void> Function(
      String locationName,
      double latitude,
      double longitude,
      ) onSave;

  const _LocationBottomSheet({
    required this.initialLocationName,
    required this.onSave,
  });

  @override
  State<_LocationBottomSheet> createState() => _LocationBottomSheetState();
}

class _LocationBottomSheetState extends State<_LocationBottomSheet> {
  bool isSaving = false;
  String? selectedLocation;

  final Map<String, Map<String, double>> locations = {
    'Kadıköy, Istanbul': {'lat': 40.9917, 'lng': 29.0277},
    'Taksim, Istanbul': {'lat': 41.0369, 'lng': 28.9850},
    'Beşiktaş, Istanbul': {'lat': 41.0430, 'lng': 29.0094},
    'Sultanahmet, Istanbul': {'lat': 41.0082, 'lng': 28.9784},
    'Üsküdar, Istanbul': {'lat': 41.0220, 'lng': 29.0151},
  };

  @override
  void initState() {
    super.initState();

    if (widget.initialLocationName != null &&
        locations.containsKey(widget.initialLocationName)) {
      selectedLocation = widget.initialLocationName;
    }
  }

  void _showSheetSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _save() async {
    if (selectedLocation == null) {
      _showSheetSnack('Please select your location');
      return;
    }

    final location = locations[selectedLocation]!;
    setState(() => isSaving = true);

    try {
      await widget.onSave(
        selectedLocation!,
        location['lat']!,
        location['lng']!,
      );
    } catch (e) {
      if (!mounted) return;
      _showSheetSnack('Failed to save location: $e');
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ProfileSelectionSheet(
      icon: Icons.location_on_rounded,
      title: 'Choose your area',
      subtitle: 'ReLoop will show food deals near your selected area.',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<String>(
            initialValue: selectedLocation,
            dropdownColor: const Color(0xFFFAFFF8),
            borderRadius: BorderRadius.circular(18),
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Color(0xFF0B4D2B),
            ),
            decoration: InputDecoration(
              labelText: 'Select Area',
              prefixIcon: const Icon(
                Icons.map_rounded,
                color: Color(0xFF0B4D2B),
              ),
              filled: true,
              fillColor: const Color(0xFFF1FAEF),
              labelStyle: const TextStyle(
                color: Color(0xFF55725C),
                fontWeight: FontWeight.w700,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: Color(0xFFD9EBDD)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(
                  color: Color(0xFF0B4D2B),
                  width: 1.5,
                ),
              ),
            ),
            items: locations.keys.map((location) {
              return DropdownMenuItem(
                value: location,
                child: Text(
                  location,
                  style: const TextStyle(
                    color: Color(0xFF082C1A),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              );
            }).toList(),
            onChanged: isSaving
                ? null
                : (value) {
              setState(() => selectedLocation = value);
            },
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: isSaving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0B4D2B),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: isSaving
                  ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: Colors.white,
                ),
              )
                  : const Text(
                'Save Location',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}