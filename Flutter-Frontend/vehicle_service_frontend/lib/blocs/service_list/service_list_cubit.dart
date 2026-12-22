import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/api_service.dart';
import '../common.dart';
import 'service_list_state.dart';

class ServiceListCubit extends Cubit<ServiceListState> {
  ServiceListCubit(this._api) : super(const ServiceListState());

  final ApiService _api;

  Future<void> load({bool showLoading = true}) async {
    if (showLoading) emit(state.copyWith(status: LoadStatus.loading));
    try {
      final services = await _api.getAllServices();
      if (isClosed) return;
      emit(state.copyWith(status: LoadStatus.success, services: services));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: LoadStatus.failure, error: errorText(e)));
    }
  }

  Future<void> delete(int id) async {
    try {
      await _api.deleteService(id);
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(actionError: errorText(e)));
      emit(state.copyWith());
      return;
    }
    if (isClosed) return;
    await load(showLoading: false);
  }
}
