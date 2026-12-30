# Pro Snake Challenge — by ProDreems

A sleek, 100% offline mobile arcade snake game built with **Flutter** and ready for **Google Play Store** publishing (`com.prodreems.pro_snake`).

## Features
- **ProDreems Branding:** Animated splash screen, hero banner, board watermark, brand card, and built-in offline Privacy Policy viewer.
- **4 Game Modes:**
  1. **Classic** — Endless run with toggleable Portal Walls (edge wrap)
  2. **Obstacles** — 8 escalating handcrafted wall arenas
  3. **Time Attack** — 90-second rush with combo multipliers & `+5s` Time Orbs
  4. **Challenge** — 10 progressive missions with 1–3 star ratings
- **Power-Ups:** Golden Apple (3× points), Shield (saves 1 crash), Slow-Mo, Magnet, Shrink, Time Orb.
- **Customization:** 6 Snake Skins & 3 Arena Themes unlocked purely with in-game coins.
- **Controls:** Smooth swipe steering with 2-move input queue (prevents accidental 180° crashes) + optional on-screen D-Pad + keyboard arrows/WASD.
- **Audio & Haptics:** Original synthesized WAV sound effects + subtle haptic feedback.
- **100% Offline & Private:** No ads, no tracking, no internet permission required. All progress saved locally via `shared_preferences`.

## Play Store Assets
- `store_assets/play_store_icon_512.png` (512×512 full-bleed PNG)
- `store_assets/feature_graphic_1024x500.png` (1024×500 PNG)
- `PRIVACY_POLICY.md`
- `PLAY_STORE_CHECKLIST.md`

## Build & Run
```bash
flutter pub get
flutter test
flutter build apk --release        # Sideload test APK
flutter build appbundle --release  # Google Play Store AAB
```
See [`PLAY_STORE_CHECKLIST.md`](PLAY_STORE_CHECKLIST.md) for signing keystore setup and Play Console submission steps.
