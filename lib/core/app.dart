import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/datasources/remote/mobila_api_client.dart';
import '../domain/repositories/mobila_repository.dart';
import '../presentation/bloc/interaction/interaction_bloc.dart';
import '../presentation/bloc/onboarding/onboarding_bloc.dart';
import '../presentation/bloc/onboarding/onboarding_event.dart';
import '../presentation/bloc/onboarding/onboarding_state.dart';
import '../presentation/bloc/ride/ride_bloc.dart';
import '../presentation/bloc/voice/voice_bloc.dart';
import '../presentation/pages/home_page.dart';
import '../presentation/pages/onboarding_page.dart';
import 'theme/app_theme.dart';
import 'voice/remote_intent_parser.dart';
import 'voice/voice_service.dart';

class MobilaApp extends StatelessWidget {
  const MobilaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) =>
              OnboardingBloc(context.read<MobilaRepository>())
                ..add(const OnboardingStarted()),
        ),
        BlocProvider(
          create: (context) => RideBloc(context.read<MobilaRepository>()),
        ),
        BlocProvider(
          create: (context) => InteractionBloc(
            voiceService: context.read<VoiceService>(),
            apiClient: context.read<MobilaApiClient>(),
          ),
        ),
        BlocProvider(
          create: (context) => VoiceBloc(
            voiceService: context.read<VoiceService>(),
            intentParser: RemoteIntentParser(),
          ),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Mobila',
        theme: AppTheme.light(),
        home: const _RootPage(),
      ),
    );
  }
}

class _RootPage extends StatelessWidget {
  const _RootPage();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OnboardingBloc, OnboardingState>(
      builder: (context, state) {
        if (state.status == OnboardingStatus.loading ||
            state.status == OnboardingStatus.initial) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (state.isCompleted) {
          return const HomePage();
        }

        return const OnboardingPage();
      },
    );
  }
}
