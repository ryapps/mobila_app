import 'package:equatable/equatable.dart';

import 'destination.dart';

enum RideStatus {
  idle,
  confirming,
  searching,
  driverAssigned,
  arriving,
  inProgress,
  completed,
  cancelled,
}

class Ride extends Equatable {
  const Ride({
    required this.id,
    required this.destination,
    required this.status,
    required this.etaMinutes,
    required this.driverName,
    required this.vehicleName,
    required this.plateNumber,
    required this.progress,
  });

  final String id;
  final Destination destination;
  final RideStatus status;
  final int etaMinutes;
  final String driverName;
  final String vehicleName;
  final String plateNumber;
  final double progress;

  Ride copyWith({RideStatus? status, int? etaMinutes, double? progress}) {
    return Ride(
      id: id,
      destination: destination,
      status: status ?? this.status,
      etaMinutes: etaMinutes ?? this.etaMinutes,
      driverName: driverName,
      vehicleName: vehicleName,
      plateNumber: plateNumber,
      progress: progress ?? this.progress,
    );
  }

  @override
  List<Object?> get props => [
    id,
    destination,
    status,
    etaMinutes,
    driverName,
    vehicleName,
    plateNumber,
    progress,
  ];
}
