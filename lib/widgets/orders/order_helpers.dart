import 'dart:io';

import 'package:flutter/material.dart';
import 'package:reloop/core/theme/app_colors.dart';

// return color based on current order status
Color orderStatusColor(String status) {
  switch (status.toLowerCase().trim()) {
    case 'completed':
      return AppColors.success;

    case 'cancelled':
    case 'canceled':
      return AppColors.error;

    case 'pending':
    default:
      return AppColors.warning;
  }
}

// return icon based on current order status
IconData orderStatusIcon(String status) {
  switch (status.toLowerCase().trim()) {
    case 'completed':
      return Icons.check_circle_rounded;

    case 'cancelled':
    case 'canceled':
      return Icons.cancel_rounded;

    case 'pending':
    default:
      return Icons.schedule_rounded;
  }
}

// format status text to readable UI text
String formatOrderStatus(String status) {
  final cleanStatus = status.trim();

  if (cleanStatus.isEmpty) {
    return 'Pending';
  }

  return cleanStatus[0].toUpperCase() +
      cleanStatus.substring(1).toLowerCase();
}

// convert raw database date into cleaner UI format
String formatOrderDate(String rawDate) {
  try {
    final date =
    DateTime.parse(rawDate).toLocal();

    final hour = date.hour == 0
        ? 12
        : date.hour > 12
        ? date.hour - 12
        : date.hour;

    final minute =
    date.minute.toString().padLeft(2, '0');

    final period =
    date.hour >= 12 ? 'PM' : 'AM';

    return '${date.day}/${date.month}/${date.year} • $hour:$minute $period';
  } catch (_) {
    return rawDate;
  }
}

class OrderImage extends StatelessWidget {
  final String? imagePath;
  final double size;

  const OrderImage({
    super.key,
    required this.imagePath,
    this.size = 86,
  });

  // check if image exists as local file
  bool _isFileImage(String? path) {
    if (path == null || path.trim().isEmpty) {
      return false;
    }

    return File(path.trim()).existsSync();
  }

  // check if image is from assets folder
  bool _isAssetImage(String? path) {
    if (path == null || path.trim().isEmpty) {
      return false;
    }

    return path.trim().startsWith('assets/');
  }

  @override
  Widget build(BuildContext context) {
    final path = imagePath?.trim();

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(27),
        border: Border.all(
          color: AppColors.white.withValues(alpha: 0.85),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),

      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),

        // load image from file or assets
        child: _isFileImage(path)
            ? Image.file(
          File(path!),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
          const OrderImageFallback(),
        )
            : _isAssetImage(path)
            ? Image.asset(
          path!,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
          const OrderImageFallback(),
        )
            : const OrderImageFallback(),
      ),
    );
  }
}

class OrderImageFallback extends StatelessWidget {
  const OrderImageFallback({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primarySoft,

      // fallback icon if image is missing
      child: const Icon(
        Icons.fastfood_rounded,
        color: AppColors.primaryDark,
        size: 34,
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  final String status;
  final Color color;
  final IconData icon;

  const StatusBadge({
    super.key,
    required this.status,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: color.withValues(alpha: 0.20),
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.10),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),

      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 15,
            color: color,
          ),

          const SizedBox(width: 6),

          Text(
            formatOrderStatus(status),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
              fontSize: 11.8,
            ),
          ),
        ],
      ),
    );
  }
}

class PressableCard extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const PressableCard({
    super.key,
    required this.child,
    required this.onTap,
  });

  @override
  State<PressableCard> createState() =>
      _PressableCardState();
}

class _PressableCardState
    extends State<PressableCard> {
  double _scale = 1;

  // small press animation effect
  void _setScale(double value) {
    if (!mounted) return;

    setState(() => _scale = value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _setScale(0.975),
      onTapUp: (_) => _setScale(1),
      onTapCancel: () => _setScale(1),
      onTap: widget.onTap,

      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 130),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}