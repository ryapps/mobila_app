import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../domain/entities/ui_action.dart';
import '../bloc/interaction/interaction_bloc.dart';
import '../bloc/interaction/interaction_event.dart';
import '../bloc/interaction/interaction_state.dart';
import '../pages/tracking_page.dart';

/// Stateless handler for UI actions from backend
/// This class does NOT decide anything - it just executes what backend says
class InteractionHandler {
  static final FlutterTts _tts = FlutterTts();
  static bool _ttsInitialized = false;

  static Future<void> _ensureTts() async {
    if (!_ttsInitialized) {
      await _tts.setLanguage('id-ID');
      await _tts.setSpeechRate(0.5);
      _ttsInitialized = true;
    }
  }

  /// Handle UI action from state
  static void handle(BuildContext context, InteractionState state) {
    final action = state.nextAction;
    if (action == null) return;

    // Process action based on type
    switch (action) {
      case SpeakPromptAction():
        _handleSpeak(context, action);
        break;
      case ShowConfirmationAction():
        _handleShowConfirmation(context, action);
        break;
      case ShowRecommendationAction():
        _handleShowRecommendation(context, action);
        break;
      case ShowErrorAction():
        _handleShowError(context, action);
        break;
      case ShowSuccessAction():
        _handleShowSuccess(context, action);
        break;
      case NavigateToAction():
        _handleNavigate(context, action);
        break;
      case UnknownAction():
        _markHandled(context);
        break;
    }
  }

  static void _handleSpeak(
    BuildContext context,
    SpeakPromptAction action,
  ) async {
    await _ensureTts();
    await _tts.speak(action.text);
    _markHandled(context);
  }

  static void _handleShowConfirmation(
    BuildContext context,
    ShowConfirmationAction action,
  ) {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      builder: (ctx) => _ConfirmationSheet(
        action: action,
        onConfirm: () {
          Navigator.pop(ctx);
          context.read<InteractionBloc>().add(
            ActionPlanConfirmed(action.planId),
          );
        },
        onCancel: () {
          Navigator.pop(ctx);
          context.read<InteractionBloc>().add(
            ActionPlanCancelled(action.planId),
          );
        },
      ),
    );
    _markHandled(context);
  }

  static void _handleShowRecommendation(
    BuildContext context,
    ShowRecommendationAction action,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => _RecommendationSheet(action: action),
    );
    _markHandled(context);
  }

  static void _handleShowError(BuildContext context, ShowErrorAction action) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(action.message), backgroundColor: Colors.red),
    );
    _markHandled(context);
  }

  static void _handleShowSuccess(
    BuildContext context,
    ShowSuccessAction action,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(action.message), backgroundColor: Colors.green),
    );
    _markHandled(context);
  }

  static void _handleNavigate(BuildContext context, NavigateToAction action) {
    // Map screen to page
    switch (action.screen) {
      case 'tracking':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                TrackingPage(rideId: action.params?['rideId'] ?? ''),
          ),
        );
        break;
      case 'booking':
        // Navigate to booking if needed
        break;
      default:
        debugPrint('Unknown screen: ${action.screen}');
    }
    _markHandled(context);
  }

  static void _markHandled(BuildContext context) {
    context.read<InteractionBloc>().add(const UiActionHandled());
  }
}

/// Confirmation sheet widget
class _ConfirmationSheet extends StatelessWidget {
  const _ConfirmationSheet({
    required this.action,
    required this.onConfirm,
    required this.onCancel,
  });

  final ShowConfirmationAction action;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.directions_car, size: 48, color: Colors.blue),
          const SizedBox(height: 16),
          Text(
            'Konfirmasi Perjalanan',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          if (action.destination.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Tujuan: ${action.destination}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onCancel,
                  child: const Text('Batal'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: FilledButton(
                  onPressed: onConfirm,
                  child: const Text('Ya, Pesan'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Recommendation sheet widget
class _RecommendationSheet extends StatelessWidget {
  const _RecommendationSheet({required this.action});

  final ShowRecommendationAction action;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.lightbulb, size: 48, color: Colors.amber),
          const SizedBox(height: 16),
          Text(
            action.context,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          ...action.options.map(
            (option) => ListTile(
              leading: const Icon(Icons.place),
              title: Text(option.title),
              onTap: () {
                Navigator.pop(context);
              },
            ),
          ),
        ],
      ),
    );
  }
}
