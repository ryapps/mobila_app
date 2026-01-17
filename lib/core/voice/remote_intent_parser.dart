import '../../data/datasources/remote/intent_api_client.dart';
import 'voice_intent.dart';

/// Intent parser that uses the backend API
class RemoteIntentParser {
  RemoteIntentParser({IntentApiClient? apiClient})
    : _apiClient = apiClient ?? IntentApiClient();

  final IntentApiClient _apiClient;

  /// Parse transcript using remote API
  Future<VoiceIntent> parse(String transcript) async {
    if (transcript.trim().isEmpty) {
      return const UnknownIntent();
    }

    try {
      final response = await _apiClient.parseIntent(transcript);
      return _mapResponseToIntent(response);
    } catch (e) {
      // Fallback to unknown intent on API error
      return const UnknownIntent();
    }
  }

  VoiceIntent _mapResponseToIntent(IntentResponse response) {
    switch (response.intent) {
      case 'GO_TO_PLACE':
        return GoToPlaceIntent(
          placeType: response.placeType ?? 'other',
          placeName: response.placeName,
          urgency: response.urgency ?? 'medium',
          timeConstraint: response.timeConstraint ?? 'now',
          accessibilityNeeds: response.accessibilityNeeds ?? [],
        );

      case 'REQUEST_RECOMMENDATION':
        return RecommendationIntent(context: response.context ?? 'transport');

      case 'CONFIRM_ACTION':
        return const ConfirmIntent();

      case 'CANCEL_ACTION':
        return const CancelRideIntent();

      default:
        return const UnknownIntent();
    }
  }

  void dispose() {
    _apiClient.dispose();
  }
}
