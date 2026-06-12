import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import 'package:reloop/core/theme/app_colors.dart';

class MapZoomControls extends StatelessWidget {
  final MapController mapController;
  final VoidCallback onNearMe;

  const MapZoomControls({
    super.key,
    required this.mapController,
    required this.onNearMe,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 16,
      bottom: 292,
      child: Column(
        children: [
          // zoom in button
          _MapFab(
            heroTag: 'zoom-in',
            icon: Icons.add_rounded,
            backgroundColor: Colors.white,
            foregroundColor: AppColors.primaryDark,
            onPressed: () {
              final currentZoom =
                  mapController.camera.zoom;

              // prevent zooming above map max zoom
              mapController.move(
                mapController.camera.center,
                math.min(currentZoom + 1, 18),
              );
            },
          ),

          const SizedBox(height: 10),

          // zoom out button
          _MapFab(
            heroTag: 'zoom-out',
            icon: Icons.remove_rounded,
            backgroundColor: Colors.white,
            foregroundColor: AppColors.primaryDark,
            onPressed: () {
              final currentZoom =
                  mapController.camera.zoom;

              // prevent zooming below map min zoom
              mapController.move(
                mapController.camera.center,
                math.max(currentZoom - 1, 3),
              );
            },
          ),

          const SizedBox(height: 10),

          // move map camera to current user location
          _MapFab(
            heroTag: 'near-me',
            icon: Icons.my_location_rounded,
            backgroundColor: AppColors.primaryDark,
            foregroundColor: Colors.white,
            onPressed: onNearMe,
            large: true,
          ),
        ],
      ),
    );
  }
}

class _MapFab extends StatelessWidget {
  final String heroTag;
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback onPressed;
  final bool large;

  const _MapFab({
    required this.heroTag,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onPressed,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: large ? 52 : 44,
      height: large ? 52 : 44,
      child: FloatingActionButton(
        heroTag: heroTag,
        mini: !large,
        backgroundColor: backgroundColor,
        elevation: 0,
        onPressed: onPressed,
        shape: const CircleBorder(),

        // custom shadow container for premium floating effect
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: large
                    ? AppColors.primaryDark.withValues(alpha: 0.24)
                    : Colors.black.withValues(alpha: 0.10),
                blurRadius: large ? 18 : 14,
                offset: const Offset(0, 7),
              ),
            ],
          ),

          child: Icon(
            icon,
            color: foregroundColor,
            size: large ? 23 : 21,
          ),
        ),
      ),
    );
  }
}