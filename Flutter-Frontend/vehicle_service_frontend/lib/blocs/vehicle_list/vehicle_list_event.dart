import 'package:equatable/equatable.dart';

sealed class VehicleListEvent extends Equatable {
  const VehicleListEvent();

  @override
  List<Object?> get props => [];
}

final class VehicleListStarted extends VehicleListEvent {
  const VehicleListStarted();
}

final class VehicleSearchChanged extends VehicleListEvent {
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
