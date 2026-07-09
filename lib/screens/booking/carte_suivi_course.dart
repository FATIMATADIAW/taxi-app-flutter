import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as latlong;
import 'package:url_launcher/url_launcher.dart';
import '../../models/course.dart';
import '../../services/firestore_service.dart';

class CarteSuiviCourse extends StatefulWidget {
  final String courseId;
  final Course course;
  const CarteSuiviCourse({super.key, required this.courseId, required this.course});

  @override
  State<CarteSuiviCourse> createState() => _CarteSuiviCourseState();
}

class _CarteSuiviCourseState extends State<CarteSuiviCourse> {
  final MapController _mapController = MapController();
  final FirestoreService _firestoreService = FirestoreService();

  Timer? _timerDeplacement;
  List<latlong.LatLng> _trajet = [];
  int _indexTrajet = 0;

  @override
  void initState() {
    super.initState();
    _trajet = _genererTrajet(
      latlong.LatLng(widget.course.departLat, widget.course.departLng),
      latlong.LatLng(widget.course.destinationLat, widget.course.destinationLng),
    );
    _demarrerDeplacementSiEnCours();
  }

  @override
  void didUpdateWidget(covariant CarteSuiviCourse oldWidget) {
    super.didUpdateWidget(oldWidget);
    _demarrerDeplacementSiEnCours();
  }

  // Simule un trajet "en escalier" (façon rues perpendiculaires) plutôt
  // qu'une ligne droite, pour donner l'impression de suivre des routes.
  List<latlong.LatLng> _genererTrajet(latlong.LatLng depart, latlong.LatLng destination) {
    const nbEtapes = 8;
    final points = <latlong.LatLng>[depart];
    for (int i = 1; i < nbEtapes; i++) {
      final t = i / nbEtapes;
      final lat = depart.latitude + (destination.latitude - depart.latitude) * t;
      final lng = depart.longitude +
          (destination.longitude - depart.longitude) * (t < 0.5 ? t * 0.6 : t);
      points.add(latlong.LatLng(lat, lng));
    }
    points.add(destination);
    return points;
  }

  void _demarrerDeplacementSiEnCours() {
    if (widget.course.statut == StatutCourse.enCours && _timerDeplacement == null) {
      _timerDeplacement = Timer.periodic(const Duration(seconds: 3), (timer) async {
        if (_indexTrajet >= _trajet.length - 1) {
          timer.cancel();
          return;
        }
        _indexTrajet++;
        final point = _trajet[_indexTrajet];
        await _firestoreService.mettreAJourPositionChauffeur(
          widget.courseId,
          point.latitude,
          point.longitude,
        );
      });
    }
  }

  @override
  void dispose() {
    _timerDeplacement?.cancel();
    super.dispose();
  }

  Future<void> _appeler(String telephone) async {
    final uri = Uri(scheme: 'tel', path: telephone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _afficherFicheChauffeur() {
    final chauffeur = widget.course.chauffeur;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(radius: 28, child: Icon(Icons.person, size: 32)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(chauffeur.nom,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                const Icon(Icons.local_taxi, size: 20, color: Colors.orange),
                const SizedBox(width: 8),
                Text('${chauffeur.vehicule} • ${chauffeur.immatriculation}'),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _appeler(chauffeur.telephone),
                icon: const Icon(Icons.phone),
                label: Text('Appeler ${chauffeur.telephone}'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _afficherFichePoint(String titre, IconData icone, Color couleur) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, color: couleur, size: 32),
            const SizedBox(width: 12),
            Expanded(child: Text(titre, style: const TextStyle(fontSize: 16))),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final course = widget.course;

    final pointDepart = latlong.LatLng(course.departLat, course.departLng);
    final pointDestination = latlong.LatLng(course.destinationLat, course.destinationLng);

    final List<Marker> markers = [
      Marker(
        point: pointDepart,
        width: 40,
        height: 40,
        child: GestureDetector(
          onTap: () => _afficherFichePoint('Départ : ${course.depart}', Icons.location_on, Colors.green),
          child: const Icon(Icons.location_on, color: Colors.green, size: 36),
        ),
      ),
      Marker(
        point: pointDestination,
        width: 40,
        height: 40,
        child: GestureDetector(
          onTap: () => _afficherFichePoint('Destination : ${course.destination}', Icons.location_on, Colors.red),
          child: const Icon(Icons.location_on, color: Colors.red, size: 36),
        ),
      ),
    ];

    latlong.LatLng? pointChauffeur;
    if (course.chauffeurLat != null && course.chauffeurLng != null) {
      pointChauffeur = latlong.LatLng(course.chauffeurLat!, course.chauffeurLng!);
    } else if (course.statut == StatutCourse.acceptee) {
      pointChauffeur = _trajet.first;
    }

    if (pointChauffeur != null) {
      markers.add(
        Marker(
          point: pointChauffeur,
          width: 46,
          height: 46,
          child: GestureDetector(
            onTap: _afficherFicheChauffeur,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
              ),
              child: const Icon(Icons.local_taxi, color: Colors.orange, size: 30),
            ),
          ),
        ),
      );
      final pc = pointChauffeur;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _mapController.move(pc, _mapController.camera.zoom);
      });
    }

    return SizedBox(
      height: 280,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: pointDepart,
            initialZoom: 13,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.taxi_app',
            ),
            PolylineLayer(
              polylines: [
                Polyline(points: _trajet, strokeWidth: 4, color: Colors.blue.withOpacity(0.7)),
              ],
            ),
            MarkerLayer(markers: markers),
          ],
        ),
      ),
    );
  }
}