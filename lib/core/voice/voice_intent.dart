import 'package:equatable/equatable.dart';

abstract class VoiceIntent extends Equatable {
  const VoiceIntent();

  @override
  List<Object?> get props => [];
}

/// Intent to go to a specific place
class GoToPlaceIntent extends VoiceIntent {
  const GoToPlaceIntent({
    required this.placeType,
    this.placeName,
    required this.urgency,
    required this.timeConstraint,
    required this.accessibilityNeeds,
  });

  final String placeType; // hospital, office, school, other
  final String? placeName;
  final String urgency; // low, medium, high
  final String timeConstraint; // now, scheduled
  final List<String> accessibilityNeeds; // wheelchair, assistant, stretcher

  @override
  List<Object?> get props => [
    placeType,
    placeName,
    urgency,
    timeConstraint,
    accessibilityNeeds,
  ];
}

/// Intent to request recommendation
class RecommendationIntent extends VoiceIntent {
  const RecommendationIntent({required this.context});

  final String context; // transport, route, time

  @override
  List<Object?> get props => [context];
}

/// Intent to confirm action
class ConfirmIntent extends VoiceIntent {
  const ConfirmIntent();
}

/// Legacy: Simple booking intent (for backward compatibility)
class BookRideIntent extends VoiceIntent {
  const BookRideIntent(this.destinationLabel);

  final String destinationLabel;

  @override
  List<Object?> get props => [destinationLabel];
}

class CancelRideIntent extends VoiceIntent {
  const CancelRideIntent();
}

class RepeatIntent extends VoiceIntent {
  const RepeatIntent();
}

class UnknownIntent extends VoiceIntent {
  const UnknownIntent();
}
