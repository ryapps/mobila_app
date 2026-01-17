import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/recommendation.dart';
import '../../domain/repositories/mobila_repository.dart';
import '../bloc/interaction/interaction_bloc.dart';
import '../bloc/interaction/interaction_state.dart';
import '../bloc/onboarding/onboarding_bloc.dart';
import '../bloc/onboarding/onboarding_state.dart';
import '../pages/booking_page.dart';
import '../widgets/interaction_handler.dart';
import '../widgets/recommendation_card.dart';
import '../widgets/voice_input_button.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<Recommendation> _loadRecommendations(
    BuildContext context,
    OnboardingState state,
  ) {
    return context.read<MobilaRepository>().getRecommendations(state.profile);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<InteractionBloc, InteractionState>(
      listener: (context, state) {
        // Handle UI actions from backend - delegate to helper
        InteractionHandler.handle(context, state);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Siap berangkat?',
                style: Theme.of(
                  context,
                ).textTheme.labelMedium?.copyWith(color: Colors.black54),
              ),
              const Text(
                'Selamat pagi, Alex',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const CircleAvatar(
                backgroundColor: Colors.black12,
                child: Icon(Icons.person, color: Colors.black87),
              ),
              onPressed: () {},
              tooltip: 'Aksesibilitas',
            ),
          ],
        ),
        body: BlocBuilder<OnboardingBloc, OnboardingState>(
          builder: (context, state) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              children: [
                Center(
                  child: Column(
                    children: [
                      const SizedBox(height: 12),
                      Text(
                        'Mau ke mana?',
                        style: Theme.of(context).textTheme.headlineSmall!
                            .copyWith(
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                      ),
                      const SizedBox(height: 16),
                      // New: VoiceInputButton - only sends events
                      const VoiceInputButton(size: 84),
                      const SizedBox(height: 8),
                      // New: Status indicator
                      const VoiceStatusIndicator(),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                FutureBuilder<Recommendation>(
                  future: _loadRecommendations(context, state),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final recommendation = snapshot.data!;
                    final destinations = recommendation.destinations;
                    return Column(
                      children: [
                        ...destinations.map(
                          (destination) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: RecommendationCard(
                              destination: destination,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => BookingPage(
                                      presetDestination: destination,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        Card(
                          child: ListTile(
                            leading: const Icon(Icons.directions_car),
                            title: Text(recommendation.vehicleSuggestion),
                            subtitle: Text(recommendation.vehicleNote),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            );
          },
        ),
        bottomNavigationBar: BottomNavigationBar(
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Trips'),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings),
              label: 'Settings',
            ),
          ],
          currentIndex: 0,
          onTap: (_) {},
        ),
      ),
    );
  }
}
