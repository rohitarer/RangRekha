# RangRekha: Rangoli Puzzle

Brand name: RangRekha
Search keyword: Rangoli
Category signal: Puzzle

# Project Structure
rangoli/
│
├── assets/
│   ├── images/
│   │   ├── branding/
│   │   │   ├── rr_app_icon.png
│   │   │   ├── rr_adaptive_android_icon.png
│   │   │   ├── rr_monochrom_icon.png
│   │   │   ├── rr_favicon.png
│   │   │   ├── rr_logo_mark.png
│   │   │   ├── rr_wordmark.png
│   │   │   └── rr_full_logo_lockup.png
│   │   │
│   │   ├── backgrounds/
│   │   ├── ui/
│   │   └── rangoli/
│   │       ├── references/
│   │       └── thumbnails/
│   │
│   ├── audio/
│   │   ├── music/
│   │   └── sfx/
│   │
│   └── animations/
│
├── lib/
│   │
│   ├── main.dart
│   │
│   ├── app/
│   │   ├── rangoli_app.dart
│   │   ├── app_routes.dart
│   │   └── app_theme.dart
│   │
│   ├── core/
│   │   ├── constants/
│   │   │   ├── app_colors.dart
│   │   │   ├── app_sizes.dart
│   │   │   └── game_constants.dart
│   │   │
│   │   ├── utils/
│   │   │   ├── geometry_utils.dart
│   │   │   └── extensions.dart
│   │   │
│   │   └── services/
│   │       ├── storage_service.dart
│   │       ├── audio_service.dart
│   │       └── haptic_service.dart
│   │
│   ├── models/
│   │   ├── rangoli_level.dart
│   │   ├── rangoli_path.dart
│   │   ├── rangoli_dot.dart
│   │   ├── player_progress.dart
│   │   └── game_settings.dart
│   │
│   ├── data/
│   │   ├── level_repository.dart
│   │   └── levels/
|   |       |-- level_data_helpers.dart
│   │       ├── levels_001_020.dart
│   │       ├── levels_021_040.dart
│   │       ├── levels_041_060.dart
│   │       ├── levels_061_080.dart
│   │       └── levels_081_100.dart
│   │
│   ├── game/
│   │   ├── rangoli_game.dart
│   │   │
│   │   ├── components/
│   │   │   ├── dot_component.dart
│   │   │   ├── stroke_component.dart
│   │   │   └── rangoli_board.dart
│   │   │
│   │   ├── controllers/
│   │   │   ├── drawing_controller.dart
│   │   │   ├── level_controller.dart
│   │   │   └── validation_controller.dart
│   │   │
│   │   ├── systems/
│   │   │   ├── snapping_system.dart
│   │   │   ├── path_validation_system.dart
│   │   │   └── scoring_system.dart
│   │   │
│   │   └── effects/
│   │       ├── powder_effect.dart
│   │       ├── completion_effect.dart
│   │       └── celebration_effect.dart
│   │
│   ├── screens/
│   │   ├── splash/
│   │   │   └── splash_screen.dart
│   │   │
│   │   ├── home/
│   │   │   └── home_screen.dart
│   │   │
│   │   ├── levels/
│   │   │   └── level_map_screen.dart
│   │   │
│   │   ├── gameplay/
│   │   │   └── gameplay_screen.dart
│   │   │
│   │   └── settings/
│   │       └── settings_screen.dart
│   │
│   ├── widgets/
│   │   ├── game_button.dart
│   │   ├── star_rating.dart
│   │   ├── level_button.dart
│   │   ├── coin_counter.dart
│   │   ├── reference_card.dart
│   │   └── level_complete_dialog.dart
│   │
│   └── state/
│       ├── progress_controller.dart
│       └── settings_controller.dart
│
├── test/
│   ├── drawing/
│   ├── validation/
│   └── levels/
│
└── pubspec.yaml



### Core screens

1. **Splash Screen**

   * Logo
   * Rangoli animation
   * Quick transition to Home

2. **Home Screen**

   * Big `PLAY`
   * Current level
   * Stars / coins
   * Daily challenge later
   * Settings
   * Beautiful Indian aesthetic background

3. **Level Map Screen**

   * Levels 1–100
   * Curved progression path
   * Locked/unlocked/completed states
   * 1–3 stars
   * Regional Rangoli thumbnails
   * Difficulty visually increases

4. **Gameplay Screen** ⭐ Most important

   * Level number
   * Reference Rangoli
   * Dot board
   * Drawing area
   * Hint button
   * Progress indicator
   * Restart/pause

5. **Coloring Stage**
   After drawing is complete:

   * Finished outline
   * Color palette
   * Tap regions to fill
   * Reference still visible

6. **Level Complete Screen**

   * Finished Rangoli animated beautifully
   * 1–3 stars
   * Accuracy/score
   * Coins earned
   * `Next Level`
   * `Replay`
   * **Download Rangoli — Watch Ad**
   * Share button

7. **Hint Dialog**

   * Small free/basic clue if appropriate
   * `Watch Ad → Show Hint`

8. **Pause Screen**

   * Resume
   * Restart
   * Sound
   * Exit to levels

9. **Settings Screen**

   * Music
   * Sound effects
   * Haptics
   * Language later
   * Privacy policy
   * Reset progress

### Retention screens — later

10. **Daily Rangoli**
11. **Achievements / Badges**
12. **Rangoli Collection**
13. **Festival / Seasonal Packs**

My recommendation: **V1 only needs screens 1–9.**

And before we write code, we should go through them **one by one visually**, starting with the **Home Screen**, because that establishes the entire game's design language.


# Color theme I’d choose

Updated final palette I’d lock:

Primary Purple — #4A2B8C
Deep Purple — #2B0B63
Warm Magenta — #D94C8E
Turmeric Gold — #F6B73C
Coral / Vermilion — #F06A4D
Teal Accent — #20C7C9
Warm Ivory Background — #FFF7E8
Dark Text — #2B2238
Soft Surface / Card — #FFFDFC
Muted Text — #776D82

Usage:

Purple = main brand / primary buttons / headers
Gold = rewards / stars / important highlights
Magenta + coral = active states / celebrations
Teal = secondary accent / progress / alternate highlights
Ivory = main app background
Dark text = readable content text


# app icons

For RangRekha, I’d lock these brand assets before screens:

Primary App Icon
Purple rounded square + simple Rangoli/kolam symbol.
Used on Play Store and phone home screen.

Adaptive Android Icon
Same symbol split into:
foreground symbol
background color/shape
So Android can crop it into circle, squircle, etc.

Monochrome Icon
One-color version of the symbol for Android themed icons.

Logo Mark
Just the RangRekha symbol, without square background.
Used inside splash screen, menus, loading screens.

Wordmark
RangRekha text only.
Used on splash/home/store graphics.

Full Logo Lockup
Symbol + RangRekha + small Rangoli Puzzle.
Used mainly for splash screen and marketing.

Small/Favicon Version
Ultra-simple symbol with fewer dots/details for tiny sizes.


rangoli_fill_region.dart — canonical fill-region geometry
update rangoli_level.dart — add material style, palette, fill regions
coloring_controller.dart — selected color, filled regions, correctness
rangoli_fill_component.dart — Flame rendering + tap detection
update rangoli_board.dart — drawing phase → coloring phase
update gameplay_screen.dart — color palette UI
completion logic — level completes after required coloring