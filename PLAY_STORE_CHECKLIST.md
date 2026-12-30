# Google Play Store Publishing Checklist — Pro Snake Challenge (ProDreems)

## 1. Update Brand Contact Info
Edit [`lib/config/brand.dart`](lib/config/brand.dart) and [`PRIVACY_POLICY.md`](PRIVACY_POLICY.md):
- `contactEmail` → your real ProDreems support email
- `websiteUrl` → your real website / GitHub Pages URL

## 2. Create Your Upload Keystore (Run Locally — Keep Safe!)
```bash
chmod +x android/create-keystore.sh
./android/create-keystore.sh
cp android/key.properties.example android/key.properties
# Edit android/key.properties with your real passwords
```
> **Important:** Back up `android/upload-keystore.jks` securely. Never commit it or `android/key.properties` to Git.

## 3. Build Play Store Release App Bundle (`.aab`)
```bash
flutter clean
flutter pub get
flutter build appbundle --release
```
Upload file generated at:
`build/app/outputs/bundle/release/app-release.aab`

For sideload testing on an Android phone:
```bash
flutter build apk --release
```
Output: `build/app/outputs/apk/release/app-release.apk`

## 4. Store Listing Assets Included in Repo
- **App Icon (512×512 PNG):** `store_assets/play_store_icon_512.png`
- **Feature Graphic (1024×500 PNG):** `store_assets/feature_graphic_1024x500.png`
- **Phone Screenshots:** Capture 4–6 screenshots from a real device/emulator (Home, Classic, Obstacles, Time Attack, Challenges, Skins Garage)

## 5. Suggested Play Store Copy
- **App Name:** `Pro Snake Challenge`
- **Short Description (≤80 chars):**  
  `Classic, Obstacles, Time Attack & 10 Missions — 100% offline arcade by ProDreems`
- **Category:** Game → Arcade
- **Full Description:**  
  > **Pro Snake Challenge** by **ProDreems** brings the timeless snake arcade into a sleek, fast, 100% offline mobile experience.  
  >  
  > **4 Action-Packed Game Modes:**  
  > • **Classic** — Pure endless arcade with optional Portal Walls  
  > • **Obstacles** — 8 escalating handcrafted wall arenas  
  > • **Time Attack** — 90-second rush with combos & +5s Time Orbs  
  > • **Challenge** — 10 missions with 1–3 star mastery rewards  
  >  
  > **Power-Ups & Customization:**  
  > • Golden Apples (3× points), Shield, Slow-Mo, Magnet & Shrink  
  > • Unlock 6 sleek Snake Skins & 3 Arena Themes with coins earned in-game  
  > • Responsive Swipe + optional on-screen D-Pad controls  
  > • Synthesized arcade sound effects & haptic feedback  
  > • Zero ads, zero tracking, 100% offline!

## 6. Play Console Declarations
- **Privacy Policy URL:** Host `PRIVACY_POLICY.md` (e.g., via GitHub Pages or your website)
- **Data Safety:** Select **"No data collected or shared"**
- **Ads:** Select **"No, my app does not contain ads"**
- **Content Rating:** Complete the IARC questionnaire (no violence/IAP/UGC → typically Everyone / PEGI 3)
- **Target Audience:** General audience (All ages)
- **Testing Track:** Start with **Internal testing** → **Closed testing** (Google Play requires 12+ opted-in testers for 14 days on new personal developer accounts) → **Production**
