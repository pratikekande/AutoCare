import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../blocs/common.dart';
import '../../blocs/vehicle_detail/vehicle_detail_cubit.dart';
import '../../blocs/vehicle_detail/vehicle_detail_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/vehicle_detail.dart';
import '../../widgets/app_data_table.dart';
import '../../widgets/page_body.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/status_chip.dart';
import '../../widgets/status_views.dart';

class VehicleDetailScreen extends StatelessWidget {
  const VehicleDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PageBody(
      child: BlocBuilder<VehicleDetailCubit, VehicleDetailState>(
        builder: (context, state) {
          switch (state.status) {
            case LoadStatus.initial:
            case LoadStatus.loading:
              return const LoadingView();
            case LoadStatus.failure:
              return ErrorView(
                message: state.error ?? 'Failed to load vehicle.',
                onRetry: context.read<VehicleDetailCubit>().load,
              );
            case LoadStatus.success:
              return _DetailContent(detail: state.detail!);
          }
        },
      ),
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({required this.detail});

  final VehicleDetail detail;

  @override
  Widget build(BuildContext context) {
    final v = detail.vehicle;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: () => context.go('/vehicles'),
          icon: const Icon(Icons.arrow_back, size: 18),
          label: const Text('Back to vehicles'),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              v.vehicleNumber,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: AppColors.textHeading,
              ),
            ),
            StatusChip(status: v.serviceStatus, daysUntilDue: v.daysUntilDue),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ElevatedButton(
              style: AppTheme.secondaryButton,
              onPressed: () => context.go('/vehicles/edit/${v.id}'),
              child: const Text('Edit Vehicle'),
            ),
            ElevatedButton(
              onPressed: () => context.go('/services/add'),
              child: const Text('+ Add Service'),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Wrap(
              spacing: 32,
              runSpacing: 20,
              children: [
                _Info(label: 'Owner', value: v.ownerName),
                _Info(label: 'Phone', value: v.ownerPhone ?? '-'),
                _Info(
                    label: 'Vehicle',
                    value: '${v.brand} ${v.model}'.trim()),
                _Info(label: 'Fuel Type', value: v.fuelType),
                _Info(
                    label: 'Purchase Year',
                    value: v.purchaseYear?.toString() ?? '-'),
                _Info(label: 'Last Service', value: v.lastServiceDate ?? '-'),
                _Info(label: 'Next Service', value: v.nextServiceDate ?? '-'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Services Done',
                value: '${detail.serviceCount}',
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: StatCard(
                label: 'Total Spent',
                value: formatCurrency(detail.totalSpent),
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        const Text(
          'Service History',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textHeading,
          ),
        ),
        const SizedBox(height: 16),
        AppDataTable(
          emptyMessage: 'No services recorded for this vehicle yet.',
          columns: const [
            'Date',
            'Type',
            'Service Center',
            'Cost',
            'Odometer',
            'Next Service',
            'Remarks',
          ],
          rows: [
            for (final s in detail.services)
              [
                Text(s.serviceDate),
                Text(s.serviceType),
                Text(s.serviceCenter),
                Text(formatCurrency(s.cost)),
                Text('${s.odometerReading} km'),
                Text(s.nextServiceDate ?? '-'),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 240),
                  child: Text(
                    s.remarks ?? '-',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
          ],
        ),
      ],
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
          const SizedBox(height: 4),
          Text(
            value.isEmpty ? '-' : value,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}