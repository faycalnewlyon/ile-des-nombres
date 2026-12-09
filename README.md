# Île des Nombres – prototype Android (style 1 « Monde illustré »)

Prototype jouable de l'app éducative 4–7 ans, écrit en Flutter.

## Ce que contient le prototype

- **Accueil** : la carte de l'île, la mascotte qui parle, 4 niveaux sur le chemin (réussi, en cours, verrouillé), les étoiles gagnées.
- **Activité « Combien de pommes ? »** : 5 questions par niveau, de 1 à 3 pommes jusqu'à 10. Il y a 3 grosses réponses, une bonne ou mauvaise réponse avec un retour vocal, un bouton indice qui numérote les pommes et un écran de fin de niveau.
- **Consignes vocales** : lues par la synthèse vocale du téléphone, en français, anglais ou espagnol.
- **Contrôle adulte** : une multiplication à résoudre avant d'entrer dans l'espace parent.
- **Espace parent** : temps de jeu des 7 derniers jours, progrès par niveau, étoiles, idée d'activité, choix de la langue, limite de temps d'écran (10, 20 ou 30 min) et remise à zéro.
- **Temps d'écran sain** : une fois la limite du jour atteinte, la mascotte propose une pause.
- Progression sauvegardée sur le téléphone. Aucune publicité, aucune donnée envoyée.

## Option A – Obtenir l'APK sans rien installer (GitHub)

1. Créez un compte gratuit sur github.com si vous n'en avez pas.
2. Créez un nouveau dépôt (bouton **New**), par exemple `ile-des-nombres`.
3. Sur la page du dépôt, cliquez sur **uploading an existing file**. Glissez **tout le contenu** de ce dossier, y compris le dossier `.github`, puis cliquez sur **Commit changes**.
   - Si le dossier `.github` ne s'envoie pas par glisser-déposer, créez le fichier à la main : **Add file › Create new file**, nommez-le `.github/workflows/build-apk.yml` et collez-y le contenu du fichier du même nom.
4. Ouvrez l'onglet **Actions**. La compilation démarre toute seule (environ 5 à 10 minutes). Sinon, cliquez sur **Build APK › Run workflow**.
5. Quand la ligne devient verte, cliquez dessus. En bas, dans **Artifacts**, téléchargez `ile-des-nombres-apk`. Le zip contient `app-release.apk`.

## Option B – Compiler sur votre ordinateur

Prérequis : [Flutter](https://docs.flutter.dev/get-started/install) et Android Studio, avec le SDK Android.

```bash
cd ile_des_nombres
flutter create --platforms=android --project-name ile_des_nombres --org com.example.iledesnombres .
python3 tools/setup_android.py
flutter pub get
flutter build apk --release
```

L'APK se trouve dans `build/app/outputs/flutter-apk/app-release.apk`.

Pour tester directement sur un téléphone branché en USB (mode développeur activé) : `flutter run`.

## Installer l'APK sur un téléphone Android

1. Copiez `app-release.apk` sur le téléphone (câble, e-mail, Google Drive…).
2. Ouvrez le fichier. Android demande d'autoriser l'installation d'applications inconnues pour cette source : acceptez.
3. Si aucune voix ne se fait entendre, vérifiez dans les réglages Android que la synthèse vocale Google est installée, avec la langue choisie.

## Limites du prototype

- Il s'agit d'un APK de test, signé avec une clé de développement. Pour le Play Store, il faudra une clé de publication et un bundle `.aab`.
- Les voix sont synthétiques. La version finale utilisera des voix enregistrées par des comédiens natifs.
- La police est celle d'Android par défaut. On ajoutera la police arrondie des maquettes (Fredoka).
- Les onglets « Jeux libres », « Mon coin » et « Histoires » affichent « Bientôt disponible ».
- Un seul profil enfant (« Léa »).

## Organisation du code

```
lib/
  main.dart                 démarrage de l'app
  state.dart                progression, étoiles, temps de jeu, réglages (sauvegardés)
  l10n.dart                 tous les textes en FR / EN / ES
  voice.dart                lecture vocale des consignes
  theme.dart                couleurs du style 1
  widgets/mascot.dart       la mascotte, dessinée en code
  widgets/scenery.dart      carte, collines, arbre et pommes
  screens/home_screen.dart  accueil (carte de l'île)
  screens/activity_screen.dart  activité de comptage
  screens/parent_gate.dart  contrôle adulte
  screens/parent_screen.dart    espace parent
tools/setup_android.py      réglages Android après flutter create
.github/workflows/build-apk.yml  compilation automatique sur GitHub
```
