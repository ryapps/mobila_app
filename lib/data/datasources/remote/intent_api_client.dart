import 'dart:convert';

import 'package:http/http.dart' as http;

/// API client for the Intent Interpreter backend
class IntentApiClient {
  IntentApiClient({String? baseUrl, http.Client? client})
    : _baseUrl =
          baseUrl ?? 'http://10.0.2.2:8000', // Android emulator localhost
      _client = client ?? http.Client();

  final String _baseUrl;
  final http.Client _client;

  /// Parse user text into structured intent
  Future<IntentResponse> parseIntent(String text) async {
    final uri = Uri.parse('$_baseUrl/parse');

    try {
      final response = await _client
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'text': text}),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return IntentResponse.fromJson(json);
      } else {
        throw IntentApiException(
          'Failed to parse intent: ${response.statusCode}',
        );
      }
    } catch (e) {
      if (e is IntentApiException) rethrow;
      throw IntentApiException('Network error: $e');
    }
  }

  /// Health check
  Future<bool> isHealthy() async {
    try {
      final response = await _client
          .get(Uri.parse('$_baseUrl/health'))
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  void dispose() {
    _client.close();
  }
}

class IntentApiException implements Exception {
  IntentApiException(this.message);
  final String message;

  @override
  String toString() => 'IntentApiException: $message';
}

/// Response from the Intent API
class IntentResponse {
  const IntentResponse({
    required this.intent,
    this.placeType,
    this.placeName,
    this.urgency,
    this.timeConstraint,
    this.accessibilityNeeds,
    this.context,
  });

  factory IntentResponse.fromJson(Map<String, dynamic> json) {
    return IntentResponse(
      intent: json['intent'] as String,
      placeType: json['place_type'] as String?,
      placeName: json['place_name'] as String?,
      urgency: json['urgency'] as String?,
      timeConstraint: json['time_constraint'] as String?,
      accessibilityNeeds: (json['accessibility_needs'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      context: json['context'] as String?,
    );
  }

  final String intent;
  final String? placeType;
  final String? placeName;
  final String? urgency;
  final String? timeConstraint;
  final List<String>? accessibilityNeeds;
  final String? context; // For REQUEST_RECOMMENDATION

  bool get isGoToPlace => intent == 'GO_TO_PLACE';
  bool get isRecommendation => intent == 'REQUEST_RECOMMENDATION';
  bool get isConfirm => intent == 'CONFIRM_ACTION';
  bool get isCancel => intent == 'CANCEL_ACTION';

  @override
  String toString() =>
      'IntentResponse(intent: $intent, placeType: $placeType, '
      'placeName: $placeName, urgency: $urgency)';
}
