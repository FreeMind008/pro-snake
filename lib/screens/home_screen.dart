import 'package:material_ui/material_ui.dart';
import '../config/brand.dart';
import '../models/game_models.dart';
import '../services/sound_service.dart';
import '../services/storage_service.dart';
import 'challenges_screen.dart';
import 'game_screen.dart';
import 'garage_screen.dart';
import 'settings_about_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.storage,
    required this.sound,
  });

  final StorageService storage;
  final SoundService sound;

  void _openMode(BuildContext context, GameMode mode) {
    sound.tap();
    if (mode == GameMode.challenge) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ChallengesScreen(storage: storage, sound: sound),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GameScreen(
          storage: storage,
          sound: sound,
          mode: mode,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: storage,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: BrandConfig.bgDark,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top brand & counters bar
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: BrandConfig.emeraldBright.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: BrandConfig.emeraldBright.withValues(alpha: 0.45),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.bolt_rounded,
                              size: 14,
                              color: BrandConfig.emeraldBright,
                            ),
                            SizedBox(width: 4),
                            Text(
                              BrandConfig.brandBadge,
                              style: TextStyle(
                                color: BrandConfig.emeraldBright,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      _StatPill(
                        icon: Icons.monetization_on_rounded,
                        color: BrandConfig.gold,
                        value: '${storage.coins}',
                      ),
                      const SizedBox(width: 8),
                      _StatPill(
                        icon: Icons.star_rounded,
                        color: BrandConfig.cyan,
                        value: '${storage.totalStars}/${storage.maxPossibleStars}',
                      ),
                      const SizedBox(width: 6),
                      IconButton(
                        tooltip: 'Settings & About',
                        onPressed: () {
                          sound.tap();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => SettingsAboutScreen(
                                storage: storage,
                                sound: sound,
                              ),
                            ),
                          );
                        },
                        style: IconButton.styleFrom(
                          backgroundColor: BrandConfig.bgCard,
                          foregroundColor: BrandConfig.textPrimary,
                        ),
                        icon: const Icon(Icons.settings_rounded, size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Hero Banner Card
                  ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: SizedBox(
                      height: 218,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            'assets/images/hero_banner.png',
                            fit: BoxFit.cover,
                            alignment: Alignment.centerRight,
                          ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [
                                  const Color(0xFF060B14).withValues(alpha: 0.96),
                                  const Color(0xFF060B14).withValues(alpha: 0.72),
                                  Colors.transparent,
                                ],
                                stops: const [0.0, 0.48, 1.0],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 16,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'PRO SNAKE',
                                  style: TextStyle(
                                    color: BrandConfig.textPrimary,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                    height: 1.0,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                                const Text(
                                  'CHALLENGE',
                                  style: TextStyle(
                                    color: BrandConfig.gold,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    height: 1.1,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  '100% Offline Arcade\nby ProDreems',
                                  style: TextStyle(
                                    color: Color(0xFFCBD5E1),
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    height: 1.25,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                FilledButton.icon(
                                  onPressed: () => _openMode(context, GameMode.obstacles),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: BrandConfig.emeraldBright,
                                    foregroundColor: const Color(0xFF04221B),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 10,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  icon: const Icon(Icons.play_arrow_rounded, size: 22),
                                  label: const Text(
                                    'PLAY NOW',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                  const Text(
                    'GAME MODES',
                    style: TextStyle(
                      color: BrandConfig.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.6,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 2x2 Mode Grid
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.12,
                    children: GameMode.values.map((mode) {
                      final best = storage.bestScore(mode);
                      return _ModeCard(
                        mode: mode,
                        bestLabel: mode == GameMode.challenge
                            ? '${storage.totalStars}/${storage.maxPossibleStars} ★'
                            : 'Best: $best',
                        onTap: () => _openMode(context, mode),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 16),

                  // Quick Action Cards
                  Row(
                    children: [
                      Expanded(
                        child: _QuickTile(
                          icon: Icons.palette_rounded,
                          accent: BrandConfig.emeraldBright,
                          title: 'Skins & Themes',
                          subtitle: storage.selectedSkin.name,
                          onTap: () {
                            sound.tap();
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => GarageScreen(
                                  storage: storage,
                                  sound: sound,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickTile(
                          icon: Icons.info_outline_rounded,
                          accent: BrandConfig.gold,
                          title: BrandConfig.brandName,
                          subtitle: 'Brand & Privacy',
                          onTap: () {
                            sound.tap();
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => SettingsAboutScreen(
                                  storage: storage,
                                  sound: sound,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // Compact stats footer
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: BrandConfig.bgSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: BrandConfig.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _MiniMetric(label: 'GAMES', value: '${storage.gamesPlayed}'),
                        _Divider(),
                        _MiniMetric(label: 'APPLES', value: '${storage.totalApples}'),
                        _Divider(),
                        _MiniMetric(label: 'MAX STAGE', value: '${storage.maxObstacleStage}'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                  const Text(
                    BrandConfig.copyrightLine,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.icon,
    required this.color,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: BrandConfig.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: BrandConfig.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 4),
          Text(
            value,
            style: const TextStyle(
              color: BrandConfig.textPrimary,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.mode,
    required this.bestLabel,
    required this.onTap,
  });

  final GameMode mode;
  final String bestLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: BrandConfig.bgCard,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: mode.accent.withValues(alpha: 0.30)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                mode.accent.withValues(alpha: 0.14),
                BrandConfig.bgCard,
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: mode.accent.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(mode.icon, color: mode.accent, size: 22),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 13,
                    color: mode.accent.withValues(alpha: 0.8),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mode.title,
                    style: const TextStyle(
                      color: BrandConfig.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    mode.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: BrandConfig.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    bestLabel,
                    style: TextStyle(
                      color: mode.accent,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: BrandConfig.bgCard,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: BrandConfig.border),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: accent, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: BrandConfig.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: BrandConfig.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: BrandConfig.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: BrandConfig.textSecondary,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.0,
          ),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        width: 1,
        height: 26,
        color: BrandConfig.border,
      );
}
