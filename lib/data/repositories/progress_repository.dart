import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/domain/models/user_progress.dart';
import 'package:watersort/domain/models/user_profile.dart';
import 'package:watersort/ui/core/theme/app_colors.dart';
import '../services/hive_service.dart';

class ProgressRepository {
  ProgressRepository({required this._hiveService});

  final HiveService _hiveService;
  UserProgress? _cachedProgress;
  String? _cachedActiveProfileId;

  final StreamController<UserProgress> _progressController =
      StreamController<UserProgress>.broadcast();

  Stream<UserProgress> get onProgressChanged => _progressController.stream;

  Future<String> _getActiveProfileId() async {
    if (_cachedActiveProfileId != null) return _cachedActiveProfileId!;
    var activeId = await _hiveService.getActiveProfileId();
    if (activeId == null) {
      final profiles = await _hiveService.getProfiles();
      if (profiles.isNotEmpty) {
        activeId = profiles.first.id;
        await _hiveService.setActiveProfileId(activeId);
      } else {
        activeId = 'default_profile';
      }
    }
    _cachedActiveProfileId = activeId;
    return activeId;
  }

  Future<UserProgress> getProgress() async {
    if (_cachedProgress != null) return _cachedProgress!;
    final activeId = await _getActiveProfileId();
    _cachedProgress = await _hiveService.getProgress(activeId);
    return _cachedProgress!;
  }

  Future<void> saveProgress(UserProgress progress) async {
    _cachedProgress = progress;
    _progressController.add(progress);
    final activeId = await _getActiveProfileId();
    await _hiveService.saveProgress(activeId, progress);
  }

  Future<void> completeLevel(int levelNumber, int moves) async {
    final current = await getProgress();
    final updated = current.completeLevel(levelNumber).addMoves(moves);
    await saveProgress(updated);
  }

  Future<void> addRandomLevelMoves(int moves) async {
    final current = await getProgress();
    final updated = current.addMoves(moves);
    await saveProgress(updated);
  }

  Future<void> resetProgress() async {
    const emptyProgress = UserProgress();
    _cachedProgress = emptyProgress;
    _progressController.add(emptyProgress);
    final activeId = await _getActiveProfileId();
    await _hiveService.clearProgress(activeId);
  }

  bool isTimerEnabled() {
    return _hiveService.isTimerEnabled();
  }

  Future<void> setTimerEnabled(bool enabled) async {
    await _hiveService.setTimerEnabled(enabled);
  }

  bool isSuperHardModeEnabled() {
    return _hiveService.isSuperHardModeEnabled();
  }

  Future<void> setSuperHardModeEnabled(bool enabled) async {
    await _hiveService.setSuperHardModeEnabled(enabled);
  }

  bool isBlurSolvedTubesEnabled() {
    return _hiveService.isBlurSolvedTubesEnabled();
  }

  Future<void> setBlurSolvedTubesEnabled(bool enabled) async {
    await _hiveService.setBlurSolvedTubesEnabled(enabled);
  }

  bool isColorblindModeEnabled() {
    return _hiveService.isColorblindModeEnabled();
  }

  Future<void> setColorblindModeEnabled(bool enabled) async {
    await _hiveService.setColorblindModeEnabled(enabled);
  }

  bool isInstantPouringEnabled() {
    return _hiveService.isInstantPouringEnabled();
  }

  Future<void> setInstantPouringEnabled(bool enabled) async {
    await _hiveService.setInstantPouringEnabled(enabled);
  }

  bool isHintHelperEnabled() {
    return _hiveService.isHintHelperEnabled();
  }

  Future<void> setHintHelperEnabled(bool enabled) async {
    await _hiveService.setHintHelperEnabled(enabled);
  }

  bool isCheckButtonEnabled() {
    return _hiveService.isCheckButtonEnabled();
  }

  Future<void> setCheckButtonEnabled(bool enabled) async {
    await _hiveService.setCheckButtonEnabled(enabled);
  }

  bool isUndoDecrementsMovesEnabled() {
    return _hiveService.isUndoDecrementsMovesEnabled();
  }

  Future<void> setUndoDecrementsMovesEnabled(bool enabled) async {
    await _hiveService.setUndoDecrementsMovesEnabled(enabled);
  }

  bool isSoundEffectsEnabled() {
    return _hiveService.isSoundEffectsEnabled();
  }

  Future<void> setSoundEffectsEnabled(bool enabled) async {
    await _hiveService.setSoundEffectsEnabled(enabled);
  }

  bool isHapticFeedbackEnabled() {
    return _hiveService.isHapticFeedbackEnabled();
  }

  Future<void> setHapticFeedbackEnabled(bool enabled) async {
    await _hiveService.setHapticFeedbackEnabled(enabled);
  }

  String getTubeSize() {
    return _hiveService.getTubeSize();
  }

  Future<void> setTubeSize(String size) async {
    await _hiveService.setTubeSize(size);
  }

  String? getLocale() {
    return _hiveService.getLocale();
  }

  Future<void> setLocale(String? localeCode) async {
    await _hiveService.setLocale(localeCode);
  }

  Future<List<UserProfile>> getProfiles() async {
    return _hiveService.getProfiles();
  }

  Future<UserProfile?> getActiveProfile() async {
    final activeId = await _getActiveProfileId();
    final profiles = await getProfiles();
    for (final profile in profiles) {
      if (profile.id == activeId) {
        return profile;
      }
    }
    return null;
  }

  Future<void> createProfile(String name, String emoji) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final profile = UserProfile(
      id: id,
      name: name,
      createdAt: DateTime.now(),
      avatarEmoji: emoji,
    );
    await _hiveService.saveProfile(profile);
    await switchProfile(id);
  }

  Future<void> switchProfile(String profileId) async {
    _cachedActiveProfileId = profileId;
    _cachedProgress = null;
    await _hiveService.setActiveProfileId(profileId);
  }

  Future<void> deleteProfile(String profileId) async {
    await _hiveService.deleteProfile(profileId);
    if (_cachedActiveProfileId == profileId) {
      _cachedActiveProfileId = null;
      _cachedProgress = null;
    }
  }

  Future<void> updateProfile(UserProfile profile) async {
    await _hiveService.saveProfile(profile);
  }

  Map<dynamic, dynamic>? getSavedLevelState() {
    return _hiveService.getSavedLevelState();
  }

  Future<void> saveActiveLevelState(Map<dynamic, dynamic> stateMap) async {
    await _hiveService.saveActiveLevelState(stateMap);
  }

  Future<void> clearActiveLevelState() async {
    await _hiveService.clearActiveLevelState();
  }

  Map<dynamic, dynamic> getAllLevelStars() {
    return _hiveService.getAllLevelStars();
  }

  Future<void> saveLevelStars(int levelNumber, int stars) async {
    await _hiveService.saveLevelStars(levelNumber, stars);
  }

  String getThemePack() {
    return _hiveService.getThemePack();
  }

  Future<void> setThemePack(String themeName) async {
    await _hiveService.setThemePack(themeName);
  }

  bool areThemesUnlocked() {
    return _hiveService.areThemesUnlocked();
  }

  Future<void> setThemesUnlocked(bool unlocked) async {
    await _hiveService.setThemesUnlocked(unlocked);
  }

  String? getCustomBackgroundImagePath() {
    return _hiveService.getCustomBackgroundImagePath();
  }

  Future<void> setCustomBackgroundImagePath(String? path) async {
    await _hiveService.setCustomBackgroundImagePath(path);
  }

  bool isHolidayModeEnabled() {
    return _hiveService.isHolidayModeEnabled();
  }

  Future<void> setHolidayModeEnabled(bool enabled) async {
    await _hiveService.setHolidayModeEnabled(enabled);
  }

  bool hasShownHolidayGreeting() {
    return _hiveService.hasShownHolidayGreeting();
  }

  Future<void> setHolidayGreetingShown() async {
    await _hiveService.setHolidayGreetingShown();
  }

  List<Color> getWaterColors() {
    final customInts = _hiveService.getCustomWaterColors();
    if (customInts != null && customInts.length == AppColors.defaultWaterColors.length) {
      return customInts.map((i) => Color(i)).toList();
    }
    return List.of(AppColors.defaultWaterColors);
  }

  Future<void> saveWaterColors(List<Color> colors) async {
    final ints = colors.map((c) => c.toARGB32()).toList();
    await _hiveService.setCustomWaterColors(ints);
  }

  List<Color> getWaterIconColors() {
    final customInts = _hiveService.getCustomWaterIconColors();
    if (customInts != null && customInts.length == AppColors.defaultWaterColors.length) {
      return customInts.map((i) => Color(i)).toList();
    }
    return List.of(AppColors.defaultWaterIconColors);
  }

  Future<void> saveWaterIconColors(List<Color> colors) async {
    final ints = colors.map((c) => c.toARGB32()).toList();
    await _hiveService.setCustomWaterIconColors(ints);
  }

  Future<void> resetWaterColors() async {
    await _hiveService.setCustomWaterColors(null);
    await _hiveService.setCustomWaterIconColors(null);
  }

  Future<Map<String, dynamic>> exportBackup() {
    return _hiveService.exportBackup();
  }

  Future<bool> importBackup(Map<String, dynamic> data) async {
    final success = await _hiveService.importBackup(data);
    if (success) {
      _cachedActiveProfileId = null;
      _cachedProgress = null;
      final progress = await getProgress();
      _progressController.add(progress);
    }
    return success;
  }
}


