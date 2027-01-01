# Pitchline Cricket Manager

A clean-room rebuild of a modern mobile cricket management app built with **Flutter (Material 3)**. All code, branding, fictional clubs, players, simulation formulas, and UI components are written completely from scratch — zero original source code or copyrighted assets are reused.

## Architecture

```
pitchline-cricket-manager/
├── android/                          # Thin Android Gradle Kotlin DSL host
│   ├── settings.gradle.kts
│   ├── build.gradle.kts
│   ├── gradle.properties
│   └── app/
│       ├── build.gradle.kts
│       └── src/main/
│           ├── AndroidManifest.xml
│           ├── kotlin/com/pitchline/cricketmanager/MainActivity.kt
│           └── res/values/styles.xml
├── lib/
│   ├── main.dart                     # App shell, navigation bar, theme wiring
│   ├── theme/pitchline_theme.dart    # Dark stadium Material 3 design tokens
│   ├── models/game_models.dart       # Immutable domain models + JSON codecs
│   ├── data/seed_data.dart           # Original fictional clubs, players & HQ data
│   ├── engine/
│   │   ├── match_engine.dart         # Headless ball-by-ball sim & DRS generator
│   │   └── auction_engine.dart       # Live bidding loop with AI rival clubs
│   ├── state/game_controller.dart    # ChangeNotifier store + versioned save JSON
│   ├── widgets/
│   │   ├── common_widgets.dart       # Reusable KPI cards, meters, headers
│   │   └── drs_review_sheet.dart     # CustomPainter 2D Ball Tracking & UltraEdge
│   └── screens/
│       ├── home_hub_screen.dart      # Hub dashboard, next fixture, inbox
│       ├── match_screen.dart         # Live Match Hub + playback controls
│       ├── squad_screen.dart         # Roster, roles, tactics, training
│       ├── hq_screen.dart            # Club HQ campus (Levels 1-5 upgrades)
│       ├── auction_screen.dart       # Auction Hall with live bidding
│       └── finances_screen.dart      # Budget breakdown & League Table
└── test/
    └── match_engine_test.dart        # Unit tests for headless match engine
```

## Key Features Implemented

- **Headless Ball-by-Ball Match Engine:** Supports T20/ODI/Test-ready rules with batting intent (`Defend`, `Balanced`, `Attack`), bowling plans (`Line & Length`, `Yorker`, `Short`, `Spin Trap`), wickets, extras, partnerships, and live commentary.
- **Full Match Playback Controls:** Play / Pause auto-simulation, speed selector (`1x`, `2x`, `4x`), step `Next Ball`, `Sim Over`, `Sim Innings`, and reset/new match.
- **Custom 2D DRS Review Modal:** Pure Flutter `CustomPainter` rendering of pitch trajectory, pitching/impact/wickets checks, and UltraEdge audio-spike graph with `OUT` / `NOT OUT` / `UMPIRE'S CALL` verdicts.
- **Club HQ Upgrades (Levels 1–5):** Stadium, Training Centre, Youth Academy, Medical Lab, and Commercial Hub with live cash and benefit previews.
- **Live Auction Hall:** Purse management, bid increments, AI rival counter-bids, pass/skip lot, and sold player ledger.
- **Squad Management & Tactics:** Role filters, form/fitness/morale bars, captain & keeper assignments, and quick recovery/training drills.
- **Versioned Local Save Format:** `pitchline.save.v1` JSON serialization persisted via `shared_preferences`.

## Building & Running on Android

> **Note:** This environment does not have the Flutter SDK, JDK, or Gradle installed locally, so the project is scaffolded cleanly for you to open and build in Android Studio / VS Code / CLI on your dev machine.

```bash
flutter pub get
flutter test
flutter run
# Production release APK
flutter build apk --release
```

## Clean-Room Notice

- No original code, identifiers, rosters, audio, or artwork from `in.divyansh.cricketcoach` were copied.
- No ad SDKs, tracking permissions, or billing gates are included; core gameplay works 100% offline.
