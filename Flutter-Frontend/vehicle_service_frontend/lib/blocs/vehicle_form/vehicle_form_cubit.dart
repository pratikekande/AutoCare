import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/vehicle.dart';
import '../../services/api_service.dart';
import '../common.dart';
import 'vehicle_form_state.dart';

class VehicleFormCubit extends Cubit<VehicleFormState> {
  VehicleFormCubit(this._api, {this.id})
      : super(VehicleFormState(
          status: id == null ? FormStatus.ready : FormStatus.loading,
        ));

  final ApiService _api;
  final int? id;

  bool get isEdit => id != null;

  /// Loads the vehicle when editing. No-op when adding.
  Future<void> load() async {
    if (id == null) return;
    emit(state.copyWith(status: FormStatus.loading));
    try {
      final vehicle = await _api.getVehicleById(id!);
      if (isClosed) return;
      emit(state.copyWith(status: FormStatus.ready, vehicle: vehicle));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: FormStatus.failure, error: errorText(e)));
    }
  }

  Future<void> submit(Vehicle vehicle) async {
    emit(state.copyWith(status: FormStatus.submitting));
    try {
      if (id == null) {
        await _api.addVehicle(vehicle);
      } else {
        await _api.updateVehicle(id!, vehicle);
      }
      if (isClosed) return;
      emit(state.copyWith(status: FormStatus.success));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: FormStatus.ready, error: errorText(e)));
    }
  }
}
