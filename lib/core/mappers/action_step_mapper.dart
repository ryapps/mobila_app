import '../../data/datasources/remote/mobila_api_client.dart';
import '../../domain/entities/ui_action.dart';

/// Mapper that converts API ActionStep to UiAction
/// Flutter does not interpret - it just maps and renders
class ActionStepMapper {
  const ActionStepMapper();

  List<UiAction> mapSteps(List<ActionStep> steps, String planId) {
    return steps.map((step) => _mapStep(step, planId)).toList();
  }

  UiAction _mapStep(ActionStep step, String planId) {
    switch (step.type) {
      case 'SHOW_CONFIRMATION':
        return ShowConfirmationAction(
          planId: planId,
          destination: step.payload['destination'] as String? ?? '',
          destinationType: step.payload['destinationType'] as String? ?? '',
          vehicle: step.payload['vehicle'] as String? ?? '',
          eta: step.payload['eta'] as String? ?? '',
          urgency: step.payload['urgency'] as String? ?? '',
          accessibilityFeatures:
              (step.payload['accessibilityFeatures'] as List<dynamic>?)
                  ?.map((e) => e as String)
                  .toList() ??
              [],
        );

      case 'SHOW_RECOMMENDATION':
        final options =
            (step.payload['options'] as List<dynamic>?)?.map((e) {
              final map = e as Map<String, dynamic>;
              return RecommendationOption(
                id: map['id'] as String? ?? '',
                title: map['title'] as String? ?? '',
                description: map['description'] as String? ?? '',
                eta: map['eta'] as String?,
                price: map['price'] as String?,
              );
            }).toList() ??
            [];

        return ShowRecommendationAction(
          context: step.payload['context'] as String? ?? '',
          options: options,
        );

      case 'SHOW_ERROR':
        return ShowErrorAction(
          message: step.payload['message'] as String? ?? 'Terjadi kesalahan',
          recoverable: step.payload['recoverable'] as bool? ?? true,
          suggestedAction: step.payload['suggestedAction'] as String?,
        );

      case 'SHOW_SUCCESS':
        return ShowSuccessAction(
          message: step.payload['message'] as String? ?? 'Berhasil',
        );

      case 'NAVIGATE_TO':
        return NavigateToAction(
          screen: step.payload['screen'] as String? ?? 'home',
          params: step.payload['params'] as Map<String, dynamic>?,
        );

      case 'SPEAK_PROMPT':
        return SpeakPromptAction(
          text: step.payload['text'] as String? ?? '',
          language: step.payload['language'] as String? ?? 'id-ID',
        );

      default:
        return const UnknownAction();
    }
  }
}
