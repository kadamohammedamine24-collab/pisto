<<<<<<< HEAD
<<<<<<< HEAD
=======
>>>>>>> origin/main
# AudioLearn — Étapes 1 & 2

Application Flutter (audiolivres, cours, podcasts) avec Firebase.
Cette livraison couvre : structure du projet, thème, navigation, Firebase init,
authentification, et l'écran **Écoute** complet (barre supérieure, catégories,
carte « En cours d'écoute », durées, sélection de la semaine, mini lecteur,
navigation inférieure). Le lecteur audio de base (lecture, pause, seek, vitesse,
chapitres, minuteur) est déjà branché sur `just_audio`.

## Mise en route

```bash
# 1. Générer les dossiers android/ et ios/ à la racine de ce dossier
flutter create --org com.votrenom --project-name audiolearn .

# 2. Dépendances
flutter pub get          # si conflit de versions : flutter pub upgrade --major-versions

# 3. Firebase (compte Google requis)
dart pub global activate flutterfire_cli
flutterfire configure    # crée le projet / lie l'app, génère google-services.json
                         # et GoogleService-Info.plist

# 4. Console Firebase : activer Authentication (E-mail/Mot de passe)
#    et créer une base Cloud Firestore.

# 5. Lancer
flutter run
```

### Android
- `android/app/build.gradle` : `minSdkVersion 23` (ou `flutter.minSdkVersion` si ≥ 23).
- Le plugin `com.google.gms.google-services` est ajouté par `flutterfire configure`.

### Premier lancement
1. Créez un compte dans l'écran d'inscription.
2. Écran Écoute vide → bouton **Charger les données de démonstration**
   (mode debug uniquement). Il écrit 4 livres de test dans `books`
   (audio de test SoundHelix, couvertures picsum — placeholders, notes à 0).
3. Pendant le développement, vos règles Firestore doivent autoriser l'écriture
   de `books` pour ce seeding. Les vraies règles de sécurité arrivent à l'étape 6 ;
   ne publiez rien en production avec des règles ouvertes.

### Index Firestore
La requête « dernière écoute » (`userProgress` : `uid` ASC + `lastListenedAt` DESC)
demande un index composite. Au premier lancement, la console affichera un lien
de création dans les logs : ouvrez-le et validez.

## Structure
`lib/app` (thème, routeur) · `lib/core` (widgets, utils) · `lib/data` (modèles,
repositories, services) · `lib/features/*` (auth, home, listening, library, profile).

## Hors périmètre pour l'instant
- Étape 3 : lecture en arrière-plan / écran verrouillé (`audio_service`,
  `just_audio_background`), lecteur plein écran, persistance de la vitesse.
- Étape 5 : Études, Podcasts, Bibliothèque, Recherche, détail livre (écrans d'attente).
- Étape 6 : règles Firestore/Storage, tests complets, notifications.
- Polices : `google_fonts` télécharge les polices à l'exécution ; pour un usage
  hors ligne, embarquez-les dans `assets/fonts`.
- Nom de l'app (`AppConstants.appName`) : provisoire.
<<<<<<< HEAD
=======
# pisto
flutter
>>>>>>> 5cff3a63a617d4fbb26accade520f575e9b6bb92
=======
>>>>>>> origin/main
