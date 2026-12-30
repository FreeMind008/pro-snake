import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/levels_and_skins.dart';
import '../models/game_models.dart';

class StorageService extends ChangeNotifier {
  StorageService._(this._prefs);

  final SharedPreferences _prefs;

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService._(prefs);
  }

  static const _kCoins = 'coins';
  static const _kBestPrefix = 'best_';
  static const _kSkin = 'selected_skin';
  static const _kTheme = 'selected_theme';
  static const _kUnlockedSkins = 'unlocked_skins';
  static const _kUnlockedThemes = 'unlocked_themes';
  static const _kSound = 'sound_enabled';
  static const _kHaptics = 'haptics_enabled';
  static const _kWrapClassic = 'wrap_classic';
  static const _kControlMode = 'control_mode';
  static const _kSpeedTier = 'speed_tier';
  static const _kObstacleStage = 'max_obstacle_stage';
  static const _kMissionStarsPrefix = 'mission_stars_';
  static const _kTotalApples = 'total_apples';
  static const _kGamesPlayed = 'games_played';

  int get coins => _prefs.getInt(_kCoins) ?? 0;
  int get totalApples => _prefs.getInt(_kTotalApples) ?? 0;
  int get gamesPlayed => _prefs.getInt(_kGamesPlayed) ?? 0;
  int get maxObstacleStage => _prefs.getInt(_kObstacleStage) ?? 1;

  bool get soundEnabled => _prefs.getBool(_kSound) ?? true;
  bool get hapticsEnabled => _prefs.getBool(_kHaptics) ?? true;
  bool get wrapClassic => _prefs.getBool(_kWrapClassic) ?? false;

  ControlMode get controlMode {
    final idx = _prefs.getInt(_kControlMode) ?? 0;
    return ControlMode.values[idx.clamp(0, ControlMode.values.length - 1)];
  }

  SpeedTier get speedTier {
    final idx = _prefs.getInt(_kSpeedTier) ?? 1;
    return SpeedTier.values[idx.clamp(0, SpeedTier.values.length - 1)];
  }

  int bestScore(GameMode mode) => _prefs.getInt('$_kBestPrefix${mode.id}') ?? 0;

  String get selectedSkinId => _prefs.getString(_kSkin) ?? 'emerald';
  String get selectedThemeId => _prefs.getString(_kTheme) ?? 'obsidian';

  SnakeSkin get selectedSkin => kSnakeSkins.firstWhere(
        (s) => s.id == selectedSkinId,
        orElse: () => kSnakeSkins.first,
      );

  ArenaTheme get selectedTheme => kArenaThemes.firstWhere(
        (t) => t.id == selectedThemeId,
        orElse: () => kArenaThemes.first,
      );

  Set<String> get unlockedSkins {
    final list = _prefs.getStringList(_kUnlockedSkins) ?? const ['emerald'];
    return {...list, 'emerald'};
  }

  Set<String> get unlockedThemes {
    final list = _prefs.getStringList(_kUnlockedThemes) ?? const ['obsidian'];
    return {...list, 'obsidian'};
  }

  int missionStars(String missionId) =>
      _prefs.getInt('$_kMissionStarsPrefix$missionId') ?? 0;

  int get totalStars => kChallengeMissions.fold<int>(
        0,
        (sum, m) => sum + missionStars(m.id),
      );

  int get maxPossibleStars => kChallengeMissions.length * 3;

  Future<bool> recordRun({
    required GameMode mode,
    required int score,
    required int applesEaten,
    required int coinsEarned,
    int? obstacleStageReached,
  }) async {
    final prevBest = bestScore(mode);
    final isNewBest = score > prevBest;
    if (isNewBest) {
      await _prefs.setInt('$_kBestPrefix${mode.id}', score);
    }
    await _prefs.setInt(_kCoins, coins + coinsEarned);
    await _prefs.setInt(_kTotalApples, totalApples + applesEaten);
    await _prefs.setInt(_kGamesPlayed, gamesPlayed + 1);
    if (obstacleStageReached != null && obstacleStageReached > maxObstacleStage) {
      await _prefs.setInt(_kObstacleStage, obstacleStageReached);
    }
    notifyListeners();
    return isNewBest;
  }

  Future<void> recordMissionClear({
    required ChallengeMission mission,
    required int stars,
    required int score,
    required int bonusCoins,
  }) async {
    final prevStars = missionStars(mission.id);
    if (stars > prevStars) {
      await _prefs.setInt('$_kMissionStarsPrefix${mission.id}', stars);
    }
    final prevBest = bestScore(GameMode.challenge);
    if (score > prevBest) {
      await _prefs.setInt('$_kBestPrefix${GameMode.challenge.id}', score);
    }
    await _prefs.setInt(_kCoins, coins + bonusCoins);
    notifyListeners();
  }

  Future<bool> unlockSkin(SnakeSkin skin) async {
    if (unlockedSkins.contains(skin.id)) {
      await selectSkin(skin.id);
      return true;
    }
    if (coins < skin.cost) return false;
    await _prefs.setInt(_kCoins, coins - skin.cost);
    final updated = {...unlockedSkins, skin.id}.toList();
    await _prefs.setStringList(_kUnlockedSkins, updated);
    await _prefs.setString(_kSkin, skin.id);
    notifyListeners();
    return true;
  }

  Future<void> selectSkin(String id) async {
    await _prefs.setString(_kSkin, id);
    notifyListeners();
  }

  Future<bool> unlockTheme(ArenaTheme theme) async {
    if (unlockedThemes.contains(theme.id)) {
      await selectTheme(theme.id);
      return true;
    }
    if (coins < theme.cost) return false;
    await _prefs.setInt(_kCoins, coins - theme.cost);
    final updated = {...unlockedThemes, theme.id}.toList();
    await _prefs.setStringList(_kUnlockedThemes, updated);
    await _prefs.setString(_kTheme, theme.id);
    notifyListeners();
    return true;
  }

  Future<void> selectTheme(String id) async {
    await _prefs.setString(_kTheme, id);
    notifyListeners();
  }

  Future<void> setSoundEnabled(bool v) async {
    await _prefs.setBool(_kSound, v);
    notifyListeners();
  }

  Future<void> setHapticsEnabled(bool v) async {
    await _prefs.setBool(_kHaptics, v);
    notifyListeners();
  }

  Future<void> setWrapClassic(bool v) async {
    await _prefs.setBool(_kWrapClassic, v);
    notifyListeners();
  }

  Future<void> setControlMode(ControlMode mode) async {
    await _prefs.setInt(_kControlMode, mode.index);
    notifyListeners();
  }

  Future<void> setSpeedTier(SpeedTier tier) async {
    await _prefs.setInt(_kSpeedTier, tier.index);
    notifyListeners();
  }

  Future<void> resetAll() async {
    await _prefs.clear();
    notifyListeners();
  }
}
