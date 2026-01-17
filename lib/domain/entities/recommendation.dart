import 'package:equatable/equatable.dart';

import 'destination.dart';

class Recommendation extends Equatable {
  const Recommendation({
    required this.destinations,
    required this.vehicleSuggestion,
    required this.vehicleNote,
  });

  final List<Destination> destinations;
  final String vehicleSuggestion;
  final String vehicleNote;

  @override
  List<Object?> get props => [destinations, vehicleSuggestion, vehicleNote];
}
