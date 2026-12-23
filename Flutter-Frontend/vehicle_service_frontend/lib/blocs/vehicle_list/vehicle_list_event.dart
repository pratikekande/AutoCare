import 'package:equatable/equatable.dart';

sealed class VehicleListEvent extends Equatable {
  const VehicleListEvent();

  @override
  List<Object?> get props => [];
}

final class VehicleListStarted extends VehicleListEvent {
  const VehicleListStarted();
}

/// Events that reload the list. A newer one cancels the older one.
sealed class VehicleReload extends VehicleListEvent {
  const VehicleReload();
}

final class VehicleViewChanged extends VehicleReload {
  const VehicleViewChanged(this.page, this.sortBy, this.ascending);
  final int page;
  final String sortBy;
  final bool ascending;

  @override
  List<Object?> get props => [page, sortBy, ascending];
}

final class VehicleSearchChanged extends VehicleReload {
  const VehicleSearchChanged(this.query);
  final String query;

  @override
  List<Object?> get props => [query];
}

final class VehicleDeleted extends VehicleListEvent {
  const VehicleDeleted(this.id);
  final int id;

  @override
  List<Object?> get props => [id];
}
