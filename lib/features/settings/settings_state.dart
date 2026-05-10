import 'package:flutter_riverpod/flutter_riverpod.dart';

enum SsUnits { degrees, gradians }
enum SsHapticIntensity { off, light, medium, strong }

class SettingsState {
  const SettingsState({
    this.units = SsUnits.degrees,
    this.haptic = SsHapticIntensity.light,
    this.ledBrightness = 0.6,
    this.audioCues = true,
    this.touchupReminders = true,
    this.weeklyRecap = true,
    this.keepAwake = true,
  });

  final SsUnits units;
  final SsHapticIntensity haptic;
  final double ledBrightness; // 0.0..1.0
  final bool audioCues;
  final bool touchupReminders;
  final bool weeklyRecap;
  final bool keepAwake;

  SettingsState copyWith({
    SsUnits? units,
    SsHapticIntensity? haptic,
    double? ledBrightness,
    bool? audioCues,
    bool? touchupReminders,
    bool? weeklyRecap,
    bool? keepAwake,
  }) {
    return SettingsState(
      units: units ?? this.units,
      haptic: haptic ?? this.haptic,
      ledBrightness: ledBrightness ?? this.ledBrightness,
      audioCues: audioCues ?? this.audioCues,
      touchupReminders: touchupReminders ?? this.touchupReminders,
      weeklyRecap: weeklyRecap ?? this.weeklyRecap,
      keepAwake: keepAwake ?? this.keepAwake,
    );
  }
}

class SettingsController extends Notifier<SettingsState> {
  @override
  SettingsState build() => const SettingsState();

  void setUnits(SsUnits v) => state = state.copyWith(units: v);
  void setHaptic(SsHapticIntensity v) => state = state.copyWith(haptic: v);
  void setLedBrightness(double v) => state = state.copyWith(ledBrightness: v);
  void setAudioCues(bool v) => state = state.copyWith(audioCues: v);
  void setTouchupReminders(bool v) => state = state.copyWith(touchupReminders: v);
  void setWeeklyRecap(bool v) => state = state.copyWith(weeklyRecap: v);
  void setKeepAwake(bool v) => state = state.copyWith(keepAwake: v);
}

final settingsProvider =
    NotifierProvider<SettingsController, SettingsState>(SettingsController.new);
