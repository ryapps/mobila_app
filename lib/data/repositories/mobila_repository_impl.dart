import '../../domain/entities/destination.dart';
import '../../domain/entities/recommendation.dart';
import '../../domain/entities/ride.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/mobila_repository.dart';
import '../datasources/local/preferences_data_source.dart';
import '../models/user_profile_model.dart';
import '../services/recommendation_engine.dart';

class MobilaRepositoryImpl implements MobilaRepository {
  MobilaRepositoryImpl(this._preferencesDataSource)
    : _recommendationEngine = const RecommendationEngine();

  final PreferencesDataSource _preferencesDataSource;
  final RecommendationEngine _recommendationEngine;

  @override
  Future<UserProfile?> getProfile() async {
    return _preferencesDataSource.getProfile();
  }

  @override
  Future<void> saveProfile(UserProfile profile) async {
    await _preferencesDataSource.saveProfile(
      UserProfileModel.fromEntity(profile),
    );
  }

  @override
  Future<Recommendation> getRecommendations(UserProfile? profile) async {
    final resolvedProfile = profile ?? await getProfile();
    return _recommendationEngine.build(resolvedProfile);
  }

  @override
  Future<Ride> createRide(Destination destination) async {
    final profile = await getProfile();
    final recommendation = _recommendationEngine.build(profile);
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    return Ride(
      id: id,
      destination: destination,
      status: RideStatus.searching,
      etaMinutes: 6,
      driverName: 'Hendra',
      vehicleName: recommendation.vehicleSuggestion,
      plateNumber: 'B 1234 MB',
      progress: 0.0,
    );
  }
}
