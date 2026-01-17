import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/destination.dart';
import '../../../domain/entities/ride.dart';
import '../../../domain/repositories/mobila_repository.dart';
import 'ride_event.dart';
import 'ride_state.dart';

class RideBloc extends Bloc<RideEvent, RideState> {
  RideBloc(this._repository)
    : super(const RideState(status: RideFlowStatus.idle)) {
    on<RideVoiceInputSubmitted>(_onVoiceInput);
    on<RideDestinationConfirmed>(_onDestinationConfirmed);
    on<RideTrackingStarted>(_onTrackingStarted);
    on<RideReset>(_onReset);
  }

  final MobilaRepository _repository;
  Timer? _timer;

  Future<void> _onVoiceInput(
    RideVoiceInputSubmitted event,
    Emitter<RideState> emit,
  ) async {
    final query = event.query.trim();
    if (query.isEmpty) {
      emit(
        state.copyWith(
          status: RideFlowStatus.failure,
          errorMessage: 'Tujuan belum terbaca, coba ulangi.',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: RideFlowStatus.confirming,
        destination: Destination(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          label: query,
          address: 'Tujuan dari suara',
        ),
        voicePrompt: 'Saya dengar tujuan $query. Silakan konfirmasi.',
      ),
    );
  }

  Future<void> _onDestinationConfirmed(
    RideDestinationConfirmed event,
    Emitter<RideState> emit,
  ) async {
    emit(state.copyWith(status: RideFlowStatus.searching));
    try {
      final ride = await _repository.createRide(event.destination);
      emit(
        state.copyWith(
          status: RideFlowStatus.active,
          ride: ride,
          destination: event.destination,
          voicePrompt: 'Driver ditemukan. Menuju lokasi Anda.',
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: RideFlowStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onTrackingStarted(
    RideTrackingStarted event,
    Emitter<RideState> emit,
  ) async {
    final currentRide = state.ride;
    if (currentRide == null) {
      return;
    }

    _timer?.cancel();
    var progress = currentRide.progress;
    var eta = currentRide.etaMinutes;
    var status = RideStatus.driverAssigned;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      progress += 0.12;
      eta = (eta - 1).clamp(1, 60);
      if (progress >= 1.0) {
        timer.cancel();
        emit(
          state.copyWith(
            status: RideFlowStatus.completed,
            ride: currentRide.copyWith(
              progress: 1.0,
              status: RideStatus.completed,
              etaMinutes: 0,
            ),
            voicePrompt: 'Perjalanan selesai. Semoga perjalananmu nyaman.',
          ),
        );
      } else {
        if (progress > 0.6) {
          status = RideStatus.inProgress;
        } else if (progress > 0.2) {
          status = RideStatus.arriving;
        }
        emit(
          state.copyWith(
            status: RideFlowStatus.active,
            ride: currentRide.copyWith(
              progress: progress,
              status: status,
              etaMinutes: eta,
            ),
            voicePrompt: _statusPrompt(status),
          ),
        );
      }
    });
  }

  void _onReset(RideReset event, Emitter<RideState> emit) {
    _timer?.cancel();
    emit(const RideState(status: RideFlowStatus.idle));
  }

  String _statusPrompt(RideStatus status) {
    switch (status) {
      case RideStatus.driverAssigned:
        return 'Driver sedang menuju lokasi Anda.';
      case RideStatus.arriving:
        return 'Driver hampir tiba, tetap di titik penjemputan.';
      case RideStatus.inProgress:
        return 'Perjalanan dimulai, saya akan memberi kabar.';
      case RideStatus.completed:
        return 'Perjalanan selesai.';
      default:
        return 'Memproses perjalanan.';
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
