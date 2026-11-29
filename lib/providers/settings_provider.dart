import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/utils/haptics.dart';

class AppSettings {
  final String defaultDifficulty;
  final int questionCount;
  final int dailyGoal;
  final bool autoAdvanceOnCorrect;
  final bool hapticsEnabled;
  final bool animationsEnabled;
  final bool autoCheckUpdates;
  final bool silentAutoUpdate;
  final String? skippedUpdateTag;
  final int? updateSnoozedUntilMs;

  AppSettings({
    this.defaultDifficulty = 'easy',
    this.questionCount = 10,
    this.dailyGoal = 20,
    this.autoAdvanceOnCorrect = true,
    this.hapticsEnabled = true,
    this.animationsEnabled = true,
    this.autoCheckUpdates = true,
    this.silentAutoUpdate = false,
    this.skippedUpdateTag,
    this.updateSnoozedUntilMs,
  });

  bool get isUpdateSnoozed {
    final until = updateSnoozedUntilMs;
    if (until == null) return false;
    return DateTime.now().millisecondsSinceEpoch < until;
  }

  AppSettings copyWith({
    String? defaultDifficulty,
    int? questionCount,
    int? dailyGoal,
    bool? autoAdvanceOnCorrect,
    bool? hapticsEnabled,
    bool? animationsEnabled,
    bool? autoCheckUpdates,
    bool? silentAutoUpdate,
    String? skippedUpdateTag,
    bool clearSkippedUpdateTag = false,
    int? updateSnoozedUntilMs,
    bool clearUpdateSnoozedUntilMs = false,
  }) {
    return AppSettings(
      defaultDifficulty: defaultDifficulty ?? this.defaultDifficulty,
      questionCount: questionCount ?? this.questionCount,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      autoAdvanceOnCorrect: autoAdvanceOnCorrect ?? this.autoAdvanceOnCorrect,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      animationsEnabled: animationsEnabled ?? this.animationsEnabled,
      autoCheckUpdates: autoCheckUpdates ?? this.autoCheckUpdates,
      silentAutoUpdate: silentAutoUpdate ?? this.silentAutoUpdate,
      skippedUpdateTag: clearSkippedUpdateTag
          ? null
          : (skippedUpdateTag ?? this.skippedUpdateTag),
      updateSnoozedUntilMs: clearUpdateSnoozedUntilMs
          ? null
          : (updateSnoozedUntilMs ?? this.updateSnoozedUntilMs),
    );
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier();
});

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier() : super(AppSettings()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final haptics = prefs.getBool('hapticsEnabled') ?? true;
    ZenHaptics.enabled = haptics;
    state = AppSettings(
      defaultDifficulty: prefs.getString('defaultDifficulty') ?? 'easy',
      questionCount: prefs.getInt('questionCount') ?? 10,
      dailyGoal: prefs.getInt('dailyGoal') ?? 20,
      autoAdvanceOnCorrect: prefs.getBool('autoAdvanceOnCorrect') ?? true,
      hapticsEnabled: haptics,
      animationsEnabled: prefs.getBool('animationsEnabled') ?? true,
      autoCheckUpdates: prefs.getBool('autoCheckUpdates') ?? true,
      silentAutoUpdate: prefs.getBool('silentAutoUpdate') ?? false,
      skippedUpdateTag: prefs.getString('skippedUpdateTag'),
      updateSnoozedUntilMs: prefs.getInt('updateSnoozedUntilMs'),
    );
  }

  Future<void> updateDifficulty(String diff) async {
    state = state.copyWith(defaultDifficulty: diff);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('defaultDifficulty', diff);
  }

  Future<void> updateQuestionCount(int count) async {
    state = state.copyWith(questionCount: count);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('questionCount', count);
  }

  Future<void> updateDailyGoal(int goal) async {
    state = state.copyWith(dailyGoal: goal);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('dailyGoal', goal);
  }

  Future<void> toggleAutoAdvance(bool val) async {
    state = state.copyWith(autoAdvanceOnCorrect: val);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('autoAdvanceOnCorrect', val);
  }

  Future<void> toggleHaptics(bool val) async {
    ZenHaptics.enabled = val;
    state = state.copyWith(hapticsEnabled: val);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hapticsEnabled', val);
  }

  Future<void> toggleAnimations(bool val) async {
    state = state.copyWith(animationsEnabled: val);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('animationsEnabled', val);
  }

  Future<void> updateAutoCheckUpdates(bool enabled) async {
    state = state.copyWith(autoCheckUpdates: enabled);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('autoCheckUpdates', enabled);
  }

  Future<void> updateSilentAutoUpdate(bool enabled) async {
    state = state.copyWith(silentAutoUpdate: enabled);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('silentAutoUpdate', enabled);
  }

  Future<void> skipUpdateTag(String? tag) async {
    final prefs = await SharedPreferences.getInstance();
    if (tag == null) {
      state = state.copyWith(clearSkippedUpdateTag: true);
      await prefs.remove('skippedUpdateTag');
    } else {
      state = state.copyWith(skippedUpdateTag: tag);
      await prefs.setString('skippedUpdateTag', tag);
    }
  }

  Future<void> snoozeUpdatesFor(Duration duration) async {
    final untilMs = DateTime.now().add(duration).millisecondsSinceEpoch;
    state = state.copyWith(updateSnoozedUntilMs: untilMs);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('updateSnoozedUntilMs', untilMs);
  }

  Future<void> clearUpdateSnooze() async {
    state = state.copyWith(clearUpdateSnoozedUntilMs: true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('updateSnoozedUntilMs');
  }
}
