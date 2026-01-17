import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/voice/voice_intent.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/voice_prompt_card.dart';
import '../../domain/entities/destination.dart';
import '../bloc/ride/ride_bloc.dart';
import '../bloc/ride/ride_event.dart';
import '../bloc/ride/ride_state.dart';
import '../bloc/voice/voice_bloc.dart';
import '../bloc/voice/voice_event.dart';
import '../bloc/voice/voice_state.dart';
import 'tracking_page.dart';

class BookingPage extends StatefulWidget {
  const BookingPage({super.key, this.presetDestination});

  final Destination? presetDestination;

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  Destination? _selectedDestination;

  @override
  void initState() {
    super.initState();
    if (widget.presetDestination != null) {
      _selectedDestination = widget.presetDestination;
    }
  }

  void _startVoiceInput() {
    context.read<VoiceBloc>().add(const VoiceListeningStarted());
  }

  void _handleVoiceIntent(VoiceIntent intent, String? transcript) {
    if (intent is BookRideIntent) {
      final query = transcript ?? intent.destinationLabel;
      context.read<RideBloc>().add(RideVoiceInputSubmitted(query));
    } else if (intent is CancelRideIntent) {
      Navigator.pop(context);
    }
    context.read<VoiceBloc>().add(const VoiceIntentHandled());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pesan Perjalanan')),
      body: MultiBlocListener(
        listeners: [
          BlocListener<VoiceBloc, VoiceState>(
            listenWhen: (previous, current) => current.intent != null,
            listener: (context, state) {
              final intent = state.intent;
              if (intent != null) {
                _handleVoiceIntent(intent, state.transcript);
              }
            },
          ),
          BlocListener<RideBloc, RideState>(
            listener: (context, state) {
              if (state.status == RideFlowStatus.active && state.ride != null) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TrackingPage(rideId: state.ride!.id),
                  ),
                );
              }
            },
          ),
        ],
        child: BlocBuilder<RideBloc, RideState>(
          builder: (context, state) {
            _selectedDestination = state.destination ?? _selectedDestination;
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const VoicePromptCard(
                  text:
                      'Tekan mikrofon lalu sebutkan tujuan. Saya akan mengonfirmasi sebelum memesan.',
                ),
                const SizedBox(height: 16),
                BlocBuilder<VoiceBloc, VoiceState>(
                  builder: (context, voiceState) {
                    final isListening =
                        voiceState.status == VoiceStatus.listening;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PrimaryButton(
                          label: isListening
                              ? 'Mendengarkan...'
                              : 'Aktifkan Mikrofon',
                          icon: isListening ? Icons.hearing : Icons.mic,
                          onPressed: isListening ? null : _startVoiceInput,
                        ),
                        if (voiceState.transcript != null) ...[
                          const SizedBox(height: 12),
                          Text('Saya dengar: ${voiceState.transcript}'),
                        ],
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),
                if (_selectedDestination != null) ...[
                  Text(
                    'Konfirmasi tujuan',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _selectedDestination!.label,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _selectedDestination!.address,
                            style: const TextStyle(color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: 'Konfirmasi & Pesan',
                    icon: Icons.check_circle,
                    onPressed: () {
                      context.read<RideBloc>().add(
                        RideDestinationConfirmed(_selectedDestination!),
                      );
                    },
                  ),
                ],
                if (state.voicePrompt != null) ...[
                  const SizedBox(height: 20),
                  VoicePromptCard(text: state.voicePrompt!),
                ],
                if (state.status == RideFlowStatus.failure) ...[
                  const SizedBox(height: 16),
                  Text(
                    state.errorMessage ?? 'Terjadi kendala, coba ulangi.',
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
