import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/appearance.dart';

/// Local-only progress storage: completed journeys, furthest scene
/// reached, last position, favourite questions and today's dhikr counts.
///
/// No accounts, no server, nothing leaves the device. Backed by
/// `shared_preferences` 2.3.3 (pinned: Dart ^3.4.0 / Flutter >=3.22.0,
/// compatible with the pinned Flutter 3.24.5 / Dart 3.5 and iOS 13+).
/// Every write is best-effort: if storage fails, the app keeps working
/// with the in-memory state for this session.
class ProgressService {
  ProgressService._();

  static final ProgressService instance = ProgressService._();

  /// Bumped on every change so quiet progress indicators can rebuild.
  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  /// Bumped only when appearance values change, so the app theme and
  /// scene palettes rebuild without rebuilding on every dhikr tap.
  final ValueNotifier<int> appearanceRevision = ValueNotifier<int>(0);

  SharedPreferences? _prefs;
  bool _loaded = false;

  final Set<String> _completedJourneys = <String>{};

  /// Journey id -> furthest scene index reached (0-based).
  final Map<String, int> _furthestScene = <String, int>{};
  String? _lastJourneyId;
  int _lastSceneIndex = 0;
  final Set<String> _favouriteQuestions = <String>{};

  /// Dhikr id -> count for today (local date). Reset on a new day.
  final Map<String, int> _dhikrToday = <String, int>{};
  String _dhikrDay = '';
  String? _selectedDhikrId;

  /// Target count per round; 0 means open-ended.
  int _dhikrTarget = 33;

  // --- Appearance (phase 7) -------------------------------------------
  // Liquid-glass appearance panel: dawn→sunset→night phase, softness
  // and warmth, with an automatic mode following the device clock.
  // Stored locally with the rest of the progress; nothing leaves the
  // device. Defaults keep the calm night identity Marco chose.
  double _dayPhase = 0.9;
  double _softness = 0.6;
  double _warmth = 0.75;
  bool _appearanceAuto = false;

  static const String _kCompleted = 'discover.completedJourneys';
  static const String _kFurthest = 'discover.furthestScene';
  static const String _kLastJourney = 'discover.lastJourneyId';
  static const String _kLastScene = 'discover.lastSceneIndex';
  static const String _kFavourites = 'discover.favouriteQuestions';
  static const String _kDhikrDay = 'discover.dhikrDay';
  static const String _kDhikrCounts = 'discover.dhikrCounts';
  static const String _kDhikrSelected = 'discover.dhikrSelectedId';
  static const String _kDhikrTarget = 'discover.dhikrTarget';
  static const String _kDayPhase = 'discover.appearanceDayPhase';
  static const String _kSoftness = 'discover.appearanceSoftness';
  static const String _kWarmth = 'discover.appearanceWarmth';
  static const String _kAppearanceAuto = 'discover.appearanceAuto';

  Future<void> init() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      _prefs = prefs;
      _completedJourneys.addAll(prefs.getStringList(_kCompleted) ?? const []);
      for (final entry in prefs.getStringList(_kFurthest) ?? const []) {
        final parts = entry.split('=');
        final index = parts.length == 2 ? int.tryParse(parts[1]) : null;
        if (index != null) _furthestScene[parts[0]] = index;
      }
      _lastJourneyId = prefs.getString(_kLastJourney);
      _lastSceneIndex = prefs.getInt(_kLastScene) ?? 0;
      _favouriteQuestions.addAll(prefs.getStringList(_kFavourites) ?? const []);
      _dhikrDay = prefs.getString(_kDhikrDay) ?? '';
      if (_dhikrDay == _todayKey()) {
        for (final entry in prefs.getStringList(_kDhikrCounts) ?? const []) {
          final parts = entry.split('=');
          final count = parts.length == 2 ? int.tryParse(parts[1]) : null;
          if (count != null) _dhikrToday[parts[0]] = count;
        }
      } else {
        // A new day starts the daily counts from zero.
        _dhikrDay = _todayKey();
        _saveDhikrCounts();
      }
      _selectedDhikrId = prefs.getString(_kDhikrSelected);
      _dhikrTarget = prefs.getInt(_kDhikrTarget) ?? 33;
      _dayPhase = (prefs.getDouble(_kDayPhase) ?? 0.9).clamp(0, 1);
      _softness = (prefs.getDouble(_kSoftness) ?? 0.6).clamp(0, 1);
      _warmth = (prefs.getDouble(_kWarmth) ?? 0.75).clamp(0, 1);
      _appearanceAuto = prefs.getBool(_kAppearanceAuto) ?? false;
    } catch (_) {
      // Storage unavailable: keep the in-memory defaults for this session.
    }
    _bump();
    appearanceRevision.value++;
  }

  String _todayKey() {
    final now = DateTime.now();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    return '${now.year}-$month-$day';
  }

  bool _bumpScheduled = false;

  /// Notify listeners after the current frame/microtask, so recording
  /// progress from a screen's initState never triggers setState during
  /// another widget's build.
  void _bump() {
    if (_bumpScheduled) return;
    _bumpScheduled = true;
    scheduleMicrotask(() {
      _bumpScheduled = false;
      revision.value++;
    });
  }

  void _write(Future<bool> Function(SharedPreferences prefs) action) {
    final prefs = _prefs;
    if (prefs == null) return;
    action(prefs).catchError((Object _) => false);
  }

  // --- Journeys -------------------------------------------------------

  bool isJourneyCompleted(String journeyId) =>
      _completedJourneys.contains(journeyId);

  /// Furthest scene index reached, or -1 if never opened.
  int furthestScene(String journeyId) => _furthestScene[journeyId] ?? -1;

  String? get lastJourneyId => _lastJourneyId;
  int get lastSceneIndex => _lastSceneIndex;

  /// True when there is an unfinished journey to continue.
  bool get hasContinue =>
      _lastJourneyId != null && !_completedJourneys.contains(_lastJourneyId);

  void recordSceneReached(String journeyId, int sceneIndex) {
    var changed = false;
    if (sceneIndex > furthestScene(journeyId)) {
      _furthestScene[journeyId] = sceneIndex;
      changed = true;
      _write(
        (prefs) => prefs.setStringList(
          _kFurthest,
          _furthestScene.entries.map((e) => '${e.key}=${e.value}').toList(),
        ),
      );
    }
    if (!_completedJourneys.contains(journeyId) &&
        (_lastJourneyId != journeyId || _lastSceneIndex != sceneIndex)) {
      _lastJourneyId = journeyId;
      _lastSceneIndex = sceneIndex;
      changed = true;
      _write((prefs) => prefs.setString(_kLastJourney, journeyId));
      _write((prefs) => prefs.setInt(_kLastScene, sceneIndex));
    }
    if (changed) _bump();
  }

  void markJourneyCompleted(String journeyId, int sceneTotal) {
    _completedJourneys.add(journeyId);
    if (sceneTotal > 0) {
      _furthestScene[journeyId] = sceneTotal - 1;
      _write(
        (prefs) => prefs.setStringList(
          _kFurthest,
          _furthestScene.entries.map((e) => '${e.key}=${e.value}').toList(),
        ),
      );
    }
    if (_lastJourneyId == journeyId) {
      _lastJourneyId = null;
      _lastSceneIndex = 0;
      _write((prefs) => prefs.remove(_kLastJourney));
      _write((prefs) => prefs.remove(_kLastScene));
    }
    _write(
      (prefs) =>
          prefs.setStringList(_kCompleted, _completedJourneys.toList()),
    );
    _bump();
  }

  // --- Favourite questions ---------------------------------------------

  bool isFavourite(String questionId) =>
      _favouriteQuestions.contains(questionId);

  void toggleFavourite(String questionId) {
    if (!_favouriteQuestions.remove(questionId)) {
      _favouriteQuestions.add(questionId);
    }
    _write(
      (prefs) =>
          prefs.setStringList(_kFavourites, _favouriteQuestions.toList()),
    );
    _bump();
  }

  // --- Dhikr ------------------------------------------------------------

  int dhikrCountToday(String dhikrId) {
    _rollDayIfNeeded();
    return _dhikrToday[dhikrId] ?? 0;
  }

  int get dhikrTotalToday {
    _rollDayIfNeeded();
    return _dhikrToday.values.fold(0, (sum, count) => sum + count);
  }

  String? get selectedDhikrId => _selectedDhikrId;
  int get dhikrTarget => _dhikrTarget;

  void _rollDayIfNeeded() {
    final today = _todayKey();
    if (_dhikrDay == today) return;
    _dhikrDay = today;
    _dhikrToday.clear();
    _saveDhikrCounts();
  }

  void _saveDhikrCounts() {
    _write((prefs) => prefs.setString(_kDhikrDay, _dhikrDay));
    _write(
      (prefs) => prefs.setStringList(
        _kDhikrCounts,
        _dhikrToday.entries.map((e) => '${e.key}=${e.value}').toList(),
      ),
    );
  }

  void incrementDhikr(String dhikrId) {
    _rollDayIfNeeded();
    _dhikrToday[dhikrId] = (_dhikrToday[dhikrId] ?? 0) + 1;
    _saveDhikrCounts();
    _bump();
  }

  void selectDhikr(String dhikrId) {
    _selectedDhikrId = dhikrId;
    _write((prefs) => prefs.setString(_kDhikrSelected, dhikrId));
    _bump();
  }

  void setDhikrTarget(int target) {
    _dhikrTarget = target;
    _write((prefs) => prefs.setInt(_kDhikrTarget, target));
    _bump();
  }

  // --- Appearance -------------------------------------------------------

  bool get appearanceAuto => _appearanceAuto;
  double get softness => _softness;
  double get warmth => _warmth;

  /// Stored manual phase (the slider position when auto is off).
  double get manualDayPhase => _dayPhase;

  /// Effective phase: device clock in auto mode, slider otherwise.
  double get dayPhase =>
      _appearanceAuto ? dayPhaseForTime(DateTime.now()) : _dayPhase;

  AppearancePalette get appearancePalette => AppearancePalette.from(
        dayPhase: dayPhase,
        softness: _softness,
        warmth: _warmth,
      );

  void setDayPhase(double value) {
    _dayPhase = value.clamp(0, 1);
    _appearanceAuto = false;
    _write((prefs) => prefs.setDouble(_kDayPhase, _dayPhase));
    _write((prefs) => prefs.setBool(_kAppearanceAuto, false));
    appearanceRevision.value++;
  }

  void setSoftness(double value) {
    _softness = value.clamp(0, 1);
    _write((prefs) => prefs.setDouble(_kSoftness, _softness));
    appearanceRevision.value++;
  }

  void setWarmth(double value) {
    _warmth = value.clamp(0, 1);
    _write((prefs) => prefs.setDouble(_kWarmth, _warmth));
    appearanceRevision.value++;
  }

  void setAppearanceAuto(bool auto) {
    _appearanceAuto = auto;
    _write((prefs) => prefs.setBool(_kAppearanceAuto, auto));
    appearanceRevision.value++;
  }
}
