import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/course.dart';

class FirestoreService {
  final CollectionReference _coursesRef =
  FirebaseFirestore.instance.collection('courses');

  Future<String> creerCourse(Course course) async {
    final doc = await _coursesRef.add(course.toMap());
    return doc.id;
  }

  Future<void> mettreAJourStatut(String courseId, StatutCourse statut) async {
    await _coursesRef.doc(courseId).update({
      'statut': statutToString(statut),
    });
  }

  Stream<List<Course>> historiqueCourses(String clientId) {
    return _coursesRef
        .where('clientId', isEqualTo: clientId)
        .orderBy('dateCreation', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => Course.fromMap(doc.id, doc.data() as Map<String, dynamic>))
        .toList());
  }

  Stream<Course> suivreCourse(String courseId) {
    return _coursesRef
        .doc(courseId)
        .snapshots()
        .map((doc) => Course.fromMap(doc.id, doc.data() as Map<String, dynamic>));
  }

  // AJOUT: le chauffeur envoie sa position régulièrement (toutes les 3-5s)
  // pendant la course, pour alimenter la carte de suivi du client.
  Future<void> mettreAJourPositionChauffeur(
      String courseId,
      double lat,
      double lng,
      ) async {
    await _coursesRef.doc(courseId).update({
      'chauffeurLat': lat,
      'chauffeurLng': lng,
    });
  }
}