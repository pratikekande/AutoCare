import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/service_record.dart';
import '../../services/api_service.dart';
import '../common.dart';
import 'service_form_state.dart';

class ServiceFormCubit extends Cubit<ServiceFormState> {
  ServiceFormCubit(this._api, {this.id}) : super(const ServiceFormState());

  final ApiService _api;
  final int? id;

  bool get isEdit => id != null;

  /// Loads the vehicle dropdown options (and the record when editing).
  Future<void> load() async {
    emit(state.copyWith(status: FormStatus.loading));
    try {
      final vehicles = await _api.getAllVehicles();
      final record = id == null ? null : await _api.getServiceById(id!);
      if (isClosed) return;
      emit(state.copyWith(
        status: FormStatus.ready,
        vehicles: vehicles,
        record: record,
      ));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: FormStatus.failure, error: errorText(e)));
    }
  }

  Future<void> submit(ServiceRecord record) async {
    emit(state.copyWith(status: FormStatus.submitting));
    try {
      if (id == null) {
        await _api.addService(record);
      } else {
        await _api.updateService(id!, record);
      }
      if (isClosed) return;
      emit(state.copyWith(status: FormStatus.success));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: FormStatus.ready, error: errorText(e)));
    }
  }
}
