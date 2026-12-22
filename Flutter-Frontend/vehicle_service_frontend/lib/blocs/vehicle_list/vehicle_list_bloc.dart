import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/api_service.dart';
import '../common.dart';
import 'vehicle_list_event.dart';
import 'vehicle_list_state.dart';

class VehicleListBloc extends Bloc<VehicleListEvent, VehicleListState> {
  VehicleListBloc(this._api) : super(const VehicleListState()) {
    on<VehicleListStarted>(_onStarted);
    // restartable(): a new keystroke cancels the previous search.
    on<VehicleSearchChanged>(_onSearchChanged, transformer: restartable());
    on<VehicleDeleted>(_onDeleted);
  }

  final ApiService _api;

  Future<void> _onStarted(
    VehicleListStarted event,
    Emitter<VehicleListState> emit,
  ) =>
      _load(emit, '', showLoading: true);

  Future<void> _onSearchChanged(
    VehicleSearchChanged event,
    Emitter<VehicleListState> emit,
  ) async {
    // Debounce: wait for the user to stop typing.
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (emit.isDone) return;
    await _load(emit, event.query.trim());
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
    await _load(emit, state.query);
  }

  Future<void> _load(
    Emitter<VehicleListState> emit,
    String query, {
    bool showLoading = false,
  }) async {
    if (showLoading) {
      emit(state.copyWith(status: LoadStatus.loading, query: query));
    }
    try {
      final vehicles = query.isEmpty
          ? await _api.getAllVehicles()
          : await _api.searchVehicles(query);
      emit(state.copyWith(
        status: LoadStatus.success,
        vehicles: vehicles,
        query: query,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: LoadStatus.failure,
        error: errorText(e),
        query: query,
      ));
    }
  }
}
