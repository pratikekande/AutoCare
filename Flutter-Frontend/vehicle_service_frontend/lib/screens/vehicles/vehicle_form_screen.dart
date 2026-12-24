import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../blocs/common.dart';
import '../../blocs/vehicle_form/vehicle_form_cubit.dart';
import '../../blocs/vehicle_form/vehicle_form_state.dart';
import '../../models/vehicle.dart';
import '../../widgets/app_dropdown.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/form_actions.dart';
import '../../widgets/form_card.dart';
import '../../widgets/form_grid.dart';
import '../../widgets/page_body.dart';
import '../../widgets/status_views.dart';

const _fuelTypes = ['Petrol', 'Diesel', 'Electric', 'Hybrid', 'CNG'];

/// Add + Edit vehicle. Edit mode is decided by the cubit's `id`.
class VehicleFormScreen extends StatelessWidget {
  const VehicleFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<VehicleFormCubit>();

    return PageBody(
      child: BlocConsumer<VehicleFormCubit, VehicleFormState>(
        listener: (context, state) {
          if (state.status == FormStatus.success) {
            context.go('/vehicles');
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
                message: state.error ?? 'Failed to load vehicle.',
                onRetry: cubit.load,
              );
            case FormStatus.ready:
            case FormStatus.submitting:
            case FormStatus.success:
              return FormCard(
                title: cubit.isEdit ? 'Edit Vehicle' : 'Add Vehicle',
                subtitle: cubit.isEdit
                    ? 'Update the details for vehicle ${state.vehicle?.vehicleNumber ?? ''}.'
                    : 'Enter the details below to add a new vehicle.',
                child: _VehicleForm(
                  initial: state.vehicle,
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

class _VehicleForm extends StatefulWidget {
  const _VehicleForm({
    required this.initial,
    required this.isEdit,
    required this.submitting,
  });

  final Vehicle? initial;
  final bool isEdit;
  final bool submitting;

  @override
  State<_VehicleForm> createState() => _VehicleFormState();
}

class _VehicleFormState extends State<_VehicleForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _owner;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late final TextEditingController _number;
  late final TextEditingController _brand;
  late final TextEditingController _model;
  late final TextEditingController _year;
  String? _fuelType;

  @override
  void initState() {
    super.initState();
    final v = widget.initial;
    _owner = TextEditingController(text: v?.ownerName ?? '');
    _phone = TextEditingController(text: v?.ownerPhone ?? '');
    _email = TextEditingController(text: v?.ownerEmail ?? '');
    _number = TextEditingController(text: v?.vehicleNumber ?? '');
    _brand = TextEditingController(text: v?.brand ?? '');
    _model = TextEditingController(text: v?.model ?? '');
    _year = TextEditingController(text: v?.purchaseYear?.toString() ?? '');
    _fuelType = _fuelTypes.contains(v?.fuelType) ? v!.fuelType : null;
  }

  @override
  void dispose() {
    _owner.dispose();
    _phone.dispose();
    _email.dispose();
    _number.dispose();
    _brand.dispose();
    _model.dispose();
    _year.dispose();
    super.dispose();
  }

  String? _validatePhone(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return 'Required';
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(value)) {
      return 'Enter a valid 10-digit mobile number';
    }
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    context.read<VehicleFormCubit>().submit(
          Vehicle(
            ownerName: _owner.text.trim(),
            ownerPhone: _phone.text.trim(),
            ownerEmail: _email.text.trim(),
            vehicleNumber: _number.text.trim(),
            brand: _brand.text.trim(),
            model: _model.text.trim(),
            fuelType: _fuelType!,
            purchaseYear: int.parse(_year.text.trim()),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          FormGrid(
            children: [
              AppTextField(
                label: 'Owner Name',
                controller: _owner,
                hint: 'e.g. Rahul Sharma',
              ),
              AppTextField(
                label: 'Phone Number',
                controller: _phone,
                hint: '10-digit mobile number',
                prefixText: '+91  ',
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                validator: _validatePhone,
              ),
              AppTextField(
                label: 'Email (optional)',
                controller: _email,
                hint: 'customer@example.com',
                required: false,
                keyboardType: TextInputType.emailAddress,
              ),
              AppTextField(
                label: 'Vehicle Number',
                controller: _number,
                hint: 'e.g. MH12AB1234',
              ),
              AppDropdown<String>(
                label: 'Fuel Type',
                hint: 'Select Fuel Type',
                initialValue: _fuelType,
                items: [
                  for (final f in _fuelTypes)
                    DropdownMenuItem(value: f, child: Text(f)),
                ],
                onChanged: (v) => _fuelType = v,
              ),
              AppTextField(
                label: 'Brand',
                controller: _brand,
                hint: 'e.g. Honda',
              ),
              AppTextField(
                label: 'Model',
                controller: _model,
                hint: 'e.g. Activa',
              ),
              AppTextField(
                label: 'Purchase Year',
                controller: _year,
                hint: 'e.g. 2020',
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
            ],
          ),
          const SizedBox(height: 28),
          FormActions(
            saveLabel: widget.isEdit ? 'Update Vehicle' : 'Save Vehicle',
            submitting: widget.submitting,
            onSave: _save,
            onCancel: () => context.go('/vehicles'),
          ),
        ],
      ),
    );
  }
}
