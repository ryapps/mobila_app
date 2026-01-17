import 'package:equatable/equatable.dart';

abstract class VoiceEvent extends Equatable {
  const VoiceEvent();

  @override
  List<Object?> get props => [];
}

class VoiceListeningStarted extends VoiceEvent {
  const VoiceListeningStarted();
}

class VoiceResultReceived extends VoiceEvent {
  const VoiceResultReceived(this.transcript);

  final String transcript;

  @override
  List<Object?> get props => [transcript];
}

class VoiceListeningStopped extends VoiceEvent {
  const VoiceListeningStopped();
}

class VoiceFailed extends VoiceEvent {
  const VoiceFailed(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class VoiceIntentHandled extends VoiceEvent {
  const VoiceIntentHandled();
}
