// lib/feature/properties/views/property_create_view.dart
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class PropertyCreateView extends StatelessWidget {
  const PropertyCreateView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        title: const Text('Nueva Propiedad'),
      ),
      body: const Center(child: Text('Formulario de creación de inmueble')),
    );
  }
}