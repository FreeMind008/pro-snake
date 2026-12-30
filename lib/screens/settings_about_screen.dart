import 'package:material_ui/material_ui.dart';
import '../config/brand.dart';
import '../models/game_models.dart';
import '../services/sound_service.dart';
import '../services/storage_service.dart';

class SettingsAboutScreen extends StatelessWidget {
  const SettingsAboutScreen({
    super.key,
    required this.storage,
    required this.sound,
  });

  final StorageService storage;
  final SoundService sound;

  void _showPrivacyDialog(BuildContext context) {
    sound.tap();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: BrandConfig.bgCard,
        title: const Text(
          'Privacy Policy',
          style: TextStyle(
            color: BrandConfig.textPrimary,
            fontWeight: FontWeight.w900,
          ),
        ),
        content: const SingleChildScrollView(
          child: Text(
            BrandConfig.privacyPolicyText,
            style: TextStyle(
              color: Color(0xFFCBD5E1),
              fontSize: 12.5,
              height: 1.45,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('CLOSE'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    sound.tap();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: BrandConfig.bgCard,
        title: const Text(
          'Reset Progress?',
          style: TextStyle(color: BrandConfig.textPrimary),
        ),
        content: const Text(
          'This clears all high scores, coins, unlocked skins, themes, and mission stars stored on this device.',
          style: TextStyle(color: BrandConfig.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('CANCEL'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: BrandConfig.coral),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('RESET'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await storage.resetAll();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All local progress cleared.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: storage,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: BrandConfig.bgDark,
          appBar: AppBar(
            backgroundColor: BrandConfig.bgDark,
            foregroundColor: BrandConfig.textPrimary,
            title: const Text(
              'Settings & About',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              // Brand Identity Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: BrandConfig.emeraldBright.withValues(alpha: 0.35),
                  ),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0E292A), BrandConfig.bgCard],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(
                        'assets/images/app_icon.png',
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            BrandConfig.brandBadge,
                            style: TextStyle(
                              color: BrandConfig.emeraldBright,
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.8,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            BrandConfig.appName,
                            style: TextStyle(
                              color: BrandConfig.textPrimary,
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            'v${BrandConfig.appVersion}  •  100% Offline',
                            style: TextStyle(
                              color: BrandConfig.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),
              _sectionLabel('GAMEPLAY'),
              _card(
                Column(
                  children: [
                    SwitchListTile(
                      value: storage.soundEnabled,
                      onChanged: (v) {
                        storage.setSoundEnabled(v);
                        if (v) sound.tap();
                      },
                      title: const Text('Sound Effects'),
                      subtitle: const Text('Arcade audio cues & chimes'),
                      activeThumbColor: BrandConfig.emeraldBright,
                    ),
                    const Divider(height: 1, color: BrandConfig.border),
                    SwitchListTile(
                      value: storage.hapticsEnabled,
                      onChanged: (v) => storage.setHapticsEnabled(v),
                      title: const Text('Haptic Feedback'),
                      subtitle: const Text('Subtle vibration on bites & hits'),
                      activeThumbColor: BrandConfig.emeraldBright,
                    ),
                    const Divider(height: 1, color: BrandConfig.border),
                    SwitchListTile(
                      value: storage.wrapClassic,
                      onChanged: (v) => storage.setWrapClassic(v),
                      title: const Text('Portal Walls (Classic Mode)'),
                      subtitle: const Text('Wrap across opposite screen edges'),
                      activeThumbColor: BrandConfig.cyan,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),
              _sectionLabel('CONTROLS & SPEED'),
              _card(
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Control Style',
                        style: TextStyle(
                          color: BrandConfig.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: ControlMode.values.map((m) {
                          final selected = storage.controlMode == m;
                          return ChoiceChip(
                            label: Text(m.label),
                            selected: selected,
                            selectedColor: BrandConfig.emeraldBright,
                            labelStyle: TextStyle(
                              color: selected
                                  ? const Color(0xFF04221B)
                                  : BrandConfig.textPrimary,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                            onSelected: (_) {
                              sound.tap();
                              storage.setControlMode(m);
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Game Speed',
                        style: TextStyle(
                          color: BrandConfig.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: SpeedTier.values.map((s) {
                          final selected = storage.speedTier == s;
                          return ChoiceChip(
                            label: Text(s.label),
                            selected: selected,
                            selectedColor: BrandConfig.gold,
                            labelStyle: TextStyle(
                              color: selected
                                  ? const Color(0xFF1F1600)
                                  : BrandConfig.textPrimary,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                            onSelected: (_) {
                              sound.tap();
                              storage.setSpeedTier(s);
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),
              _sectionLabel('PRODREEMS & LEGAL'),
              _card(
                Column(
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.privacy_tip_outlined,
                        color: BrandConfig.emeraldBright,
                      ),
                      title: const Text('Privacy Policy'),
                      subtitle: const Text('No ads, no tracking, 100% offline'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _showPrivacyDialog(context),
                    ),
                    const Divider(height: 1, color: BrandConfig.border),
                    const ListTile(
                      leading: Icon(
                        Icons.mail_outline_rounded,
                        color: BrandConfig.cyan,
                      ),
                      title: Text('Support & Feedback'),
                      subtitle: Text(BrandConfig.contactEmail),
                    ),
                    const Divider(height: 1, color: BrandConfig.border),
                    const ListTile(
                      leading: Icon(
                        Icons.language_rounded,
                        color: BrandConfig.gold,
                      ),
                      title: Text('Brand Website'),
                      subtitle: Text(BrandConfig.websiteUrl),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),
              _card(
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline_rounded,
                    color: BrandConfig.coral,
                  ),
                  title: const Text(
                    'Reset All Progress',
                    style: TextStyle(color: BrandConfig.coral),
                  ),
                  subtitle: const Text('Clears scores, coins, skins & stars'),
                  onTap: () => _confirmReset(context),
                ),
              ),

              const SizedBox(height: 18),
              const Text(
                BrandConfig.copyrightLine,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(
          text,
          style: const TextStyle(
            color: BrandConfig.textSecondary,
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
          ),
        ),
      );

  Widget _card(Widget child) => Container(
        decoration: BoxDecoration(
          color: BrandConfig.bgCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: BrandConfig.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: child,
      );
}
