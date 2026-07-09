import 'package:flutter/material.dart';
import '../../models/course.dart';
import '../../utils/constants.dart';

class CourseDetailScreen extends StatelessWidget {
  final Course course;
  const CourseDetailScreen({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.fond,
      appBar: AppBar(
        title: const Text('Détail de la course'),
        backgroundColor: AppColors.primaire,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ligne('Départ', course.depart),
                    const Divider(height: 24),
                    _ligne('Destination', course.destination),
                    const Divider(height: 24),
                    _ligne('Chauffeur', course.chauffeur.nom),
                    const Divider(height: 24),
                    _ligne('Véhicule',
                        '${course.chauffeur.vehicule} (${course.chauffeur.immatriculation})'),
                    const Divider(height: 24),
                    _ligne('Prix', '${course.prix.toStringAsFixed(0)} FCFA'),
                    const Divider(height: 24),
                    _ligne('Date', course.dateCreation.toString().substring(0, 16)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ligne(String label, String valeur) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.texteAttenue)),
        Flexible(
          child: Text(
            valeur,
            textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}