import 'dart:math';
import 'package:flutter/material.dart';
import '../../models/chauffeur.dart';
import '../../models/course.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/simulation_service.dart';
import '../../utils/constants.dart';
import '../booking/confirmation_screen.dart';
import '../history/history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _departController = TextEditingController();
  final _destinationController = TextEditingController();
  final _authService = AuthService();
  final _firestoreService = FirestoreService();

  bool _chargement = false;

  final _random = Random();
  static const double _latCentre = 14.6928; // Dakar
  static const double _lngCentre = -17.4467;

  (double, double) _genererCoordonnees() {
    final lat = _latCentre + (_random.nextDouble() - 0.5) * 0.1;
    final lng = _lngCentre + (_random.nextDouble() - 0.5) * 0.1;
    return (lat, lng);
  }

  Future<void> _reserver() async {
    if (_departController.text.trim().isEmpty ||
        _destinationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez indiquer le départ et la destination.')),
      );
      return;
    }

    final utilisateur = _authService.utilisateurActuel;
    if (utilisateur == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vous devez être connecté pour réserver.')),
      );
      return;
    }

    setState(() => _chargement = true);

    try {
      final (departLat, departLng) = _genererCoordonnees();
      final (destinationLat, destinationLng) = _genererCoordonnees();

      final distance = SimulationService.calculerDistanceKm(
        departLat,
        departLng,
        destinationLat,
        destinationLng,
      );
      final prix = SimulationService.calculerPrix(distance);
      final Chauffeur chauffeur = SimulationService.genererChauffeur();

      final course = Course(
        clientId: utilisateur.uid,
        depart: _departController.text.trim(),
        destination: _destinationController.text.trim(),
        departLat: departLat,
        departLng: departLng,
        destinationLat: destinationLat,
        destinationLng: destinationLng,
        chauffeur: chauffeur,
        statut: StatutCourse.enAttente,
        prix: prix,
        dateCreation: DateTime.now(),
      );

      final courseId = await _firestoreService.creerCourse(course);

      // Lance la simulation de recherche de chauffeur en arrière-plan
      // (pas de "await" : on ne bloque pas la navigation)
      _simulerRechercheChauffeur(courseId);

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ConfirmationScreen(courseId: courseId, course: course),
        ),
      );

      _departController.clear();
      _destinationController.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la réservation : $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _chargement = false);
      }
    }
  }

  // AJOUT: simule la recherche d'un chauffeur puis le déroulement de la course.
  // 85% de chances qu'un chauffeur soit trouvé après ~4s, puis passage
  // automatique en "en_cours" après 3s supplémentaires.
  Future<void> _simulerRechercheChauffeur(String courseId) async {
    await Future.delayed(const Duration(seconds: 4));

    final succes = _random.nextDouble() < 0.85;

    if (!succes) {
      await _firestoreService.mettreAJourStatut(courseId, StatutCourse.annulee);
      return;
    }

    await _firestoreService.mettreAJourStatut(courseId, StatutCourse.acceptee);

    await Future.delayed(const Duration(seconds: 3));
    await _firestoreService.mettreAJourStatut(courseId, StatutCourse.enCours);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.fond,
      appBar: AppBar(
        title: const Text('Réserver un taxi'),
        backgroundColor: AppColors.primaire,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Historique',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HistoryScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Se déconnecter',
            onPressed: () => _authService.deconnexion(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            const Text(
              'Où allez-vous ?',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _departController,
              decoration: const InputDecoration(
                labelText: 'Point de départ',
                prefixIcon: Icon(Icons.my_location, color: AppColors.primaire),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _destinationController,
              decoration: const InputDecoration(
                labelText: 'Destination',
                prefixIcon: Icon(Icons.location_on_outlined, color: AppColors.erreur),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _chargement ? null : _reserver,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaire,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _chargement
                  ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
                  : const Text('Réserver maintenant', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}