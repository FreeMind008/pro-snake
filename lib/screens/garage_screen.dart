import 'package:material_ui/material_ui.dart';
import '../config/brand.dart';
import '../data/levels_and_skins.dart';
import '../game/snake_painter.dart';
import '../services/sound_service.dart';
import '../services/storage_service.dart';

class GarageScreen extends StatelessWidget {
  const GarageScreen({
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
        final activeSkin = storage.selectedSkin;
        final activeTheme = storage.selectedTheme;
        final unlockedSkins = storage.unlockedSkins;
        final unlockedThemes = storage.unlockedThemes;

        return Scaffold(
          backgroundColor: BrandConfig.bgDark,
          appBar: AppBar(
            backgroundColor: BrandConfig.bgDark,
            foregroundColor: BrandConfig.textPrimary,
            title: const Text(
              'Skins & Themes',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Row(
                  children: [
                    const Icon(
                      Icons.monetization_on_rounded,
                      color: BrandConfig.gold,
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${storage.coins}',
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
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SNAKE SKINS',
                  style: TextStyle(
                    color: BrandConfig.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.08,
                  ),
                  itemCount: kSnakeSkins.length,
                  itemBuilder: (context, index) {
                    final skin = kSnakeSkins[index];
                    final unlocked = unlockedSkins.contains(skin.id);
                    final equipped = activeSkin.id == skin.id;

                    return Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: BrandConfig.bgCard,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: equipped
                              ? BrandConfig.emeraldBright
                              : BrandConfig.border,
                          width: equipped ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: CustomPaint(
                              painter: SkinPreviewPainter(
                                skin: skin,
                                theme: activeTheme,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            skin.name,
                            style: const TextStyle(
                              color: BrandConfig.textPrimary,
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          SizedBox(
                            height: 32,
                            child: FilledButton(
                              onPressed: () async {
                                sound.tap();
                                final ok = await storage.unlockSkin(skin);
                                if (!ok && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Need ${skin.cost} coins to unlock ${skin.name}.',
                                      ),
                                    ),
                                  );
                                }
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: equipped
                                    ? BrandConfig.emeraldBright
                                    : (unlocked
                                        ? const Color(0xFF1E293B)
                                        : BrandConfig.gold),
                                foregroundColor: equipped || !unlocked
                                    ? const Color(0xFF07130E)
                                    : BrandConfig.textPrimary,
                                padding: EdgeInsets.zero,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: Text(
                                equipped
                                    ? 'EQUIPPED'
                                    : (unlocked ? 'EQUIP' : '${skin.cost} COINS'),
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
                const Text(
                  'ARENA THEMES',
                  style: TextStyle(
                    color: BrandConfig.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 10),
                ...kArenaThemes.map((theme) {
                  final unlocked = unlockedThemes.contains(theme.id);
                  final equipped = activeTheme.id == theme.id;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: BrandConfig.bgCard,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: equipped ? theme.outerGlow : BrandConfig.border,
                        width: equipped ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 44,
                          decoration: BoxDecoration(
                            color: theme.boardDark,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: theme.wallBorder, width: 2),
                          ),
                          child: Center(
                            child: Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: theme.wallFill,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: theme.wallBorder),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            theme.name,
                            style: const TextStyle(
                              color: BrandConfig.textPrimary,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        FilledButton(
                          onPressed: () async {
                            sound.tap();
                            final ok = await storage.unlockTheme(theme);
                            if (!ok && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Need ${theme.cost} coins to unlock ${theme.name}.',
                                  ),
                                ),
                              );
                            }
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: equipped
                                ? BrandConfig.emeraldBright
                                : (unlocked
                                    ? const Color(0xFF1E293B)
                                    : BrandConfig.gold),
                            foregroundColor: equipped || !unlocked
                                ? const Color(0xFF07130E)
                                : BrandConfig.textPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            equipped
                                ? 'ACTIVE'
                                : (unlocked ? 'USE' : '${theme.cost}'),
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }
}
