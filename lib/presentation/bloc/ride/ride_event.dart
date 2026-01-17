import 'package:equatable/equatable.dart';

import '../../../domain/entities/destination.dart';

abstract class RideEvent extends Equatable {
  const RideEvent();

  @override
  List<Object?> get props => [];
}

class RideVoiceInputSubmitted extends RideEvent {
  const RideVoiceInputSubmitted(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

class RideDestinationConfirmed extends RideEvent {
  const RideDestinationConfirmed(this.destination);

  final Destination destination;

  @override
  List<Object?> get props => [destination];
}

class RideTrackingStarted extends RideEvent {
  const RideTrackingStarted();
}

class RideReset extends RideEvent {
  const RideReset();
}
