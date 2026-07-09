import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../models/course.dart';
import '../../services/firestore_service.dart';
import '../../utils/constants.dart';

class TrackingScreen extends StatefulWidget {
  final String courseId;
  final Course course;

  const TrackingScreen({super.key, required this.courseId, required this.course});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  final _firestoreService = FirestoreService();
  Timer? _timer;
  double _progression = 0.0;

  late final LatLng _pointDepart;
  late final LatLng _pointDestination;

  @override
  void initState() {
    super.initState();
    _pointDepart = LatLng(widget.course.departLat, widget.course.departLng);
    _pointDestination = LatLng(widget.course.destinationLat, widget.course.destinationLng);

    _firestoreService.mettreAJourStatut(widget.courseId, StatutCourse.enCours);

    _timer = Timer.periodic(const Duration(milliseconds: 300), (timer) {
      setState(() {
        _progression += 0.02;
        if (_progression >= 1.0) {
          _progression = 1.0;
          timer.cancel();
          _firestoreService.mettreAJourStatut(widget.courseId, StatutCourse.terminee);
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  LatLng get _positionVehicule {
    final lat = _pointDepart.latitude +
        (_pointDestination.latitude - _pointDepart.latitude) * _progression;
    final lng = _pointDepart.longitude +
        (_pointDestination.longitude - _pointDepart.longitude) * _progression;
    return LatLng(lat, lng);
  }

  @override
  Widget build(BuildContext context) {
    final centre = LatLng(
      (_pointDepart.latitude + _pointDestination.latitude) / 2,
      (_pointDepart.longitude + _pointDestination.longitude) / 2,
    );
    final termine = _progression >= 1.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(termine ? 'Course terminée' : 'Course en cours'),
        backgroundColor: AppColors.primaire,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: FlutterMap(
              options: MapOptions(
                initialCenter: centre,
                initialZoom: 13,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.taxi_app',
                ),
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: [_pointDepart, _pointDestination],
                      strokeWidth: 4,
                      color: AppColors.primaire,
                    ),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _pointDepart,
                      width: 40,
                      height: 40,
                      child: const Icon(Icons.trip_origin, color: AppColors.succes, size: 30),
                    ),
                    Marker(
                      point: _pointDestination,
                      width: 40,
                      height: 40,
                      child: const Icon(Icons.location_on, color: AppColors.erreur, size: 36),
                    ),
                    Marker(
                      point: _positionVehicule,
                      width: 44,
                      height: 44,
                      child: const Icon(Icons.local_taxi, color: AppColors.primaire, size: 34),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LinearProgressIndicator(
                  value: _progression,
                  backgroundColor: AppColors.fond,
                  color: AppColors.primaire,
                  minHeight: 8,
                ),
                const SizedBox(height: 12),
                Text(
                  termine
                      ? 'Vous êtes arrivé à destination.'
                      : 'Chauffeur en route vers : ${widget.course.destination}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                if (termine) ...[
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaire,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text("Retour à l'accueil"),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}