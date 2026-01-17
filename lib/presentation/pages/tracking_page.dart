import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/widgets/primary_button.dart';
import '../../core/widgets/voice_prompt_card.dart';
import '../bloc/ride/ride_bloc.dart';
import '../bloc/ride/ride_event.dart';
import '../bloc/ride/ride_state.dart';
import 'trip_complete_page.dart';

class TrackingPage extends StatefulWidget {
  const TrackingPage({super.key, required this.rideId});

  final String rideId;

  @override
  State<TrackingPage> createState() => _TrackingPageState();
}

class _TrackingPageState extends State<TrackingPage> {
  @override
  void initState() {
    super.initState();
    context.read<RideBloc>().add(const RideTrackingStarted());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Status Perjalanan')),
      body: BlocConsumer<RideBloc, RideState>(
        listener: (context, state) {
          if (state.status == RideFlowStatus.completed) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const TripCompletePage()),
            );
          }
        },
        builder: (context, state) {
          final ride = state.ride;
          if (ride == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Center(
                  child: Icon(Icons.map, size: 48, color: Colors.black38),
                ),
              ),
              const SizedBox(height: 16),
              if (state.voicePrompt != null)
                VoicePromptCard(text: state.voicePrompt!),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Driver: ${ride.driverName}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Text('${ride.vehicleName} • ${ride.plateNumber}'),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(value: ride.progress),
                      const SizedBox(height: 8),
                      Text('Estimasi tiba: ${ride.etaMinutes} menit'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'Bagikan Status Perjalanan',
                icon: Icons.share,
                onPressed: () {},
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.warning_amber),
                label: const Text('Bantuan Cepat'),
              ),
            ],
          );
        },
      ),
    );
  }
}
