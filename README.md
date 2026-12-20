<p align="center">
  <img src="assets/icon/dusk_logo.png" alt="Logo Dusk" width="120" />
</p>

<h1 align="center">Dusk</h1>

<p align="center">
  <strong>Suivi local des migraines, douleurs chroniques et traitements — Android-first, 100 % hors-ligne et pensé pour la photophobie.</strong>
</p>

---

## Philosophie

Lors d'une crise de migraine, chaque clic et chaque pixel lumineux comptent. **Dusk** est conçu autour de quatre principes :

- **Zéro lumière agressive** : thème AMOLED noir pur (`#000000`), accents terracotta doux (`#D17B54`) et vert sauge (`#6B9E7E`), police **Atkinson Hyperlegible** et **Mode Crise Ultra-Sombre**.
- **Saisie en 1-Tap** : horodatez une crise instantanément et complétez les détails plus tard, quand la douleur est passée.
- **100 % local & privé** : toutes vos données restent dans une base SQLite sur votre appareil (Drift). Aucun compte, aucun cloud, aucun tracker.
- **Utile en consultation** : rapport médical PDF sur **1 seule page A4** (30 ou 90 jours) prêt à imprimer ou partager à votre neurologue.

---

## Fonctionnalités (v1.0)

### Déclaration rapide de crise (1-Tap)
- **Bouton héroïque 1-Tap** sur l'Accueil pour créer un brouillon horodaté immédiatement.
- **Bandeau « Crise en cours »** persistant sur l'Accueil avec clôture rapide (**Terminer** + *Annuler*) et accès direct à la complétion (**Compléter**).
- **Raccourcis système Android** :
  - **Widget écran d'accueil (3×1)** sombre AMOLED.
  - **Tuile *Quick Settings*** (« Crise Dusk ») dans le panneau des réglages rapides.
  - **Notification permanente 1-Tap** (activable/désactivable dans l'onglet Rapport).

### Traitements de fond & de crise (PRN)
- Séparation stricte entre **traitements de fond** (`preventive`) et **traitements de crise** (`acute`).
- **Checklist quotidienne** sur l'Accueil avec annulation en un tap (*Annuler*).
- **Gestion précise du stock** : prise en charge des demi-comprimés (`0,5`), décrémentation atomique, restauration automatique en cas d'annulation/suppression, et **alerte de stock bas** unique avec réarmement à la recharge.
- **Rappels quotidiens anti-Doze** : alarmes exactes Android 13/14+ avec repli automatique et replanification après redémarrage, accompagnés d'un diagnostic d'optimisation batterie.

### Historique, calendrier & déclencheurs
- **Calendrier mensuel** affichant d'un coup d'œil les jours de crise et l'observance du traitement de fond.
- **Saisie rétroactive (*backfill*)** sur n'importe quelle date passée sans casser l'ordre chronologique (`startedAt DESC`).
- **Tags rapides de déclencheurs et symptômes** (`Aura`, `Photophobie`, `Phonophobie`, `Nausées`, `Stress`, `Sommeil`, `Écrans`, `Météo`, `Hydratation`, `Cycle`) combinables à une note libre.

### Rapport médecin & sauvegardes locales
- **Synthèse PDF 1 page A4** (30 j ou 90 j, 100 % gratuit) : jours de crise, intensité moyenne, durée moyenne, observance des traitements de fond (ajustée à la date de création des traitements récents), tableau des traitements de crise, **top des déclencheurs/symptômes** et journal chronologique.
- **Repère indicatif de surconsommation médicamenteuse (MOH / ICHD-3)** : signale discrètement dans l'app et dans le PDF lorsqu'un traitement de crise atteint le seuil indicatif (`10 j/30 j` pour triptans/ergots/opioïdes, `15 j/30 j` pour antalgiques/AINS).
- **Export / Restauration JSON versionné (`schemaVersion: 1`)** via le sélecteur de fichiers natif Android (SAF), avec validation stricte d'intégrité et **dialogue de confirmation** (aperçu du contenu) avant tout écrasement.

---

## Téléchargement & Installation (Android)

1. Rendez-vous dans la section **[Releases](https://github.com/Tacosknight/Dusk/releases)**.
2. Téléchargez le fichier `dusk-v1.0.0.apk` de la dernière version.
3. Installez l'APK sur votre appareil Android (autorisez l'installation depuis des sources inconnues si demandé).

---

## Développement

### Prérequis
- Flutter SDK (`>=3.5.0 <4.0.0`)
- Android SDK (pour la compilation APK)

### Commandes utiles

```bash
# Installer les dépendances
flutter pub get

# Régénérer le code Drift / Riverpod (si modification des tables ou providers)
dart run build_runner build

# Analyse statique
flutter analyze

# Lancer la suite de tests (41 tests)
flutter test

# Compiler l'APK de release
flutter build apk --release
```

### Architecture

```text
lib/
├── app.dart                         # Shell 4 onglets, localisation FR & pont Quick Crisis
├── main.dart                        # Initialisation Drift, notifications et Riverpod
├── core/
│   ├── database/                    # Tables Drift, DAOs, stock atomique
│   ├── notifications/               # Rappels exacts anti-Doze, stock bas, Quick Crisis
│   ├── settings/                    # Préférences locales
│   ├── theme/                       # Tokens AMOLED & Mode Ultra-Sombre
│   └── utils/                       # Formatage FR & retours haptiques
└── features/
    ├── home/                        # Accueil 1-Tap, bandeau crise en cours, checklist fond
    ├── crises/                      # Calendrier, historique, fiche crise & tags rapides
    ├── medications/                 # Gestion traitements, horaires & stocks
    └── reports/                     # Calculateur médical, MOH, PDF A4 & backup JSON
android/
└── app/src/main/kotlin/app/dusk/dusk/
    ├── MainActivity.kt              # MethodChannels (batterie, SAF backup, Quick Crisis)
    ├── QuickCrisisWidgetProvider.kt # Widget écran d'accueil Android 1-Tap
    └── QuickCrisisTileService.kt    # Tuile Quick Settings Android 1-Tap
```

---

## Avertissement médical

Dusk est un outil personnel de suivi et d'aide à la préparation des consultations médicales. Les indicateurs affichés (dont les repères de surconsommation médicamenteuse) sont fournis à titre informatif et ne constituent ni un diagnostic ni une prescription. Consultez votre médecin ou neurologue pour toute décision thérapeutique.
