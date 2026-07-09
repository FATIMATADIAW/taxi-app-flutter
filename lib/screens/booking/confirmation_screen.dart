import 'dart:math';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/course.dart';
import '../../services/firestore_service.dart';
import 'carte_suivi_course.dart';

class ConfirmationScreen extends StatefulWidget {
  final String courseId;
  final Course course;

  const ConfirmationScreen({
    super.key,
    required this.courseId,
    required this.course,
  });

  @override
  State<ConfirmationScreen> createState() => _ConfirmationScreenState();
}

class _ConfirmationScreenState extends State<ConfirmationScreen> {
  final _firestoreService = FirestoreService();
  final _random = Random();
  bool _reessaiEnCours = false;

  Future<void> _appeler(String telephone) async {
    final uri = Uri(scheme: 'tel', path: telephone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _reessayer() async {
    setState(() => _reessaiEnCours = true);

    // Remet la course en recherche
    await _firestoreService.mettreAJourStatut(widget.courseId, StatutCourse.enAttente);

    await Future.delayed(const Duration(seconds: 4));

    final succes = _random.nextDouble() < 0.85;

    if (!succes) {
      await _firestoreService.mettreAJourStatut(widget.courseId, StatutCourse.annulee);
    } else {
      await _firestoreService.mettreAJourStatut(widget.courseId, StatutCourse.acceptee);
      await Future.delayed(const Duration(seconds: 3));
      await _firestoreService.mettreAJourStatut(widget.courseId, StatutCourse.enCours);
    }

    if (mounted) {
      setState(() => _reessaiEnCours = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Votre course'),
      ),
      body: StreamBuilder<Course>(
        stream: _firestoreService.suivreCourse(widget.courseId),
        initialData: widget.course,
        builder: (context, snapshot) {
          final courseActuelle = snapshot.data ?? widget.course;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStatut(courseActuelle.statut),
                const SizedBox(height: 20),
                Text('Départ : ${courseActuelle.depart}'),
                Text('Destination : ${courseActuelle.destination}'),
                Text('Prix : ${courseActuelle.prix.toStringAsFixed(0)} FCFA'),
                const SizedBox(height: 24),
                if (courseActuelle.statut == StatutCourse.acceptee ||
                    courseActuelle.statut == StatutCourse.enCours) ...[
                  _buildFicheChauffeur(courseActuelle),
                  const SizedBox(height: 16),
                  CarteSuiviCourse(courseId: widget.courseId, course: courseActuelle),
                ],
                if (courseActuelle.statut == StatutCourse.annulee)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: ElevatedButton(
                      onPressed: _reessaiEnCours ? null : _reessayer,
                      child: _reessaiEnCours
                          ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                          : const Text('Réessayer'),
                    ),
                  ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Retour'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatut(StatutCourse statut) {
    switch (statut) {
      case StatutCourse.enAttente:
        return const Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Recherche d\'un chauffeur... disponible dans quelques minutes',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      case StatutCourse.acceptee:
        return const Text(
          'Chauffeur trouvé !',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green),
        );
      case StatutCourse.enCours:
        return const Text(
          'Course en cours',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        );
      case StatutCourse.terminee:
        return const Text(
          'Course terminée',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        );
      case StatutCourse.annulee:
        return const Text(
          'Désolé, pas de chauffeur disponible pour le moment.',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red),
        );
    }
  }

  Widget _buildFicheChauffeur(Course course) {
    final chauffeur = course.chauffeur;
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 28,
                  child: Icon(Icons.person, size: 32),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        chauffeur.nom,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 16),
                          const SizedBox(width: 4),
                          Text(chauffeur.note.toStringAsFixed(1)),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.phone, color: Colors.green),
                  onPressed: () => _appeler(chauffeur.telephone),
                ),
              ],
            ),
            const Divider(height: 24),
            Text('${chauffeur.vehicule} • ${chauffeur.immatriculation}'),
            const SizedBox(height: 4),
            Text(chauffeur.telephone, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}