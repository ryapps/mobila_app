import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/voice/remote_intent_parser.dart';
import '../../../core/voice/voice_intent.dart';
import '../../../core/voice/voice_service.dart';
import 'voice_event.dart';
import 'voice_state.dart';

class VoiceBloc extends Bloc<VoiceEvent, VoiceState> {
  VoiceBloc({
    required VoiceService voiceService,
    required RemoteIntentParser intentParser,
  }) : _voiceService = voiceService,
       _intentParser = intentParser,
       super(const VoiceState(status: VoiceStatus.idle)) {
    on<VoiceListeningStarted>(_onListeningStarted);
    on<VoiceResultReceived>(_onResultReceived);
    on<VoiceListeningStopped>(_onListeningStopped);
    on<VoiceFailed>(_onFailed);
    on<VoiceIntentHandled>(_onIntentHandled);
  }

  final VoiceService _voiceService;
  final RemoteIntentParser _intentParser;

  Future<void> _onListeningStarted(
    VoiceListeningStarted event,
    Emitter<VoiceState> emit,
  ) async {
    emit(state.copyWith(status: VoiceStatus.listening, intent: null));
    final started = await _voiceService.startListening(
      onResult: (result) => add(VoiceResultReceived(result)),
      onError: (error) => add(VoiceFailed(error)),
    );

    if (!started) {
      emit(
        state.copyWith(
          status: VoiceStatus.failure,
          errorMessage: 'Tidak bisa mulai mendengarkan.',
        ),
      );
    }
  }

  Future<void> _onResultReceived(
    VoiceResultReceived event,
    Emitter<VoiceState> emit,
  ) async {
    emit(
      state.copyWith(
        status: VoiceStatus.processing,
        transcript: event.transcript,
      ),
    );

    // Use remote API for intent parsing
    final intent = await _intentParser.parse(event.transcript);
    final prompt = _buildPromptForIntent(intent);

    await _voiceService.speak(prompt);

    emit(
      state.copyWith(
        status: VoiceStatus.success,
        intent: intent,
        prompt: prompt,
      ),
    );
  }

  String _buildPromptForIntent(VoiceIntent intent) {
    if (intent is GoToPlaceIntent) {
      final place = intent.placeName ?? _placeTypeLabel(intent.placeType);
      final urgencyText = intent.urgency == 'high' ? ' dengan segera' : '';
      return 'Saya dengar tujuan $place$urgencyText. Silakan konfirmasi.';
    } else if (intent is RecommendationIntent) {
      return 'Anda meminta rekomendasi ${_contextLabel(intent.context)}. Saya akan carikan untuk Anda.';
    } else if (intent is ConfirmIntent) {
      return 'Baik, saya proses pesanan Anda.';
    } else if (intent is CancelRideIntent) {
      return 'Baik, saya batalkan.';
    } else if (intent is BookRideIntent) {
      return 'Saya dengar tujuan ${intent.destinationLabel}. Silakan konfirmasi.';
    } else if (intent is RepeatIntent) {
      return 'Silakan ulangi tujuan kamu.';
    }
    return 'Saya belum menangkap tujuan. Ulangi dengan jelas.';
  }

  String _placeTypeLabel(String placeType) {
    switch (placeType) {
      case 'hospital':
        return 'rumah sakit';
      case 'office':
        return 'kantor';
      case 'school':
        return 'sekolah';
      default:
        return 'lokasi';
    }
  }

  String _contextLabel(String context) {
    switch (context) {
      case 'transport':
        return 'transportasi';
      case 'route':
        return 'rute';
      case 'time':
        return 'waktu';
      default:
        return 'layanan';
    }
  }

  Future<void> _onListeningStopped(
    VoiceListeningStopped event,
    Emitter<VoiceState> emit,
  ) async {
    await _voiceService.stopListening();
    emit(state.copyWith(status: VoiceStatus.idle));
  }

  void _onFailed(VoiceFailed event, Emitter<VoiceState> emit) {
    emit(
      state.copyWith(status: VoiceStatus.failure, errorMessage: event.message),
    );
  }

  void _onIntentHandled(VoiceIntentHandled event, Emitter<VoiceState> emit) {
    emit(state.copyWith(intent: null));
  }
}
