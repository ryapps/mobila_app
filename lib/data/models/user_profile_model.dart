import '../../domain/entities/user_profile.dart';
import 'destination_model.dart';

class UserProfileModel extends UserProfile {
  const UserProfileModel({
    required super.disabilityType,
    required super.interactionMode,
    required super.routineDestinations,
  });

  factory UserProfileModel.fromMap(Map<String, dynamic> map) {
    return UserProfileModel(
      disabilityType: map['disabilityType'] as String,
      interactionMode: map['interactionMode'] as String,
      routineDestinations: (map['routineDestinations'] as List<dynamic>)
          .map((item) => DestinationModel.fromMap(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'disabilityType': disabilityType,
      'interactionMode': interactionMode,
      'routineDestinations': routineDestinations
          .map(
            (destination) => DestinationModel.fromEntity(destination).toMap(),
          )
          .toList(),
    };
  }

  static UserProfileModel fromEntity(UserProfile profile) {
    return UserProfileModel(
      disabilityType: profile.disabilityType,
      interactionMode: profile.interactionMode,
      routineDestinations: profile.routineDestinations,
    );
  }
}
