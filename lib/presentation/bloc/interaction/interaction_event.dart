import 'package:equatable/equatable.dart';

abstract class InteractionEvent extends Equatable {
  const InteractionEvent();

  @override
  List<Object?> get props => [];
}

/// User started voice input
class VoiceInputStarted extends InteractionEvent {
  const VoiceInputStarted();
}

/// Voice transcript received (from speech-to-text)
class VoiceTranscriptReceived extends InteractionEvent {
  const VoiceTranscriptReceived(this.transcript);

  final String transcript;

  @override
  List<Object?> get props => [transcript];
}

/// Voice input failed
class VoiceInputFailed extends InteractionEvent {
  const VoiceInputFailed(this.error);

  final String error;

  @override
  List<Object?> get props => [error];
}

/// User confirmed action plan
class ActionPlanConfirmed extends InteractionEvent {
  const ActionPlanConfirmed(this.planId);

  final String planId;

  @override
  List<Object?> get props => [planId];
}

/// User cancelled action plan
class ActionPlanCancelled extends InteractionEvent {
  const ActionPlanCancelled(this.planId);

  final String planId;

  @override
  List<Object?> get props => [planId];
}

/// Reset to idle state
class InteractionReset extends InteractionEvent {
  const InteractionReset();
}

/// UI action has been rendered/handled
class UiActionHandled extends InteractionEvent {
  const UiActionHandled();
}
