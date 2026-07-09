class Chauffeur {
  final String nom;
  final double note;
  final String vehicule;
  final String immatriculation;
  final String telephone;

  Chauffeur({
    required this.nom,
    required this.note,
    required this.vehicule,
    required this.immatriculation,
    this.telephone = '', // pas encore fourni par SimulationService, à compléter plus tard
  });

  Map<String, dynamic> toMap() {
    return {
      'nom': nom,
      'note': note,
      'vehicule': vehicule,
      'immatriculation': immatriculation,
      'telephone': telephone,
    };
  }

  factory Chauffeur.fromMap(Map<String, dynamic> map) {
    return Chauffeur(
      nom: map['nom'] ?? '',
      note: (map['note'] ?? 0).toDouble(),
      vehicule: map['vehicule'] ?? '',
      immatriculation: map['immatriculation'] ?? '',
      telephone: map['telephone'] ?? '',
    );
  }
}