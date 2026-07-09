import 'dart:math';
import '../models/chauffeur.dart';
import '../utils/constants.dart';

class SimulationService {
  static final Random _random = Random();

  static final List<Map<String, dynamic>> _chauffeursFictifs = [
    {'nom': 'Moussa Diop', 'vehicule': 'Toyota Corolla', 'plaque': 'DK-2451-AB'},
    {'nom': 'Aminata Fall', 'vehicule': 'Hyundai Accent', 'plaque': 'DK-7788-CD'},
    {'nom': 'Ibrahima Sarr', 'vehicule': 'Peugeot 301', 'plaque': 'DK-1092-EF'},
    {'nom': 'Awa Ndiaye', 'vehicule': 'Kia Rio', 'plaque': 'DK-4463-GH'},
    {'nom': 'Cheikh Ba', 'vehicule': 'Renault Symbol', 'plaque': 'DK-9021-IJ'},
  ];

  static Chauffeur genererChauffeur() {
    final data = _chauffeursFictifs[_random.nextInt(_chauffeursFictifs.length)];
    final note = 3.8 + _random.nextDouble() * 1.2;
    return Chauffeur(
      nom: data['nom'],
      note: double.parse(note.toStringAsFixed(1)),
      vehicule: data['vehicule'],
      immatriculation: data['plaque'],
    );
  }

  static double calculerDistanceKm(
      double lat1,
      double lng1,
      double lat2,
      double lng2,
      ) {
    const rayonTerre = 6371;
    final dLat = _versRadians(lat2 - lat1);
    final dLng = _versRadians(lng2 - lng1);

    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_versRadians(lat1)) *
            cos(_versRadians(lat2)) *
            sin(dLng / 2) *
            sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return rayonTerre * c;
  }

  static double _versRadians(double degres) => degres * (pi / 180);

  static double calculerPrix(double distanceKm) {
    return AppConstants.prixBase + (distanceKm * AppConstants.prixParKm);
  }
}