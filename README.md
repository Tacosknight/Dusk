<div align="center">

<img src="assets/icon/dusk_logo.png" alt="Dusk logo" width="112" />

# Dusk

**Application Android-first, 100 % hors-ligne, de suivi des migraines, douleurs chroniques et traitements — pensée pour la photophobie.**

[![Release](https://img.shields.io/github/v/release/Tacosknight/Dusk?color=D17B54&label=release)](https://github.com/Tacosknight/Dusk/releases/tag/v1.2.0)
[![License: MIT](https://img.shields.io/badge/license-MIT-6B9E7E)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-Android-6B9E7E)](#installation-android)
[![Flutter](https://img.shields.io/badge/Flutter-3.50-121215?logo=flutter&logoColor=E5E0D8)](#développement)
[![Local-First](https://img.shields.io/badge/data-100%25%20local%20SQLite-121215)](#aperçu)

**Français** • [English](README.en.md)

[Aperçu](#aperçu) • [Captures d'écran](#captures-décran) • [Fonctionnalités](#fonctionnalités) • [Architecture](#architecture) • [Installation](#installation-android) • [Développement](#développement)

</div>

---

## Aperçu

En pleine crise de migraine, chaque interaction et chaque source de lumière comptent. **Dusk** privilégie une interface AMOLED noir pur (`#000000`) aux contrastes doux (terracotta `#D17B54`, vert sauge `#6B9E7E`, police **Atkinson Hyperlegible**) avec un **Mode Crise Ultra-Sombre**, permettant d'horodater une crise en un seul appui et de la compléter plus tard.

> [!IMPORTANT]
> **Confidentialité totale** : Dusk fonctionne **100 % hors-ligne**. Toutes les données de santé sont stockées localement dans une base SQLite chiffrable/exportable par l'utilisateur (Drift). Aucun compte, aucun serveur distant, aucune télémétrie.

## Captures d'écran

<div align="center">

| Accueil (1-Tap) | Historique & Calendrier | Rapport médecin |
| :---: | :---: | :---: |
| <img src="assets/screenshots/home.jpg" alt="Accueil Dusk 1-Tap" width="240" /> | <img src="assets/screenshots/history.jpg" alt="Calendrier et historique Dusk" width="240" /> | <img src="assets/screenshots/report.jpg" alt="Rapport médecin PDF Dusk" width="240" /> |

</div>

## Fonctionnalités

| Domaine | Détails |
| --- | --- |
| **Déclaration 1-Tap** | Bouton principal sur l'Accueil pour créer un brouillon horodaté sans friction, accompagné d'un bandeau **« Crise en cours »** persistant (**Terminer** avec *Annuler* + **Compléter**). |
| **Raccourcis Android natifs** | **Widget écran d'accueil (3×1)** sombre AMOLED, **tuile *Quick Settings*** (« Crise Dusk ») et **notification permanente 1-Tap** activable à la demande. |
| **Traitements & stocks** | Séparation stricte entre traitements de fond (`preventive`) et de crise (`acute` / PRN), checklist quotidienne avec *Annuler*, gestion atomique des demi-comprimés (`0,5`) et alertes uniques de stock bas. |
| **Rappels anti-Doze** | Planification quotidienne par alarmes exactes Android 13/14+ avec repli automatique, replanification au redémarrage et diagnostic d'optimisation batterie intégré. |
| **Calendrier, backfill & tags** | Vue mensuelle (crises + observance fond), ajout rétroactif sur n'importe quelle date (`startedAt DESC`) et **tags rapides** de déclencheurs/symptômes (`Aura`, `Photophobie`, `Stress`, `Sommeil`, etc.). |
| **Rapport médecin PDF (A4)** | Synthèse imprimable sur **1 page** (30 j ou 90 j, 100 % gratuite) : jours de crise, intensité et durée moyennes, observance ajustée aux traitements récents, top déclencheurs et **repère indicatif de surconsommation médicamenteuse (MOH / ICHD-3)**. |
| **Sauvegarde locale JSON** | Export et restauration complète (`schemaVersion: 1`) via le sélecteur de fichiers natif Android (SAF), avec validation d'intégrité référentielle et dialogue de confirmation avant écrasement. |

## Architecture

```mermaid
flowchart TB
    subgraph Android["Android natif (Kotlin)"]
        Widget["Widget 1-Tap (3x1)"]
        Tile["Tuile Quick Settings"]
        SAF["SAF & Batterie (MainActivity)"]
    end

    subgraph Flutter["Application Flutter (Riverpod 3)"]
        UI["4 onglets : Accueil • Historique • Traitements • Rapport"]
        Notif["NotificationService (Exact Alarms / Stock bas)"]
        Calc["MedicalReportCalculator & PDF 1 page A4"]
        Backup["LocalBackupService (JSON v1)"]
    end

    DB[("SQLite local (Drift)")]

    Widget -->|ACTION_QUICK_CRISIS| SAF
    Tile -->|ACTION_QUICK_CRISIS| SAF
    SAF <-->|MethodChannels| UI
    UI --> DB
    Notif --> DB
    Calc --> DB
    Backup <--> DB
```

```text
lib/
├── app.dart                         # Shell 4 onglets, localisation FR & pont Quick Crisis
├── main.dart                        # Initialisation Drift, notifications et Riverpod
├── core/
│   ├── database/                    # Tables Drift, DAOs, stock atomique
│   ├── notifications/               # Rappels anti-Doze, stock bas, Quick Crisis
│   ├── settings/                    # Préférences locales
│   ├── theme/                       # Tokens AMOLED & Mode Ultra-Sombre
│   └── utils/                       # Formatage FR & retours haptiques
└── features/
    ├── home/                        # Accueil 1-Tap, bandeau crise en cours, checklist fond
    ├── crises/                      # Calendrier, historique, fiche crise & tags rapides
    ├── medications/                 # Gestion traitements, horaires & stocks
    └── reports/                     # Calculateur médical, MOH, PDF A4 & backup JSON
android/app/src/main/kotlin/app/dusk/dusk/
├── MainActivity.kt                  # MethodChannels (batterie, SAF backup, Quick Crisis)
├── QuickCrisisWidgetProvider.kt     # Widget écran d'accueil Android 1-Tap
└── QuickCrisisTileService.kt        # Tuile Quick Settings Android 1-Tap
```

## Installation (Android)

1. Ouvrez la page **[Releases](https://github.com/Tacosknight/Dusk/releases/tag/v1.2.0)**.
2. Téléchargez **`dusk-v1.2.0.apk`**.
3. Installez l'APK sur votre appareil Android (autorisez l'installation depuis des sources inconnues si le système le demande).

> [!TIP]
> Pour une utilisation optimale en cas de crise, ajoutez le widget **Dusk · Crise 1-Tap** à votre écran d'accueil ou la tuile **Crise Dusk** dans vos réglages rapides, et exemptez Dusk de l'optimisation batterie pour fiabiliser les rappels quotidiens.

## Développement

### Prérequis

| Outil | Version |
| --- | --- |
| Flutter SDK | `3.50+` (Dart `>=3.5.0 <4.0.0`) |
| Android SDK | API 24+ (compilation SDK 37) |
| JDK | 17 |

### Démarrage rapide

```bash
git clone https://github.com/Tacosknight/Dusk.git
cd Dusk
flutter pub get
```

### Commandes courantes

```bash
# Régénérer les fichiers Drift et Riverpod après modification des modèles/providers
dart run build_runner build

# Analyse statique
flutter analyze

# Exécuter la suite complète (41 tests unitaires & widget)
flutter test

# Compiler l'APK de release
flutter build apk --release
```

> [!NOTE]
> Dusk est un outil personnel de suivi et de préparation aux consultations médicales. Les indicateurs calculés (notamment les repères indicatifs de surconsommation médicamenteuse ICHD-3) ne remplacent pas un avis médical ou neurologique.
