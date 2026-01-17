import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:mobila_app/presentation/pages/tracking_page.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/ui_action.dart';
import '../bloc/interaction/interaction_bloc.dart';
import '../bloc/interaction/interaction_event.dart';
import '../bloc/interaction/interaction_state.dart';

/// Widget that listens to InteractionBloc and renders UI actions
/// This widget does NOT decide anything - it just renders what backend says
class InteractionRenderer extends StatefulWidget {
  const InteractionRenderer({super.key, required this.child});

  final Widget child;

  @override
  State<InteractionRenderer> createState() => _InteractionRendererState();
}

class _InteractionRendererState extends State<InteractionRenderer> {
  final FlutterTts _tts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  Future<void> _initTts() async {
    await _tts.setLanguage('id-ID');
    await _tts.setSpeechRate(0.5);
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<InteractionBloc, InteractionState>(
      listener: (context, state) {
        _processActions(context, state);
      },
      child: widget.child,
    );
  }

  void _processActions(BuildContext context, InteractionState state) {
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

  void _handleSpeak(BuildContext context, SpeakPromptAction action) async {
    await _tts.speak(action.text);
    _markHandled(context);
  }

  void _handleShowConfirmation(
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

  void _handleShowRecommendation(
    BuildContext context,
    ShowRecommendationAction action,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => _RecommendationSheet(
        action: action,
        onSelect: (option) {
          Navigator.pop(ctx);
          // Could send selection to backend
          _markHandled(context);
        },
      ),
    );
    _markHandled(context);
  }

  void _handleShowError(BuildContext context, ShowErrorAction action) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(action.message),
        backgroundColor: Colors.red,
        action: action.recoverable
            ? SnackBarAction(
                label: 'Coba Lagi',
                textColor: Colors.white,
                onPressed: () {
                  context.read<InteractionBloc>().add(
                    const VoiceInputStarted(),
                  );
                },
              )
            : null,
      ),
    );
    _markHandled(context);
  }

  void _handleShowSuccess(BuildContext context, ShowSuccessAction action) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(action.message),
        backgroundColor: AppTheme.success,
      ),
    );
    _markHandled(context);
  }

  void _handleNavigate(BuildContext context, NavigateToAction action) {
    switch (action.screen) {
      case 'home':
        Navigator.of(context).popUntil((route) => route.isFirst);
        break;
      case 'tracking':
        final rideId = action.params?['rideId'] as String? ?? '';
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => TrackingPage(rideId: rideId)));
        break;
      default:
        // Unknown screen - ignore
        break;
    }
    _markHandled(context);
  }

  void _markHandled(BuildContext context) {
    context.read<InteractionBloc>().add(const UiActionHandled());
  }
}

/// Confirmation bottom sheet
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
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Konfirmasi Perjalanan',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          _InfoRow(label: 'Tujuan', value: action.destination),
          _InfoRow(label: 'Kendaraan', value: action.vehicle),
          _InfoRow(label: 'Estimasi', value: action.eta),
          if (action.accessibilityFeatures.isNotEmpty)
            _InfoRow(
              label: 'Fasilitas',
              value: action.accessibilityFeatures.join(', '),
            ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onCancel,
                  child: const Text('Batalkan'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: onConfirm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.black,
                  ),
                  child: const Text('Ya, Pesan'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

/// Recommendation bottom sheet
class _RecommendationSheet extends StatelessWidget {
  const _RecommendationSheet({required this.action, required this.onSelect});

  final ShowRecommendationAction action;
  final void Function(RecommendationOption) onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rekomendasi',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ...action.options.map(
            (option) => ListTile(
              title: Text(option.title),
              subtitle: Text(option.description),
              trailing: option.eta != null ? Text(option.eta!) : null,
              onTap: () => onSelect(option),
            ),
          ),
        ],
      ),
    );
  }
}
