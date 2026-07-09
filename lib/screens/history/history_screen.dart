import 'package:flutter/material.dart';
import '../../models/course.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../utils/constants.dart';
import 'course_detail_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final firestoreService = FirestoreService();
    final utilisateur = authService.utilisateurActuel;

    return Scaffold(
      backgroundColor: AppColors.fond,
      appBar: AppBar(
        title: const Text('Historique des courses'),
        backgroundColor: AppColors.primaire,
        foregroundColor: Colors.white,
      ),
      body: utilisateur == null
          ? const Center(child: Text('Non connecté'))
          : StreamBuilder<List<Course>>(
        stream: firestoreService.historiqueCourses(utilisateur.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erreur : ${snapshot.error}'));
          }
          final courses = snapshot.data ?? [];
          if (courses.isEmpty) {
            return const Center(
              child: Text(
                "Aucune course pour l'instant.",
                style: TextStyle(color: AppColors.texteAttenue),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: courses.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final course = courses[index];
              return _CarteCourse(course: course);
            },
          );
        },
      ),
    );
  }
}

class _CarteCourse extends StatelessWidget {
  final Course course;
  const _CarteCourse({required this.course});

  Color _couleurStatut(StatutCourse statut) {
    switch (statut) {
      case StatutCourse.enAttente:
        return Colors.orange;
      case StatutCourse.acceptee:
        return Colors.green;
      case StatutCourse.enCours:
        return Colors.blue;
      case StatutCourse.terminee:
        return AppColors.succes;
      case StatutCourse.annulee:
        return AppColors.erreur;
    }
  }

  String _texteStatut(StatutCourse statut) {
    switch (statut) {
      case StatutCourse.enAttente:
        return 'En attente';
      case StatutCourse.acceptee:
        return 'Acceptée';
      case StatutCourse.enCours:
        return 'En cours';
      case StatutCourse.terminee:
        return 'Terminée';
      case StatutCourse.annulee:
        return 'Annulée';
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => CourseDetailScreen(course: course)),
        );
      },
      child: Card(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${course.depart} → ${course.destination}',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('${course.prix.toStringAsFixed(0)} FCFA',
                        style: const TextStyle(color: AppColors.texteAttenue)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _couleurStatut(course.statut).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _texteStatut(course.statut),
                  style: TextStyle(
                    color: _couleurStatut(course.statut),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}