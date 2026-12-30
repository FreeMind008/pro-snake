import 'package:material_ui/material_ui.dart';
import '../config/brand.dart';
import '../data/levels_and_skins.dart';
import '../models/game_models.dart';
import '../services/sound_service.dart';
import '../services/storage_service.dart';
import 'game_screen.dart';

class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({
    super.key,
    required this.storage,
    required this.sound,
  });

  final StorageService storage;
  final SoundService sound;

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
              'Challenge Missions',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Row(
                  children: [
                    const Icon(Icons.star_rounded, color: BrandConfig.gold, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      '${storage.totalStars}/${storage.maxPossibleStars}',
                      style: const TextStyle(
                        color: BrandConfig.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          body: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: kChallengeMissions.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final m = kChallengeMissions[index];
              final stars = storage.missionStars(m.id);
              final prevUnlocked = index == 0 ||
                  storage.missionStars(kChallengeMissions[index - 1].id) > 0;

              return Material(
                color: prevUnlocked ? BrandConfig.bgCard : BrandConfig.bgSurface,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: prevUnlocked
                      ? () {
                          sound.tap();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => GameScreen(
                                storage: storage,
                                sound: sound,
                                mode: GameMode.challenge,
                                mission: m,
                              ),
                            ),
                          );
                        }
                      : null,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: stars > 0
                            ? BrandConfig.gold.withValues(alpha: 0.45)
                            : BrandConfig.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: prevUnlocked
                                ? BrandConfig.coral.withValues(alpha: 0.16)
                                : const Color(0xFF1E293B),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          alignment: Alignment.center,
                          child: prevUnlocked
                              ? Text(
                                  '${m.number}',
                                  style: const TextStyle(
                                    color: BrandConfig.coral,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w900,
                                  ),
                                )
                              : const Icon(
                                  Icons.lock_rounded,
                                  color: BrandConfig.textSecondary,
                                  size: 20,
                                ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      m.title,
                                      style: TextStyle(
                                        color: prevUnlocked
                                            ? BrandConfig.textPrimary
                                            : BrandConfig.textSecondary,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: List.generate(
                                      3,
                                      (i) => Icon(
                                        Icons.star_rounded,
                                        size: 18,
                                        color: i < stars
                                            ? BrandConfig.gold
                                            : const Color(0xFF334155),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                m.description,
                                style: const TextStyle(
                                  color: BrandConfig.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 8,
                                children: [
                                  _Tag(
                                    icon: Icons.apple_rounded,
                                    label: '${m.targetApples} apples',
                                  ),
                                  if (m.timeLimitSeconds != null)
                                    _Tag(
                                      icon: Icons.timer_outlined,
                                      label: '${m.timeLimitSeconds}s',
                                    ),
                                  _Tag(
                                    icon: Icons.monetization_on_outlined,
                                    label: '+${m.coinReward}',
                                  ),
                                  if (m.wrapWalls)
                                    const _Tag(
                                      icon: Icons.sync_alt_rounded,
                                      label: 'Portal',
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: BrandConfig.emeraldBright),
        const SizedBox(width: 3),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFFCBD5E1),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
