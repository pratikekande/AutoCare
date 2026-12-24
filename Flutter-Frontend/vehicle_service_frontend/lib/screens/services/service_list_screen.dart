import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../blocs/common.dart';
import '../../blocs/service_list/service_list_cubit.dart';
import '../../blocs/service_list/service_list_state.dart';
import '../../core/utils/formatters.dart';
import '../../widgets/action_buttons.dart';
import '../../widgets/app_data_table.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/page_body.dart';
import '../../widgets/page_header.dart';
import '../../widgets/pagination_bar.dart';
import '../../widgets/send_invoice_button.dart';
import '../../widgets/status_views.dart';

class ServiceListScreen extends StatelessWidget {
  const ServiceListScreen({super.key});

  Future<void> _confirmDelete(BuildContext context, int id) async {
    final ok = await showConfirmDialog(
      context,
      message: 'Are you sure you want to delete this service record?',
    );
    if (ok && context.mounted) {
      context.read<ServiceListCubit>().delete(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            title: 'Service Records',
            actionLabel: '+ Add Service',
            onAction: () => context.go('/services/add'),
          ),
          const SizedBox(height: 20),
          BlocConsumer<ServiceListCubit, ServiceListState>(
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
                    message: state.error ?? 'Failed to load service records.',
                    onRetry: context.read<ServiceListCubit>().load,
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
                          'serviceDate': 'Service date',
                          'nextServiceDate': 'Next service',
                          'cost': 'Cost',
                          'odometerReading': 'Odometer',
                        },
                        onChanged: context.read<ServiceListCubit>().changeView,
                      ),
                      const SizedBox(height: 12),
                      AppDataTable(
                    emptyMessage: 'No service records found.',
                    columns: const [
                      'Vehicle Number',
                      'Service Date',
                      'Service Type',
                      'Service Center',
                      'Cost',
                      'Odometer',
                      'Next Service Date',
                      'Actions',
                    ],
                    rows: [
                      for (final s in state.services)
                        [
                          Text(s.vehicleNumber),
                          Text(s.serviceDate),
                          Text(s.serviceType),
                          Text(s.serviceCenter),
                          Text(formatCurrency(s.cost)),
                          Text('${s.odometerReading} km'),
                          Text(s.nextServiceDate ?? '-'),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SendInvoiceButton(
                                  key: ValueKey(s.id), serviceId: s.id!),
                              ActionButtons(
                                onEdit: () =>
                                    context.go('/services/edit/${s.id}'),
                                onDelete: () => _confirmDelete(context, s.id!),
                              ),
                            ],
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
