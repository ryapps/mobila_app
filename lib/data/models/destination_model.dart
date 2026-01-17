import '../../domain/entities/destination.dart';

class DestinationModel extends Destination {
  const DestinationModel({
    required super.id,
    required super.label,
    required super.address,
  });

  factory DestinationModel.fromMap(Map<String, dynamic> map) {
    return DestinationModel(
      id: map['id'] as String,
      label: map['label'] as String,
      address: map['address'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {'id': id, 'label': label, 'address': address};
  }

  static DestinationModel fromEntity(Destination destination) {
    return DestinationModel(
      id: destination.id,
      label: destination.label,
      address: destination.address,
    );
  }
}
