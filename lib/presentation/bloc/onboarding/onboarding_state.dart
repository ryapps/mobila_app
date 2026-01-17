import 'package:equatable/equatable.dart';

import '../../../domain/entities/user_profile.dart';

enum OnboardingStatus { initial, loading, ready, completed, failure }

class OnboardingState extends Equatable {
  const OnboardingState({
    required this.status,
    this.profile,
    this.errorMessage,
  });

  final OnboardingStatus status;
  final UserProfile? profile;
  final String? errorMessage;

  bool get isCompleted =>
      status == OnboardingStatus.completed && profile != null;

  OnboardingState copyWith({
    OnboardingStatus? status,
    UserProfile? profile,
    String? errorMessage,
  }) {
    return OnboardingState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, profile, errorMessage];
}
