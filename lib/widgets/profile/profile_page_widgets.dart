import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class ProfileBackground extends StatelessWidget {
  const ProfileBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // main gradient background for the profile page
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: AppColors.mainGradient,
          ),
          child: SizedBox.expand(),
        ),

        // top glowing background effect
        Positioned(
          top: -90,
          right: -80,
          child: _BlurGlow(
            size: 280,
            color: AppColors.ecoLime.withValues(alpha: 0.18),
          ),
        ),

        // bottom glowing background effect
        Positioned(
          bottom: -120,
          left: -90,
          child: _BlurGlow(
            size: 300,
            color: AppColors.primary.withValues(alpha: 0.22),
          ),
        ),

        Positioned(
          top: 95,
          right: 22,
          child: Icon(
            Icons.eco_outlined,
            size: 96,
            color: AppColors.white.withValues(alpha: 0.05),
          ),
        ),
      ],
    );
  }
}

class ProfileTopBar extends StatelessWidget {
  final VoidCallback onAction;

  const ProfileTopBar({
    super.key,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'My Profile',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 33,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.8,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'Manage your ReLoop account',
                style: TextStyle(
                  color: AppColors.ecoLimeSoft,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),

        // top right profile action button
        _GlassButton(
          icon: Icons.person_rounded,
          onTap: onAction,
        ),
      ],
    );
  }
}

class ProfileUserCard extends StatelessWidget {
  final String name;
  final String email;
  final VoidCallback onTap;

  const ProfileUserCard({
    super.key,
    required this.name,
    required this.email,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _Entrance(
      delay: 0,
      child: _TapScale(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: _premiumBox(radius: 32),
          child: Row(
            children: [
              // user avatar section
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  gradient: AppColors.limeGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.greenShadow.withValues(alpha: 0.65),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: AppColors.primaryDeep,
                  size: 36,
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isEmpty ? 'User' : name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.primaryDeep,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      email.isEmpty ? 'No email added' : email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textMedium,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 10),

                    // verified user badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryMist,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: const Text(
                        'Verified ReLoop Member',
                        style: TextStyle(
                          color: AppColors.primaryDeep,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: AppColors.textMedium,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileEcoProgressCard extends StatelessWidget {
  final int savedItems;

  const ProfileEcoProgressCard({
    super.key,
    required this.savedItems,
  });

  @override
  Widget build(BuildContext context) {
    // calculate eco progress percentage
    final progress =
    (savedItems / 10).clamp(0.08, 1.0).toDouble();

    return _Entrance(
      delay: 70,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: _premiumBox(radius: 28),
        child: Row(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: const BoxDecoration(
                gradient: AppColors.mainGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                color: AppColors.white,
                size: 28,
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Eco Progress',
                    style: TextStyle(
                      color: AppColors.primaryDeep,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    savedItems == 0
                        ? 'Start saving your first deal'
                        : 'You saved $savedItems deals from waste',
                    style: const TextStyle(
                      color: AppColors.textMedium,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // progress bar for saved food deals
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: AppColors.primarySoft,
                      valueColor:
                      const AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const ProfileSection({
    super.key,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return _Entrance(
      delay: 120,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _WhiteSectionTitle(title),

          const SizedBox(height: 12),

          // reusable section container
          Container(
            decoration: _premiumBox(radius: 30),
            child: Column(
              children: List.generate(children.length, (index) {
                return Column(
                  children: [
                    children[index],

                    // divider between settings items
                    if (index != children.length - 1)
                      const Padding(
                        padding: EdgeInsets.only(
                          left: 72,
                          right: 16,
                        ),
                        child: Divider(
                          height: 1,
                          color: AppColors.borderSoft,
                        ),
                      ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileSettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? trailingText;
  final Color? iconColor;
  final VoidCallback onTap;

  const ProfileSettingTile({
    super.key,
    required this.icon,
    required this.title,
    this.trailingText,
    this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = iconColor ?? AppColors.primary;

    // special style for location tile
    final isLocation =
    title.toLowerCase().contains('location');

    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
          child: Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  gradient:
                  isLocation
                      ? AppColors.mainGradient
                      : null,
                  color:
                  isLocation
                      ? null
                      : color.withValues(alpha: 0.11),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color:
                  isLocation
                      ? AppColors.white
                      : color,
                  size: 21,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),

              // optional value shown on the right side
              if (trailingText != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryMist,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    trailingText!,
                    style: const TextStyle(
                      color: AppColors.primaryDeep,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),

                const SizedBox(width: 8),
              ],

              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: AppColors.textMedium,
                size: 15,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileMissionCard extends StatelessWidget {
  const ProfileMissionCard({super.key});

  @override
  Widget build(BuildContext context) {
    return _Entrance(
      delay: 170,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: AppColors.mainGradient,
          borderRadius: BorderRadius.circular(30),
          boxShadow: const [
            BoxShadow(
              color: AppColors.greenShadow,
              blurRadius: 24,
              offset: Offset(0, 13),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 64,
              height: 64,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.16),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.white.withValues(alpha: 0.18),
                ),
              ),

              // animated app logo
              child: ClipOval(
                child: Image.asset(
                  'assets/images/logomotion.gif',
                  fit: BoxFit.cover,
                ),
              ),
            ),

            const SizedBox(width: 14),

            const Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your ReLoop Impact',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),

                  SizedBox(height: 5),

                  Text(
                    'Every saved deal helps reduce food waste.',
                    style: TextStyle(
                      color: AppColors.ecoLimeSoft,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),

            const Icon(
              Icons.arrow_forward_rounded,
              color: AppColors.white,
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileAccountTitle extends StatelessWidget {
  const ProfileAccountTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return const _WhiteSectionTitle('Account');
  }
}

class ProfileAccountActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final bool isDanger;
  final VoidCallback onTap;

  const ProfileAccountActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    this.isDanger = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final actionColor =
    isDanger ? AppColors.error : color;

    return _Entrance(
      delay: 190,
      child: _TapScale(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: _premiumBox(radius: 28),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: actionColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  icon,
                  color: actionColor,
                  size: 25,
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
                      style: TextStyle(
                        color:
                        isDanger
                            ? AppColors.error
                            : AppColors.textDark,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.textMedium,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),

              Icon(
                Icons.arrow_forward_ios_rounded,
                color: actionColor.withValues(alpha: 0.72),
                size: 15,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// reusable premium container decoration
BoxDecoration _premiumBox({
  required double radius,
}) {
  return BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(
      color: AppColors.borderSoft,
    ),
    boxShadow: const [
      BoxShadow(
        color: AppColors.greenShadow,
        blurRadius: 22,
        offset: Offset(0, 12),
      ),
    ],
  );
}

class _WhiteSectionTitle extends StatelessWidget {
  final String title;

  const _WhiteSectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(
        color: AppColors.white.withValues(alpha: 0.74),
        fontSize: 12,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.15,
      ),
    );
  }
}

class _GlassButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _GlassButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _TapScale(
      onTap: onTap,
      child: Container(
        width: 49,
        height: 49,
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppColors.white.withValues(alpha: 0.16),
          ),
        ),
        child: Icon(
          icon,
          color: AppColors.white,
          size: 24,
        ),
      ),
    );
  }
}

class _BlurGlow extends StatelessWidget {
  final double size;
  final Color color;

  const _BlurGlow({
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    // blurred glowing circle effect
    return ImageFiltered(
      imageFilter: ImageFilter.blur(
        sigmaX: 28,
        sigmaY: 28,
      ),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _Entrance extends StatelessWidget {
  final Widget child;
  final int delay;

  const _Entrance({
    required this.child,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    // entrance animation used across profile widgets
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(
        milliseconds: 480 + delay,
      ),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 16 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class _TapScale extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const _TapScale({
    required this.child,
    required this.onTap,
  });

  @override
  State<_TapScale> createState() =>
      _TapScaleState();
}

class _TapScaleState extends State<_TapScale> {
  bool pressed = false;

  @override
  Widget build(BuildContext context) {
    // small scale animation when pressing cards/buttons
    return AnimatedScale(
      scale: pressed ? 0.97 : 1,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) =>
            setState(() => pressed = true),
        onTapCancel: () =>
            setState(() => pressed = false),
        onTapUp: (_) {
          setState(() => pressed = false);
          widget.onTap();
        },
        child: widget.child,
      ),
    );
  }
}