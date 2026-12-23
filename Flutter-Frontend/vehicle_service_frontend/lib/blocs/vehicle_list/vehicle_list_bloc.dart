import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/api_service.dart';
import '../common.dart';
import 'vehicle_list_event.dart';
import 'vehicle_list_state.dart';

class VehicleListBloc extends Bloc<VehicleListEvent, VehicleListState> {
  VehicleListBloc(this._api) : super(const VehicleListState()) {
    on<VehicleListStarted>(_onStarted);
    // restartable(): a newer search, page or sort cancels the previous one.
    on<VehicleReload>(_onReload, transformer: restartable());
    on<VehicleDeleted>(_onDeleted);
  }

  final ApiService _api;

  Future<void> _onStarted(
    VehicleListStarted event,
    Emitter<VehicleListState> emit,
  ) =>
      _load(emit, showLoading: true);

  Future<void> _onReload(
    VehicleReload event,
    Emitter<VehicleListState> emit,
  ) async {
    switch (event) {
      case VehicleSearchChanged(:final query):
        emit(state.copyWith(query: query.trim(), page: 0));
        // Debounce: wait for the user to stop typing.
        await Future<void>.delayed(const Duration(milliseconds: 400));
        if (emit.isDone) return;
      case VehicleViewChanged(:final page, :final sortBy, :final ascending):
        emit(state.copyWith(page: page, sortBy: sortBy, ascending: ascending));
    }
    await _load(emit);
  }

  Future<void> _onDeleted(
    VehicleDeleted event,
    Emitter<VehicleListState> emit,
  ) async {
    try {
      await _api.deleteVehicle(event.id);
    } catch (e) {
      // Emit the error, then clear it so the same error can show again.
      emit(state.copyWith(actionError: errorText(e)));
      emit(state.copyWith());
      return;
    }
    // If that was the only row on this page, go back one page.
    if (state.vehicles.length == 1 && state.page > 0) {
      emit(state.copyWith(page: state.page - 1));
    }
    await _load(emit);
  }

  Future<void> _load(
    Emitter<VehicleListState> emit, {
    bool showLoading = false,
  }) async {
    if (showLoading) emit(state.copyWith(status: LoadStatus.loading));
    try {
      final result = await _api.getVehiclePage(
        query: state.query,
        page: state.page,
        sortBy: state.sortBy,
        ascending: state.ascending,
      );
      if (emit.isDone) return;
      emit(state.copyWith(
        status: LoadStatus.success,
        vehicles: result.content,
        page: result.page,
        totalPages: result.totalPages,
        totalElements: result.totalElements,
      ));
    } catch (e) {
      if (emit.isDone) return;
      emit(state.copyWith(status: LoadStatus.failure, error: errorText(e)));
    }
  }
}
