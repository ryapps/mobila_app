import 'package:equatable/equatable.dart';

/// UI State that Flutter renders
/// Flutter does NOT decide what to show - backend tells it via ActionStep
abstract class UiAction extends Equatable {
  const UiAction();

  @override
  List<Object?> get props => [];
}

/// Show confirmation dialog
class ShowConfirmationAction extends UiAction {
  const ShowConfirmationAction({
    required this.planId,
    required this.destination,
    required this.destinationType,
    required this.vehicle,
    required this.eta,
    required this.urgency,
    required this.accessibilityFeatures,
  });

  final String planId;
  final String destination;
  final String destinationType;
  final String vehicle;
  final String eta;
  final String urgency;
  final List<String> accessibilityFeatures;

  @override
  List<Object?> get props => [
    planId,
    destination,
    destinationType,
    vehicle,
    eta,
    urgency,
    accessibilityFeatures,
  ];
}

/// Show recommendation list
class ShowRecommendationAction extends UiAction {
  const ShowRecommendationAction({
    required this.context,
    required this.options,
  });

  final String context;
  final List<RecommendationOption> options;

  @override
  List<Object?> get props => [context, options];
}

class RecommendationOption extends Equatable {
  const RecommendationOption({
    required this.id,
    required this.title,
    required this.description,
    this.eta,
    this.price,
  });

  final String id;
  final String title;
  final String description;
  final String? eta;
  final String? price;

  @override
  List<Object?> get props => [id, title, description, eta, price];
}

/// Show error message
class ShowErrorAction extends UiAction {
  const ShowErrorAction({
    required this.message,
    required this.recoverable,
    this.suggestedAction,
  });

  final String message;
  final bool recoverable;
  final String? suggestedAction;

  @override
  List<Object?> get props => [message, recoverable, suggestedAction];
}

/// Show success message
class ShowSuccessAction extends UiAction {
  const ShowSuccessAction({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Navigate to a screen
class NavigateToAction extends UiAction {
  const NavigateToAction({required this.screen, this.params});

  final String screen;
  final Map<String, dynamic>? params;

  @override
  List<Object?> get props => [screen, params];
}

/// Speak via TTS
class SpeakPromptAction extends UiAction {
  const SpeakPromptAction({required this.text, required this.language});

  final String text;
  final String language;

  @override
  List<Object?> get props => [text, language];
}

/// Unknown action - ignore
class UnknownAction extends UiAction {
  const UnknownAction();
}
