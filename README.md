# 🚕 Taxi App (Simulation) — Fatimata Diaw

Application mobile Flutter permettant à un utilisateur de réserver un taxi de manière **simulée**, avec recherche de chauffeur, suivi en temps réel sur une carte, et historique des courses.

## 📱 Fonctionnalités

- **Authentification** : inscription / connexion via Firebase Authentication
- **Réservation** : saisie du point de départ et de la destination
- **Calcul automatique** : distance (formule de Haversine) et prix de la course (FCFA)
- **Simulation de recherche de chauffeur** : délai d'attente réaliste, avec 85 % de chances de succès et 15 % d'échec (« pas de chauffeur disponible »)
- **Fiche chauffeur** : nom, note, véhicule, immatriculation, numéro de téléphone, appel direct
- **Suivi en temps réel** : mise à jour automatique du statut de la course grâce à Cloud Firestore (`StreamBuilder`)
- **Carte interactive** (OpenStreetMap) : affichage du point de départ, de la destination, du trajet, et déplacement simulé du taxi en direct
- **Historique** : liste des courses passées de l'utilisateur

## 🛠️ Technologies utilisées

| Catégorie | Technologie |
|---|---|
| Langage | Dart |
| Framework | Flutter |
| Base de données temps réel | Cloud Firestore |
| Authentification | Firebase Authentication |
| Cartographie | flutter_map (OpenStreetMap) + latlong2 |
| Appels téléphoniques | url_launcher |
| Gestion de version | Git & GitHub |

## 📂 Structure du projet

```
lib/
├── models/          # Modèles de données : Course, Chauffeur
├── services/        # Authentification, Firestore, simulation
├── screens/
│   ├── auth/        # Connexion, inscription
│   ├── home/        # Écran de réservation
│   ├── booking/      # Confirmation de course, carte de suivi
│   └── history/      # Historique des courses
└── utils/           # Constantes (couleurs, tarifs)
```

## ⚙️ Statuts d'une course

| Statut | Description |
|---|---|
| `en_attente` | La course vient d'être créée, recherche d'un chauffeur en cours |
| `acceptee` | Un chauffeur a été trouvé |
| `en_cours` | Le trajet a démarré, le taxi se déplace vers la destination |
| `terminee` | La course est terminée |
| `annulee` | Aucun chauffeur disponible |

## 🚀 Installation et lancement

1. Cloner le dépôt :
   ```bash
   git clone <url-du-depot>
   cd taxi_app
   ```
2. Installer les dépendances :
   ```bash
   flutter pub get
   ```
3. Configurer Firebase (fichier `firebase_options.dart` généré via `flutterfire configure`)
4. Lancer l'application :
   ```bash
   flutter run
   ```

## 📦 Génération de l'APK

```bash
flutter build apk --release
```

Le fichier généré se trouve dans :
`build/app/outputs/flutter-apk/app-release.apk`

## 👤 Auteure

**Fatimata Diaw**

## 📄 Licence

Projet académique — usage pédagogique uniquement.
