import 'package:equatable/equatable.dart';

import '../../../domain/entities/ui_action.dart';

enum InteractionStatus { idle, listening, processing, awaitingAction, failure }

class InteractionState extends Equatable {
  const InteractionState({
    required this.status,
    this.transcript,
    this.currentPlanId,
    this.pendingActions = const [],
    this.errorMessage,
  });

  final InteractionStatus status;
  final String? transcript;
  final String? currentPlanId;
  final List<UiAction> pendingActions;
  final String? errorMessage;

  /// Get next action to process
  UiAction? get nextAction =>
      pendingActions.isNotEmpty ? pendingActions.first : null;

  /// Check if awaiting confirmation
  bool get isAwaitingConfirmation =>
      status == InteractionStatus.awaitingAction &&
      pendingActions.any((a) => a is ShowConfirmationAction);

  InteractionState copyWith({
    InteractionStatus? status,
    String? transcript,
    String? currentPlanId,
    List<UiAction>? pendingActions,
    String? errorMessage,
  }) {
    return InteractionState(
      status: status ?? this.status,
      transcript: transcript ?? this.transcript,
      currentPlanId: currentPlanId ?? this.currentPlanId,
      pendingActions: pendingActions ?? this.pendingActions,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    transcript,
    currentPlanId,
    pendingActions,
    errorMessage,
  ];
}
