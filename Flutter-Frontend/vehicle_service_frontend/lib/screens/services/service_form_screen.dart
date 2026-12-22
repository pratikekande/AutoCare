import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../blocs/common.dart';
import '../../blocs/service_form/service_form_cubit.dart';
import '../../blocs/service_form/service_form_state.dart';
import '../../models/service_record.dart';
import '../../models/vehicle.dart';
import '../../widgets/app_dropdown.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/date_field.dart';
import '../../widgets/form_actions.dart';
import '../../widgets/form_card.dart';
import '../../widgets/form_grid.dart';
import '../../widgets/page_body.dart';
import '../../widgets/status_views.dart';

/// Add + Edit service record. Edit mode is decided by the cubit's `id`.
class ServiceFormScreen extends StatelessWidget {
  const ServiceFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ServiceFormCubit>();

    return PageBody(
      child: BlocConsumer<ServiceFormCubit, ServiceFormState>(
        listener: (context, state) {
          if (state.status == FormStatus.success) {
            context.go('/services');
          } else if (state.status == FormStatus.ready && state.error != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.error!)));
          }
        },
        builder: (context, state) {
          switch (state.status) {
            case FormStatus.loading:
              return const LoadingView();
            case FormStatus.failure:
              return ErrorView(
                message: state.error ?? 'Failed to load form data.',
                onRetry: cubit.load,
              );
            case FormStatus.ready:
            case FormStatus.submitting:
            case FormStatus.success:
              return FormCard(
                title: cubit.isEdit ? 'Edit Service Record' : 'Add Service Record',
                subtitle: cubit.isEdit
                    ? 'Update the service details.'
                    : 'Document the service performed on the vehicle.',
                child: _ServiceForm(
                  vehicles: state.vehicles,
                  initial: state.record,
                  isEdit: cubit.isEdit,
                  submitting: state.status == FormStatus.submitting,
                ),
              );
          }
        },
      ),
    );
  }
}

class _ServiceForm extends StatefulWidget {
  const _ServiceForm({
    required this.vehicles,
    required this.initial,
    required this.isEdit,
    required this.submitting,
  });

  final List<Vehicle> vehicles;
  final ServiceRecord? initial;
  final bool isEdit;
  final bool submitting;

  @override
  State<_ServiceForm> createState() => _ServiceFormState();
}

class _ServiceFormState extends State<_ServiceForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _serviceDate;
  late final TextEditingController _serviceType;
  late final TextEditingController _serviceCenter;
  late final TextEditingController _cost;
  late final TextEditingController _odometer;
  late final TextEditingController _nextServiceDate;
  late final TextEditingController _remarks;
  int? _vehicleId;

  @override
  void initState() {
    super.initState();
    final r = widget.initial;
    _serviceDate = TextEditingController(text: r?.serviceDate ?? '');
    _serviceType = TextEditingController(text: r?.serviceType ?? '');
    _serviceCenter = TextEditingController(text: r?.serviceCenter ?? '');
    _cost = TextEditingController(
      text: r == null
          ? ''
          : (r.cost == r.cost.roundToDouble()
              ? r.cost.toInt().toString()
              : r.cost.toString()),
    );
    _odometer = TextEditingController(text: r?.odometerReading.toString() ?? '');
    _nextServiceDate = TextEditingController(text: r?.nextServiceDate ?? '');
    _remarks = TextEditingController(text: r?.remarks ?? '');
    _vehicleId = widget.vehicles.any((v) => v.id == r?.vehicleId)
        ? r!.vehicleId
        : null;
  }

  @override
  void dispose() {
    _serviceDate.dispose();
    _serviceType.dispose();
    _serviceCenter.dispose();
    _cost.dispose();
    _odometer.dispose();
    _nextServiceDate.dispose();
    _remarks.dispose();
    super.dispose();
  }

  DateTime? _parse(String text) => DateTime.tryParse(text.trim());

  String? _validateServiceDate(String? v) {
    if (v == null || v.isEmpty) return 'Required';
    final date = _parse(v);
    if (date != null && date.isAfter(DateTime.now())) {
      return 'Service date cannot be in the future';
    }
    return null;
  }

  String? _validateNextServiceDate(String? v) {
    if (v == null || v.isEmpty) return null; // optional
    final next = _parse(v);
    final service = _parse(_serviceDate.text);
    if (next != null && service != null && !next.isAfter(service)) {
      return 'Must be after the service date';
    }
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final next = _nextServiceDate.text.trim();
    final remarks = _remarks.text.trim();

    context.read<ServiceFormCubit>().submit(
          ServiceRecord(
            vehicleId: _vehicleId!,
            serviceDate: _serviceDate.text.trim(),
            serviceType: _serviceType.text.trim(),
            serviceCenter: _serviceCenter.text.trim(),
            cost: double.parse(_cost.text.trim()),
            odometerReading: int.parse(_odometer.text.trim()),
            nextServiceDate: next.isEmpty ? null : next,
            remarks: remarks.isEmpty ? null : remarks,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.isEdit;

    return Form(
      key: _formKey,
      child: Column(
        children: [
          FormGrid(
            children: [
              AppDropdown<int>(
                label: 'Select Vehicle',
                hint: 'Select Vehicle',
                initialValue: _vehicleId,
                items: [
                  for (final v in widget.vehicles)
                    DropdownMenuItem(
                      value: v.id!,
                      child: Text(
                        '${v.vehicleNumber} - ${v.ownerName}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (v) => _vehicleId = v,
              ),
              DateField(
                label: 'Service Date',
                controller: _serviceDate,
                validator: _validateServiceDate,
                lastDate: () => DateTime.now(),
              ),
              AppTextField(
                label: 'Service Type',
                controller: _serviceType,
                hint: editing ? null : 'e.g. Oil Change',
              ),
              AppTextField(
                label: 'Service Center',
                controller: _serviceCenter,
                hint: editing ? null : 'e.g. Honda Service Center',
              ),
              AppTextField(
                label: 'Cost (₹)',
                controller: _cost,
                hint: editing ? null : 'e.g. 1500',
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
              ),
              AppTextField(
                label: 'Odometer Reading (km)',
                controller: _odometer,
                hint: editing ? null : 'e.g. 15000',
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              DateField(
                label: 'Next Service Date',
                controller: _nextServiceDate,
                required: false,
                validator: _validateNextServiceDate,
                firstDate: () => (_parse(_serviceDate.text) ?? DateTime.now())
                    .add(const Duration(days: 1)),
              ),
              FullWidth(
                child: AppTextField(
                  label: 'Remarks',
                  controller: _remarks,
                  hint: editing ? null : 'Any additional notes...',
                  required: false,
                  minLines: 4,
                  maxLines: 6,
                  keyboardType: TextInputType.multiline,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          FormActions(
            saveLabel:
                editing ? 'Update Service Record' : 'Save Service Record',
            submitting: widget.submitting,
            onSave: _save,
            onCancel: () => context.go('/services'),
          ),
        ],
      ),
    );
  }
}
