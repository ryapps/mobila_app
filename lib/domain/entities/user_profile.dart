import 'package:equatable/equatable.dart';

import 'destination.dart';

class UserProfile extends Equatable {
  const UserProfile({
    required this.disabilityType,
    required this.interactionMode,
    required this.routineDestinations,
  });

  final String disabilityType;
  final String interactionMode;
  final List<Destination> routineDestinations;

  @override
  List<Object?> get props => [
    disabilityType,
    interactionMode,
    routineDestinations,
  ];
}
