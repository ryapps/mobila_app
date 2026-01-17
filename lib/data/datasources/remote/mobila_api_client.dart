import 'dart:convert';

import 'package:http/http.dart' as http;

/// Mobila API Client
/// Flutter only sends events and receives UI instructions.
/// All decisions are made by the backend.
class MobilaApiClient {
  MobilaApiClient({String? baseUrl, http.Client? client})
    : _baseUrl = baseUrl ?? 'http://10.0.2.2:8000',
      _client = client ?? http.Client();

  final String _baseUrl;
  final http.Client _client;

  /// POST /api/voice - Send voice/text transcript
  Future<VoiceResponse> sendVoice(String text) async {
    final response = await _client.post(
      Uri.parse('$_baseUrl/api/voice'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'text': text}),
    );

    if (response.statusCode != 200) {
      throw ApiException('Voice API error: ${response.body}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return VoiceResponse.fromJson(json);
  }

  /// POST /api/intent - Parse transcript into intent
  Future<IntentResponse> parseIntent(String text) async {
    final response = await _client.post(
      Uri.parse('$_baseUrl/api/intent'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'text': text}),
    );

    if (response.statusCode != 200) {
      throw ApiException('Intent API error: ${response.body}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return IntentResponse.fromJson(json);
  }

  /// POST /api/decide - Get action plan for intent
  Future<ActionPlanResponse> decide({
    required String userId,
    required String intent,
    required Map<String, dynamic> payload,
  }) async {
    final response = await _client.post(
      Uri.parse('$_baseUrl/api/decide'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'userId': userId,
        'intent': intent,
        'payload': payload,
      }),
    );

    if (response.statusCode != 200) {
      throw ApiException('Decide API error: ${response.body}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return ActionPlanResponse.fromJson(json);
  }

  /// POST /api/confirm - Confirm or cancel action plan
  Future<ActionPlanResponse> confirm({
    required String planId,
    required bool confirmed,
  }) async {
    final response = await _client.post(
      Uri.parse('$_baseUrl/api/confirm'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'planId': planId, 'confirmed': confirmed}),
    );

    if (response.statusCode != 200) {
      throw ApiException('Confirm API error: ${response.body}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return ActionPlanResponse.fromJson(json);
  }

  /// GET /health
  Future<bool> isHealthy() async {
    try {
      final response = await _client.get(Uri.parse('$_baseUrl/health'));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  void dispose() {
    _client.close();
  }
}

class ApiException implements Exception {
  ApiException(this.message);
  final String message;

  @override
  String toString() => 'ApiException: $message';
}

// ============ Response Models ============

class VoiceResponse {
  const VoiceResponse({required this.transcript});

  factory VoiceResponse.fromJson(Map<String, dynamic> json) {
    return VoiceResponse(transcript: json['transcript'] as String? ?? '');
  }

  final String transcript;
}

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
      intent: json['intent'] as String? ?? 'UNKNOWN',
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
  final String? context;

  /// Convert to payload map for /api/decide
  Map<String, dynamic> toPayload() {
    return {
      if (placeType != null) 'place_type': placeType,
      if (placeName != null) 'place_name': placeName,
      if (urgency != null) 'urgency': urgency,
      if (timeConstraint != null) 'time_constraint': timeConstraint,
      if (accessibilityNeeds != null) 'accessibility_needs': accessibilityNeeds,
      if (context != null) 'context': context,
    };
  }
}

class ActionPlanResponse {
  const ActionPlanResponse({
    required this.planId,
    required this.requiresConfirmation,
    required this.steps,
  });

  factory ActionPlanResponse.fromJson(Map<String, dynamic> json) {
    return ActionPlanResponse(
      planId: json['planId'] as String? ?? '',
      requiresConfirmation: json['requiresConfirmation'] as bool? ?? false,
      steps:
          (json['steps'] as List<dynamic>?)
              ?.map((e) => ActionStep.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  final String planId;
  final bool requiresConfirmation;
  final List<ActionStep> steps;
}

class ActionStep {
  const ActionStep({required this.type, required this.payload});

  factory ActionStep.fromJson(Map<String, dynamic> json) {
    return ActionStep(
      type: json['type'] as String? ?? '',
      payload: json['payload'] as Map<String, dynamic>? ?? {},
    );
  }

  final String type;
  final Map<String, dynamic> payload;
}
