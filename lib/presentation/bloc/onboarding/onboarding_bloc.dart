import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/repositories/mobila_repository.dart';
import 'onboarding_event.dart';
import 'onboarding_state.dart';

class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  OnboardingBloc(this._repository)
    : super(const OnboardingState(status: OnboardingStatus.initial)) {
    on<OnboardingStarted>(_onStarted);
    on<OnboardingSubmitted>(_onSubmitted);
  }

  final MobilaRepository _repository;

  Future<void> _onStarted(
    OnboardingStarted event,
    Emitter<OnboardingState> emit,
  ) async {
    emit(state.copyWith(status: OnboardingStatus.loading));
    try {
      final profile = await _repository.getProfile();
      if (profile == null) {
        emit(state.copyWith(status: OnboardingStatus.ready));
      } else {
        emit(
          state.copyWith(status: OnboardingStatus.completed, profile: profile),
        );
      }
    } catch (error) {
      emit(
        state.copyWith(
          status: OnboardingStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onSubmitted(
    OnboardingSubmitted event,
    Emitter<OnboardingState> emit,
  ) async {
    emit(state.copyWith(status: OnboardingStatus.loading));
    try {
      await _repository.saveProfile(event.profile);
      emit(
        state.copyWith(
          status: OnboardingStatus.completed,
          profile: event.profile,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: OnboardingStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }
}
