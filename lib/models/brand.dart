import 'package:material_ui/material_ui.dart';

class Brand {
  final String id;
  final String name;
  final String tagline;
  final Color primaryColor;
  final String imageUrl;

  const Brand({
    required this.id,
    required this.name,
    required this.tagline,
    required this.primaryColor,
    required this.imageUrl,
  });
}