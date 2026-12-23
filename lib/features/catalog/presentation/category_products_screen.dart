import 'package:flutter/material.dart';

import 'package:remas_land/features/catalog/presentation/categories_screen.dart';

/// Category products route (`/category/:slug`) backed by the Figma
/// Categories screen (node 235:2883).
class CategoryProductsScreen extends StatelessWidget {
  const CategoryProductsScreen({required this.slug, super.key});

  final String slug;

  @override
  Widget build(BuildContext context) {
    return CategoriesScreen(initialCategoryId: slug);
  }
}
