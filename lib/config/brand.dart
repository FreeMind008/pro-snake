import 'package:material_ui/material_ui.dart';

/// Central brand configuration for ProDreems.
/// Update contactEmail and websiteUrl before uploading to Google Play Console.
class BrandConfig {
  BrandConfig._();

  static const String brandName = 'ProDreems';
  static const String brandBadge = 'PRODREEMS';
  static const String brandTagline = 'Crafted with passion by ProDreems';
  static const String appName = 'Pro Snake Challenge';
  static const String appShortName = 'Pro Snake';
  static const String appVersion = '1.0.0';
  static const String packageId = 'com.prodreems.pro_snake';

  // TODO: Update these with your official ProDreems support details before publishing.
  static const String contactEmail = 'support@prodreems.com';
  static const String websiteUrl = 'https://prodreems.com';
  static const String copyrightLine = '© 2026 ProDreems. All rights reserved.';

  // Core arcade palette
  static const Color bgDark = Color(0xFF070C14);
  static const Color bgSurface = Color(0xFF0F1726);
  static const Color bgCard = Color(0xFF142033);
  static const Color border = Color(0xFF22324A);
  static const Color emerald = Color(0xFF10B981);
  static const Color emeraldBright = Color(0xFF34D399);
  static const Color gold = Color(0xFFFACC15);
  static const Color cyan = Color(0xFF22D3EE);
  static const Color coral = Color(0xFFFB7185);
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);

  static const String privacyPolicyText = '''
Privacy Policy — Pro Snake Challenge by ProDreems

Effective Date: December 30, 2026

ProDreems ("we", "our", or "us") built Pro Snake Challenge as a 100% offline mobile arcade game.

1. Data Collection
We do NOT collect, transmit, sell, or share any personal information. The app does not require sign-in, does not use analytics trackers, does not contain third-party ad SDKs, and does not access your contacts, camera, microphone, location, or files.

2. Local Storage Only
Game progress — including high scores, coins, unlocked snake skins, arena themes, mission stars, and sound/control preferences — is stored solely on your device using Android local storage (SharedPreferences). You can clear this data at any time from Settings → Reset Progress or by clearing app storage in Android settings.

3. Internet Permissions
Pro Snake Challenge is designed to run completely offline without requesting internet access.

4. Children's Privacy
Because no personal information is collected, the game is safe for players of all ages.

5. Changes to This Policy
If future updates introduce online features, this Privacy Policy will be updated inside the app and on our Play Store listing before release.

6. Contact
If you have questions about this Privacy Policy, contact ProDreems at:
$contactEmail
''';
}
