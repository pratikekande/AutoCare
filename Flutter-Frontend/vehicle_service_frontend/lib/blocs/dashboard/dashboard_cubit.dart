import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/api_service.dart';
import '../common.dart';
import 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this._api) : super(const DashboardState());

  final ApiService _api;

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));
    try {
      final data = await _api.getDashboard();
      if (isClosed) return;
      emit(state.copyWith(status: LoadStatus.success, data: data));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: LoadStatus.failure, error: errorText(e)));
    }
  }
}
