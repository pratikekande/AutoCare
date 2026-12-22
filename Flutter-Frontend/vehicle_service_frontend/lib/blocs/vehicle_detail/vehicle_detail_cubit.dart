import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/api_service.dart';
import '../common.dart';
import 'vehicle_detail_state.dart';

class VehicleDetailCubit extends Cubit<VehicleDetailState> {
  VehicleDetailCubit(this._api, this.id) : super(const VehicleDetailState());

  final ApiService _api;
  final int id;

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));
    try {
      final detail = await _api.getVehicleDetails(id);
      if (isClosed) return;
      emit(state.copyWith(status: LoadStatus.success, detail: detail));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: LoadStatus.failure, error: errorText(e)));
    }
  }
}