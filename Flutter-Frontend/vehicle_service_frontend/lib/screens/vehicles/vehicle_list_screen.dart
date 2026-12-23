import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../blocs/common.dart';
import '../../blocs/vehicle_list/vehicle_list_bloc.dart';
import '../../blocs/vehicle_list/vehicle_list_event.dart';
import '../../blocs/vehicle_list/vehicle_list_state.dart';
import '../../widgets/action_buttons.dart';
import '../../widgets/app_data_table.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/page_body.dart';
import '../../widgets/page_header.dart';
import '../../widgets/pagination_bar.dart';
import '../../widgets/status_chip.dart';
import '../../widgets/status_views.dart';
import '../../widgets/vehicle_link.dart';

class VehicleListScreen extends StatelessWidget {
  const VehicleListScreen({super.key});

  Future<void> _confirmDelete(BuildContext context, int id) async {
    final ok = await showConfirmDialog(
      context,
      message: 'Are you sure you want to delete this vehicle?',
    );
    if (ok && context.mounted) {
      context.read<VehicleListBloc>().add(VehicleDeleted(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<VehicleListBloc>();

    return PageBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            title: 'Vehicles',
            actionLabel: '+ Add Vehicle',
            onAction: () => context.go('/vehicles/add'),
          ),
          const SizedBox(height: 20),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: TextField(
              decoration:
                  const InputDecoration(hintText: 'Search name, phone or vehicle no.'),
              onChanged: (value) => bloc.add(VehicleSearchChanged(value)),
            ),
          ),
          const SizedBox(height: 20),
          BlocConsumer<VehicleListBloc, VehicleListState>(
            listenWhen: (prev, curr) =>
                curr.actionError != null && prev.actionError != curr.actionError,
            listener: (context, state) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.actionError!)));
            },
            builder: (context, state) {
              switch (state.status) {
                case LoadStatus.initial:
                case LoadStatus.loading:
                  return const LoadingView();
                case LoadStatus.failure:
                  return ErrorView(
                    message: state.error ?? 'Failed to load vehicles.',
                    onRetry: () => bloc.add(VehicleSearchChanged(state.query)),
                  );
                case LoadStatus.success:
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PaginationBar(
                        page: state.page,
                        totalPages: state.totalPages,
                        totalElements: state.totalElements,
                        sortBy: state.sortBy,
                        ascending: state.ascending,
                        sortOptions: const {
                          'id': 'Date added',
                          'ownerName': 'Owner',
                          'vehicleNumber': 'Vehicle number',
                          'brand': 'Brand',
                          'purchaseYear': 'Purchase year',
                        },
                        onChanged: (page, sortBy, ascending) => bloc.add(
                            VehicleViewChanged(page, sortBy, ascending)),
                      ),
                      const SizedBox(height: 12),
                      AppDataTable(
                    emptyMessage: 'No vehicles found.',
                    columns: const [
                      'Vehicle Number',
                      'Owner',
                      'Phone',
                      'Vehicle',
                      'Fuel',
                      'Next Service',
                      'Status',
                      'Actions',
                    ],
                    rows: [
                      for (final v in state.vehicles)
                        [
                          VehicleLink(
                              vehicleId: v.id, label: v.vehicleNumber),
                          Text(v.ownerName),
                          Text(v.ownerPhone ?? '-'),
                          Text('${v.brand} ${v.model}'.trim()),
                          Text(v.fuelType),
                          Text(v.nextServiceDate ?? '-'),
                          StatusChip(
                            status: v.serviceStatus,
                            daysUntilDue: v.daysUntilDue,
                          ),
                          ActionButtons(
                            onEdit: () => context.go('/vehicles/edit/${v.id}'),
                            onDelete: () => _confirmDelete(context, v.id!),
                          ),
                        ],
                    ],
                  ),
                    ],
                  );
              }
            },
          ),
        ],
      ),
    );
  }
}