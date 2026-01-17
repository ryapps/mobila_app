import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/mappers/action_step_mapper.dart';
import '../../../core/voice/voice_service.dart';
import '../../../data/datasources/remote/mobila_api_client.dart';
import '../../../domain/entities/ui_action.dart';
import 'interaction_event.dart';
import 'interaction_state.dart';

/// InteractionBloc - The bridge between Flutter and Backend AI
///
/// KEY PRINCIPLE: Flutter does NOT think. It only:
/// 1. Sends events (voice input, confirmation)
/// 2. Renders UI actions from backend
///
/// All decisions happen on the backend.
class InteractionBloc extends Bloc<InteractionEvent, InteractionState> {
  InteractionBloc({
    required VoiceService voiceService,
    required MobilaApiClient apiClient,
    String? userId,
  }) : _voiceService = voiceService,
       _apiClient = apiClient,
       _userId = userId ?? 'default-user',
       _mapper = const ActionStepMapper(),
       super(const InteractionState(status: InteractionStatus.idle)) {
    on<VoiceInputStarted>(_onVoiceInputStarted);
    on<VoiceTranscriptReceived>(_onVoiceTranscriptReceived);
    on<VoiceInputFailed>(_onVoiceInputFailed);
    on<ActionPlanConfirmed>(_onActionPlanConfirmed);
    on<ActionPlanCancelled>(_onActionPlanCancelled);
    on<InteractionReset>(_onReset);
    on<UiActionHandled>(_onUiActionHandled);
  }

  final VoiceService _voiceService;
  final MobilaApiClient _apiClient;
  final String _userId;
  final ActionStepMapper _mapper;

  /// 1. Start listening for voice
  Future<void> _onVoiceInputStarted(
    VoiceInputStarted event,
    Emitter<InteractionState> emit,
  ) async {
    emit(
      state.copyWith(status: InteractionStatus.listening, pendingActions: []),
    );

    await _voiceService.init();
    final hasPermission = await _voiceService.requestMicPermission();

    if (!hasPermission) {
      emit(
        state.copyWith(
          status: InteractionStatus.failure,
          errorMessage: 'Izin mikrofon diperlukan',
        ),
      );
      return;
    }

    final started = await _voiceService.startListening(
      onResult: (transcript) {
        add(VoiceTranscriptReceived(transcript));
      },
      onError: (error) {
        add(VoiceInputFailed(error));
      },
    );

    if (!started) {
      emit(
        state.copyWith(
          status: InteractionStatus.failure,
          errorMessage: 'Gagal memulai pengenalan suara',
        ),
      );
    }
  }

  /// 2. Process voice transcript through backend pipeline
  Future<void> _onVoiceTranscriptReceived(
    VoiceTranscriptReceived event,
    Emitter<InteractionState> emit,
  ) async {
    await _voiceService.stopListening();

    if (event.transcript.trim().isEmpty) {
      emit(state.copyWith(status: InteractionStatus.idle, pendingActions: []));
      return;
    }

    emit(
      state.copyWith(
        status: InteractionStatus.processing,
        transcript: event.transcript,
      ),
    );

    try {
      // Step 1: Parse intent (backend decides meaning)
      final intentResponse = await _apiClient.parseIntent(event.transcript);

      // Step 2: Get action plan (backend decides what to do)
      final actionPlan = await _apiClient.decide(
        userId: _userId,
        intent: intentResponse.intent,
        payload: intentResponse.toPayload(),
      );

      // Step 3: Map to UI actions (Flutter just renders)
      final uiActions = _mapper.mapSteps(actionPlan.steps, actionPlan.planId);

      emit(
        state.copyWith(
          status: InteractionStatus.awaitingAction,
          currentPlanId: actionPlan.planId,
          pendingActions: uiActions,
        ),
      );
    } catch (e) {
      print(e);
      emit(
        state.copyWith(
          status: InteractionStatus.failure,
          errorMessage: 'Gagal memproses: ${e.toString()}',
          pendingActions: [
            ShowErrorAction(
              message: 'Gagal terhubung ke server. Coba lagi.',
              recoverable: true,
            ),
          ],
        ),
      );
    }
  }

  /// 3. Handle voice input failure
  Future<void> _onVoiceInputFailed(
    VoiceInputFailed event,
    Emitter<InteractionState> emit,
  ) async {
    await _voiceService.stopListening();

    emit(
      state.copyWith(
        status: InteractionStatus.failure,
        errorMessage: event.error,
      ),
    );
  }

  /// 4. User confirmed action plan
  Future<void> _onActionPlanConfirmed(
    ActionPlanConfirmed event,
    Emitter<InteractionState> emit,
  ) async {
    emit(state.copyWith(status: InteractionStatus.processing));

    try {
      // Backend handles confirmation
      final resultPlan = await _apiClient.confirm(
        planId: event.planId,
        confirmed: true,
      );

      final uiActions = _mapper.mapSteps(resultPlan.steps, resultPlan.planId);

      emit(
        state.copyWith(
          status: InteractionStatus.awaitingAction,
          currentPlanId: resultPlan.planId,
          pendingActions: uiActions,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: InteractionStatus.failure,
          errorMessage: 'Gagal mengkonfirmasi: ${e.toString()}',
        ),
      );
    }
  }

  /// 5. User cancelled action plan
  Future<void> _onActionPlanCancelled(
    ActionPlanCancelled event,
    Emitter<InteractionState> emit,
  ) async {
    emit(state.copyWith(status: InteractionStatus.processing));

    try {
      // Backend handles cancellation
      final resultPlan = await _apiClient.confirm(
        planId: event.planId,
        confirmed: false,
      );

      final uiActions = _mapper.mapSteps(resultPlan.steps, resultPlan.planId);

      emit(
        state.copyWith(
          status: InteractionStatus.awaitingAction,
          currentPlanId: resultPlan.planId,
          pendingActions: uiActions,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: InteractionStatus.idle, pendingActions: []));
    }
  }

  /// 6. UI action has been handled, move to next
  void _onUiActionHandled(
    UiActionHandled event,
    Emitter<InteractionState> emit,
  ) {
    if (state.pendingActions.isEmpty) {
      emit(state.copyWith(status: InteractionStatus.idle, pendingActions: []));
      return;
    }

    final remaining = state.pendingActions.skip(1).toList();

    if (remaining.isEmpty) {
      emit(state.copyWith(status: InteractionStatus.idle, pendingActions: []));
    } else {
      emit(state.copyWith(pendingActions: remaining));
    }
  }

  /// 7. Reset to idle
  void _onReset(InteractionReset event, Emitter<InteractionState> emit) {
    emit(const InteractionState(status: InteractionStatus.idle));
  }

  @override
  Future<void> close() {
    _apiClient.dispose();
    return super.close();
  }
}
