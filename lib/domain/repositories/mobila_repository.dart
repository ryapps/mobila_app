import '../entities/destination.dart';
import '../entities/recommendation.dart';
import '../entities/ride.dart';
import '../entities/user_profile.dart';

abstract class MobilaRepository {
  Future<UserProfile?> getProfile();
  Future<void> saveProfile(UserProfile profile);
  Future<Recommendation> getRecommendations(UserProfile? profile);
  Future<Ride> createRide(Destination destination);
}
