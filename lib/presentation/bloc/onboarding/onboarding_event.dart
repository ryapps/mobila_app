import 'package:equatable/equatable.dart';

import '../../../domain/entities/user_profile.dart';

abstract class OnboardingEvent extends Equatable {
  const OnboardingEvent();

  @override
  List<Object?> get props => [];
}

class OnboardingStarted extends OnboardingEvent {
  const OnboardingStarted();
}

class OnboardingSubmitted extends OnboardingEvent {
  const OnboardingSubmitted(this.profile);

  final UserProfile profile;

  @override
  List<Object?> get props => [profile];
}
