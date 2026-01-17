import 'package:equatable/equatable.dart';

class Destination extends Equatable {
  const Destination({
    required this.id,
    required this.label,
    required this.address,
  });

  final String id;
  final String label;
  final String address;

  @override
  List<Object?> get props => [id, label, address];
}
