import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

class ProviderMapInfo {
  final String businessName;
  final String address;
  final String category;
  final LatLng point;
  final IconData icon;
  final Color color;
  final String? imagePath;

  const ProviderMapInfo({
    required this.businessName,
    required this.address,
    required this.category,
    required this.point,
    required this.icon,
    required this.color,
    this.imagePath,
  });
}