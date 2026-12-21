<div align="center">

<img src="assets/icon/dusk_logo.png" alt="Dusk logo" width="112" />

# Dusk

**Android-first, 100% offline migraine, chronic pain & medication tracker — built for photophobia.**

[![Release](https://img.shields.io/github/v/release/Tacosknight/Dusk?color=D17B54&label=release)](https://github.com/Tacosknight/Dusk/releases/tag/v1.2.0)
[![License: MIT](https://img.shields.io/badge/license-MIT-6B9E7E)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-Android-6B9E7E)](#installation-android)
[![Flutter](https://img.shields.io/badge/Flutter-3.50-121215?logo=flutter&logoColor=E5E0D8)](#development)
[![Local-First](https://img.shields.io/badge/data-100%25%20local%20SQLite-121215)](#overview)

**English** • [Français](README.fr.md)

[Overview](#overview) • [Screenshots](#screenshots) • [Features](#features) • [Architecture](#architecture) • [Installation](#installation-android) • [Development](#development)

</div>

---

## Overview

During a migraine attack, every tap and every bright pixel hurts. **Dusk** uses a pure-black AMOLED interface (`#000000`) with muted, low-glare accents (terracotta `#D17B54`, sage green `#6B9E7E`, **Atkinson Hyperlegible** typeface) and an **Ultra-Dark Crisis Mode**, letting you timestamp an attack in a single tap and fill in the details later.

> [!IMPORTANT]
> **Complete privacy**: Dusk works **100% offline**. All health data stays on your device in a local SQLite database (Drift). No account, no cloud sync, no ads, no telemetry.

## Screenshots

<div align="center">

| Home (1-Tap) | History & Calendar | Medical Report |
| :---: | :---: | :---: |
| <img src="assets/screenshots/home.jpg" alt="Dusk 1-Tap Home screen" width="240" /> | <img src="assets/screenshots/history.jpg" alt="Dusk calendar and history screen" width="240" /> | <img src="assets/screenshots/report.jpg" alt="Dusk medical report screen" width="240" /> |

</div>

## Features

| Area | Details |
| --- | --- |
| **1-Tap Crisis Logging** | Hero button on Home to timestamp a draft immediately, paired with a persistent **Active crisis** banner (**Finish** with *Undo* + **Complete**). |
| **Native Android Shortcuts** | Pure-dark **3×1 Home Screen Widget**, **Quick Settings tile** (*Dusk Crisis*), and an optional **persistent 1-Tap notification**. |
| **Medications & Stock** | Strict separation between preventive (`preventive`) and acute (`acute` / PRN) treatments, daily checklist with *Undo*, atomic half-pill (`0.5`) stock tracking, and one-shot low-stock alerts. |
| **Anti-Doze Reminders** | Daily exact-alarm scheduling on Android 13/14+ with automatic fallback, boot rescheduling, and built-in battery-optimization diagnostics. |
| **Calendar, Backfill & Tags** | Monthly calendar (crisis days + preventive adherence), retroactive backfill on any date (`startedAt DESC`), and **quick trigger/symptom tags** (*Aura*, *Photophobia*, *Stress*, *Sleep*, etc.). |
| **1-Page Medical PDF (A4)** | Printable **1-page A4** consultation summary (30d or 90d, 100% free): crisis days, average severity & duration, preventive adherence adjusted for recent treatments, top triggers, and **indicative Medication Overuse Headache (MOH / ICHD-3) thresholds**. |
| **Local JSON Backup** | Versioned export & restore (`schemaVersion: 1`) via Android's native Storage Access Framework (SAF), with strict referential integrity validation and a confirmation preview before overwriting. |
| **Bilingual UI (EN / FR)** | Automatic English/French detection based on system language, plus manual in-app language switching. |

## Architecture

```mermaid
flowchart TB
    subgraph Android["Native Android (Kotlin)"]
        Widget["1-Tap Widget (3x1)"]
        Tile["Quick Settings Tile"]
        SAF["SAF & Battery (MainActivity)"]
    end

    subgraph Flutter["Flutter App (Riverpod 3)"]
        UI["4 tabs: Home • History • Medications • Report"]
        Notif["NotificationService (Exact Alarms / Low Stock)"]
        Calc["MedicalReportCalculator & 1-Page A4 PDF"]
        Backup["LocalBackupService (JSON v1)"]
    end

    DB[("Local SQLite (Drift)")]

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
├── app.dart                         # 4-tab shell, EN/FR localization & Quick Crisis bridge
├── main.dart                        # Drift, notifications & Riverpod initialization
├── core/
│   ├── database/                    # Drift tables, DAOs, atomic stock calculator
│   ├── l10n/                        # Bilingual EN/FR strings & locale provider
│   ├── notifications/               # Anti-Doze reminders, low stock, Quick Crisis
│   ├── settings/                    # Local JSON preferences
│   ├── theme/                       # AMOLED tokens & Ultra-Dark Mode
│   └── utils/                       # Locale-aware formatting & haptic feedback
└── features/
    ├── home/                        # 1-Tap Home, active crisis banner, daily checklist
    ├── crises/                      # Calendar, history, crisis editor & quick tags
    ├── medications/                 # Preventive/acute management, schedules & stock
    └── reports/                     # Medical metrics, MOH alerts, A4 PDF & JSON backup
android/app/src/main/kotlin/app/dusk/dusk/
├── MainActivity.kt                  # MethodChannels (battery, SAF backup, Quick Crisis)
├── QuickCrisisWidgetProvider.kt     # Android 1-Tap Home Screen Widget
└── QuickCrisisTileService.kt        # Android 1-Tap Quick Settings Tile
```

## Installation (Android)

1. Open the **[Releases](https://github.com/Tacosknight/Dusk/releases/tag/v1.2.0)** page.
2. Download **`dusk-v1.2.0.apk`**.
3. Install the APK on your Android device (allow installation from unknown sources if prompted).

> [!TIP]
> For fastest access during an attack, add the **Dusk · 1-Tap Crisis** widget to your home screen or the **Dusk Crisis** tile to your Quick Settings panel, and exempt Dusk from battery optimization for reliable daily reminders.

## Development

### Prerequisites

| Tool | Version |
| --- | --- |
| Flutter SDK | `3.50+` (Dart `>=3.5.0 <4.0.0`) |
| Android SDK | API 24+ (compileSdk 37) |
| JDK | 17 |

### Quick Start

```bash
git clone https://github.com/Tacosknight/Dusk.git
cd Dusk
flutter pub get
```

### Common Commands

```bash
# Regenerate Drift and Riverpod files after editing tables/providers
dart run build_runner build

# Static analysis
flutter analyze

# Run full test suite (unit & widget tests)
flutter test

# Build release APK
flutter build apk --release
```

> [!NOTE]
> Dusk is a personal tracking tool meant to help prepare medical consultations. Calculated metrics (including indicative ICHD-3 medication overuse thresholds) are informational only and do not replace professional medical or neurological advice.
