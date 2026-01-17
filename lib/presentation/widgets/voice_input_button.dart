import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../bloc/interaction/interaction_bloc.dart';
import '../bloc/interaction/interaction_event.dart';
import '../bloc/interaction/interaction_state.dart';

/// Voice input button that sends events to InteractionBloc
/// This widget does NOT decide anything - it just sends events
class VoiceInputButton extends StatelessWidget {
  const VoiceInputButton({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InteractionBloc, InteractionState>(
      builder: (context, state) {
        final isListening = state.status == InteractionStatus.listening;
        final isProcessing = state.status == InteractionStatus.processing;

        return GestureDetector(
          onTap: isProcessing
              ? null
              : () {
                  context.read<InteractionBloc>().add(
                    const VoiceInputStarted(),
                  );
                },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: isListening ? Colors.red : AppTheme.primary,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: (isListening ? Colors.red : AppTheme.primary)
                      .withOpacity(0.3),
                  blurRadius: isListening ? 20 : 8,
                  spreadRadius: isListening ? 4 : 2,
                ),
              ],
            ),
            child: Center(
              child: isProcessing
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.black54,
                      ),
                    )
                  : Icon(
                      isListening ? Icons.mic : Icons.mic_none,
                      size: size * 0.4,
                      color: Colors.black87,
                    ),
            ),
          ),
        );
      },
    );
  }
}

/// Status indicator for voice interaction
class VoiceStatusIndicator extends StatelessWidget {
  const VoiceStatusIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InteractionBloc, InteractionState>(
      builder: (context, state) {
        String text;
        switch (state.status) {
          case InteractionStatus.idle:
            text = 'Tekan mikrofon untuk berbicara';
            break;
          case InteractionStatus.listening:
            text = 'Mendengarkan...';
            break;
          case InteractionStatus.processing:
            text = 'Memproses...';
            break;
          case InteractionStatus.awaitingAction:
            text = state.transcript ?? 'Menunggu konfirmasi...';
            break;
          case InteractionStatus.failure:
            text = state.errorMessage ?? 'Terjadi kesalahan';
            break;
        }

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Text(
            text,
            key: ValueKey(text),
            style: TextStyle(
              fontSize: 14,
              color: state.status == InteractionStatus.failure
                  ? Colors.red
                  : Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        );
      },
    );
  }
}
