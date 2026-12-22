import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_colors.dart';

/// Vehicle number shown as a link to the vehicle's detail page.
class VehicleLink extends StatelessWidget {
  const VehicleLink({super.key, required this.vehicleId, required this.label});

  final int? vehicleId;
  final String label;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: vehicleId == null ? null : () => context.go('/vehicles/$vehicleId'),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}