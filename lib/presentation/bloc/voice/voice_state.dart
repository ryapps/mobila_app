import 'package:equatable/equatable.dart';

import '../../../core/voice/voice_intent.dart';

enum VoiceStatus { idle, listening, processing, success, failure }

class VoiceState extends Equatable {
  const VoiceState({
    required this.status,
    this.transcript,
    this.intent,
    this.prompt,
    this.errorMessage,
  });

  final VoiceStatus status;
  final String? transcript;
  final VoiceIntent? intent;
  final String? prompt;
  final String? errorMessage;

  VoiceState copyWith({
    VoiceStatus? status,
    String? transcript,
    VoiceIntent? intent,
    String? prompt,
    String? errorMessage,
  }) {
    return VoiceState(
      status: status ?? this.status,
      transcript: transcript ?? this.transcript,
      intent: intent,
      prompt: prompt ?? this.prompt,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, transcript, intent, prompt, errorMessage];
}
