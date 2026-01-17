import 'package:equatable/equatable.dart';

import '../../../domain/entities/destination.dart';
import '../../../domain/entities/ride.dart';

enum RideFlowStatus {
  idle,
  listening,
  confirming,
  searching,
  active,
  completed,
  failure,
}

class RideState extends Equatable {
  const RideState({
    required this.status,
    this.destination,
    this.ride,
    this.voicePrompt,
    this.errorMessage,
  });

  final RideFlowStatus status;
  final Destination? destination;
  final Ride? ride;
  final String? voicePrompt;
  final String? errorMessage;

  RideState copyWith({
    RideFlowStatus? status,
    Destination? destination,
    Ride? ride,
    String? voicePrompt,
    String? errorMessage,
  }) {
    return RideState(
      status: status ?? this.status,
      destination: destination ?? this.destination,
      ride: ride ?? this.ride,
      voicePrompt: voicePrompt ?? this.voicePrompt,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    destination,
    ride,
    voicePrompt,
    errorMessage,
  ];
}
