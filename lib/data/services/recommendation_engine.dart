import '../../domain/entities/destination.dart';
import '../../domain/entities/recommendation.dart';
import '../../domain/entities/user_profile.dart';

class RecommendationEngine {
  const RecommendationEngine();

  Recommendation build(UserProfile? profile) {
    final destinations = _buildDestinations(profile);
    final vehicle = _buildVehicle(profile);

    return Recommendation(
      destinations: destinations,
      vehicleSuggestion: vehicle.label,
      vehicleNote: vehicle.note,
    );
  }

  List<Destination> _buildDestinations(UserProfile? profile) {
    if (profile != null && profile.routineDestinations.isNotEmpty) {
      return profile.routineDestinations;
    }

    return const [
      Destination(id: 'home', label: 'Rumah', address: 'Jl. Merdeka No. 12'),
      Destination(id: 'work', label: 'Kantor', address: 'Jl. Sudirman No. 88'),
      Destination(id: 'clinic', label: 'Klinik', address: 'Jl. Melati No. 5'),
    ];
  }

  _VehicleSuggestion _buildVehicle(UserProfile? profile) {
    final disability = profile?.disabilityType.toLowerCase() ?? '';
    if (disability.contains('tunanetra')) {
      return const _VehicleSuggestion(
        label: 'Mobil dengan audio guidance',
        note: 'Driver terlatih memberi instruksi suara dan bantuan pintu.',
      );
    }

    if (disability.contains('fisik')) {
      return const _VehicleSuggestion(
        label: 'Mobil akses kursi roda',
        note: 'Ruang pintu lebar dan driver siap membantu mobilitas.',
      );
    }

    return const _VehicleSuggestion(
      label: 'Mobil nyaman standar',
      note: 'Driver terverifikasi dan siap membantu kebutuhan dasar.',
    );
  }
}

class _VehicleSuggestion {
  const _VehicleSuggestion({required this.label, required this.note});

  final String label;
  final String note;
}
