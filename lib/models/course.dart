import 'package:cloud_firestore/cloud_firestore.dart';
import 'chauffeur.dart';

// AJOUT: 'acceptee' manquait dans l'enum alors qu'il était utilisé
// dans confirmation_screen.dart -> c'était la cause de l'erreur Gradle.
enum StatutCourse { enAttente, acceptee, enCours, terminee, annulee }

String statutToString(StatutCourse statut) {
  switch (statut) {
    case StatutCourse.acceptee:
      return 'acceptee';
    case StatutCourse.enCours:
      return 'en_cours';
    case StatutCourse.terminee:
      return 'terminee';
    case StatutCourse.annulee:
      return 'annulee';
    case StatutCourse.enAttente:
      return 'en_attente';
  }
}

StatutCourse statutFromString(String value) {
  switch (value) {
    case 'acceptee':
      return StatutCourse.acceptee;
    case 'en_cours':
      return StatutCourse.enCours;
    case 'terminee':
      return StatutCourse.terminee;
    case 'annulee':
      return StatutCourse.annulee;
    default:
      return StatutCourse.enAttente;
  }
}

class Course {
  final String? id;
  final String clientId;
  final String depart;
  final String destination;
  final double departLat;
  final double departLng;
  final double destinationLat;
  final double destinationLng;
  final Chauffeur chauffeur;
  final StatutCourse statut;
  final double prix;
  final DateTime dateCreation;
  // AJOUT: position live du chauffeur pendant la course, pour la carte de suivi.
  // Nullable car absente tant que la course est en_attente.
  final double? chauffeurLat;
  final double? chauffeurLng;

  Course({
    this.id,
    required this.clientId,
    required this.depart,
    required this.destination,
    required this.departLat,
    required this.departLng,
    required this.destinationLat,
    required this.destinationLng,
    required this.chauffeur,
    required this.statut,
    required this.prix,
    required this.dateCreation,
    this.chauffeurLat,
    this.chauffeurLng,
  });

  Map<String, dynamic> toMap() {
    return {
      'clientId': clientId,
      'depart': depart,
      'destination': destination,
      'departLat': departLat,
      'departLng': departLng,
      'destinationLat': destinationLat,
      'destinationLng': destinationLng,
      'chauffeur': chauffeur.toMap(),
      'statut': statutToString(statut),
      'prix': prix,
      'dateCreation': Timestamp.fromDate(dateCreation),
      'chauffeurLat': chauffeurLat,
      'chauffeurLng': chauffeurLng,
    };
  }

  factory Course.fromMap(String id, Map<String, dynamic> map) {
    return Course(
      id: id,
      clientId: map['clientId'] ?? '',
      depart: map['depart'] ?? '',
      destination: map['destination'] ?? '',
      departLat: (map['departLat'] ?? 0).toDouble(),
      departLng: (map['departLng'] ?? 0).toDouble(),
      destinationLat: (map['destinationLat'] ?? 0).toDouble(),
      destinationLng: (map['destinationLng'] ?? 0).toDouble(),
      chauffeur: Chauffeur.fromMap(map['chauffeur'] ?? {}),
      statut: statutFromString(map['statut'] ?? 'en_attente'),
      prix: (map['prix'] ?? 0).toDouble(),
      dateCreation: (map['dateCreation'] as Timestamp?)?.toDate() ?? DateTime.now(),
      chauffeurLat: map['chauffeurLat']?.toDouble(),
      chauffeurLng: map['chauffeurLng']?.toDouble(),
    );
  }
}