import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/api_service.dart';
import '../common.dart';
import 'service_list_state.dart';

class ServiceListCubit extends Cubit<ServiceListState> {
  ServiceListCubit(this._api) : super(const ServiceListState());

  final ApiService _api;

  int _latestRequest = 0;

  Future<void> load({bool showLoading = true}) async {
    final request = ++_latestRequest;
    if (showLoading) emit(state.copyWith(status: LoadStatus.loading));
    try {
      final result = await _api.getServicePage(
        page: state.page,
        sortBy: state.sortBy,
        ascending: state.ascending,
      );
      // Ignore a slow reply if a newer page or sort was requested.
      if (isClosed || request != _latestRequest) return;
      emit(state.copyWith(
        status: LoadStatus.success,
        services: result.content,
        page: result.page,
        totalPages: result.totalPages,
        totalElements: result.totalElements,
      ));
    } catch (e) {
      if (isClosed || request != _latestRequest) return;
      emit(state.copyWith(status: LoadStatus.failure, error: errorText(e)));
    }
  }

  Future<void> changeView(int page, String sortBy, bool ascending) {
    emit(state.copyWith(page: page, sortBy: sortBy, ascending: ascending));
    return load(showLoading: false);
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
    if (state.services.length == 1 && state.page > 0) {
      emit(state.copyWith(page: state.page - 1));
    }
    await load(showLoading: false);
  }
}
