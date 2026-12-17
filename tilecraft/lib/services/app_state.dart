import 'dart:async';
import 'dart:convert';
import 'package:battery_plus/battery_plus.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/widget_tile.dart';
import 'native_bridge.dart';

class TodoItem {
  final String title;
  final String time;
  bool done;

  TodoItem({required this.title, required this.time, this.done = false});

  Map<String, dynamic> toJson() => {'title': title, 'time': time, 'done': done};

  factory TodoItem.fromJson(Map<dynamic, dynamic> m) => TodoItem(
        title: m['title'] as String? ?? 'Task',
        time: m['time'] as String? ?? '',
        done: m['done'] as bool? ?? false,
      );
}

class SavedLinkItem {
  final String title;
  final String url;

  SavedLinkItem({required this.title, required this.url});

  Map<String, dynamic> toJson() => {'title': title, 'url': url};

  factory SavedLinkItem.fromJson(Map<dynamic, dynamic> m) => SavedLinkItem(
        title: m['title'] as String? ?? 'Link',
        url: m['url'] as String? ?? '',
      );
}

class AppState extends ChangeNotifier {
  static const _kPinnedKey = 'tilecraft_pinned_widgets_v3';
  static const _kOnboardingKey = 'tilecraft_onboarding_done';
  static const _kRefreshKey = 'tilecraft_refresh_interval';
  static const _kMatchThemeKey = 'tilecraft_match_theme';
  static const _kBatteryPauseKey = 'tilecraft_battery_pause';
  static const _kDefault24hKey = 'tilecraft_default_24h';
  static const _kLastSyncKey = 'tilecraft_last_sync';
  static const _kUserDataKey = 'tilecraft_flutter_user_data_v1';

  Timer? _clockTimer;
  DateTime _now = DateTime.now();
  DateTime get now => _now;

  /// Fixed crisp demo timestamp for Gallery & Collection views
  DateTime get demoNow => DateTime(2026, 12, 16, 9, 41, 24);

  bool _initialized = false;
  bool get initialized => _initialized;

  bool _hasSeenOnboarding = false;
  bool get hasSeenOnboarding => _hasSeenOnboarding;

  NativeLiveData _liveData = const NativeLiveData();
  NativeLiveData get liveData => _liveData;

  PinnedWidgetConfig? _pendingEditorConfig;
  PinnedWidgetConfig? consumePendingEditorConfig() {
    final c = _pendingEditorConfig;
    _pendingEditorConfig = null;
    return c;
  }

  int _batteryLevel = 86;
  int get batteryLevel =>
      _liveData.battery > 0 ? _liveData.battery : _batteryLevel;

  int get demoSteps => 8420;
  int get realSteps => _liveData.steps;

  Map<String, dynamic> _userData = _defaultUserData();
  Map<String, dynamic> get userData => _userData;

  // Settings
  int _refreshIntervalMin = 15;
  int get refreshIntervalMin => _refreshIntervalMin;

  bool _matchPhoneTheme = true;
  bool get matchPhoneTheme => _matchPhoneTheme;

  bool _batterySaverPause = true;
  bool get batterySaverPause => _batterySaverPause;

  bool _use24HourDefault = false;
  bool get use24HourDefault => _use24HourDefault;

  bool _isSyncing = false;
  bool get isSyncing => _isSyncing;

  String _lastSyncLabel = 'Today, 09:30';
  String get lastSyncLabel => _lastSyncLabel;

  List<PinnedWidgetConfig> _pinnedWidgets = [];
  List<PinnedWidgetConfig> get pinnedWidgets =>
      List.unmodifiable(_pinnedWidgets);

  AppState() {
    _startTicker();
  }

  static Map<String, dynamic> _defaultUserData() => {
        'pomoDurationSec': 25 * 60,
        'pomoRemainingSec': 25 * 60,
        'pomoRunning': false,
        'pomoEndMs': 0,
        'chronoAccumSec': 0,
        'chronoRunning': false,
        'chronoStartMs': 0,
        'breakDurationSec': 15 * 60,
        'breakRemainingSec': 15 * 60,
        'breakRunning': false,
        'breakEndMs': 0,
        'dual1Label': 'Brew',
        'dual1RemainSec': 225,
        'dual1Running': false,
        'dual1EndMs': 0,
        'dual2Label': 'Stretch',
        'dual2RemainSec': 600,
        'countdownTitle': 'Tokyo Trip',
        'countdownDate': '2027-01-14',
        'bdayTitle': "Maya's Bday",
        'bdayDate': '2026-12-28',
        'alarmTime': '06:30',
        'sleepCueTime': '22:45',
        'customCity': '',
        'habitName': 'Morning Run',
        'habitDays': [true, true, true, true, true, false, false],
        'tasks': [
          {'title': 'Review daily goals', 'time': '09:30', 'done': false},
          {'title': 'Deep focus block', 'time': '11:00', 'done': false},
          {'title': 'Evening walk', 'time': '18:30', 'done': false},
        ],
        'stickyNote': 'Tap to edit your note',
        'deepWorkMin': 90,
        'bookTitle': 'Atomic Habits',
        'bookPage': 120,
        'bookTotalPages': 320,
        'unreadCount': 0,
        'quoteText':
            'Simplicity is about subtracting the obvious and adding the meaningful.',
        'quoteAuthor': 'John Maeda',
        'thoughts': ['Capture quick ideas anytime'],
        'commitsThisWeek': 12,
        'savedLinks': [
          {'title': 'Flutter Docs', 'url': 'https://flutter.dev'}
        ],
        'nextMeetingTitle': 'Team Sync',
        'nextMeetingTime': '14:00',
        'kanbanTodo': 3,
        'kanbanDoing': 1,
        'kanbanDone': 5,
        'sprintsToday': 2,
        'weeklySpend': 85.0,
        'weeklyBudget': 250.0,
        'waterLiters': 1.2,
        'waterGoalLiters': 2.5,
        'stepGoal': 10000,
        'sleepHours': 7.5,
        'sleepDeepHours': 1.8,
        'sleepRemHours': 2.0,
        'restingPulse': 64,
        'breathMin': 5,
        'weeklyRunKm': 12.4,
        'standHours': 6,
        'proteinGrams': 75,
        'proteinGoal': 130,
        'caffeineMg': 60,
        'cyclingKm': 10.5,
        'cyclingSpeed': 22.0,
        'spo2': 99,
        'mobilityStreak': 7,
        'pushMin': 45,
        'pullMin': 45,
        'legsMin': 40,
        'vitaminsTaken': 1,
        'vitaminsTotal': 2,
        'vo2Max': 46,
        'fastingRunning': false,
        'fastingStartMs': 0,
        'fastingGoalHours': 16,
        'tempoPace': '4:45',
        'fmFreq': 98.5,
        'analogRollLeft': 24,
        'analogRollTotal': 36,
        'voiceMemosCount': 0,
        'bookChapter': 'Chapter 08',
        'bookRemMin': 24,
        'photoPaths': <String>[],
      };

  // ---- Typed User Data Getters ----
  String strVal(String key, [String fallback = '']) =>
      (_userData[key] as String?) ?? fallback;
  int intVal(String key, [int fallback = 0]) =>
      (_userData[key] as num?)?.toInt() ?? fallback;
  double dblVal(String key, [double fallback = 0.0]) =>
      (_userData[key] as num?)?.toDouble() ?? fallback;
  bool boolVal(String key, [bool fallback = false]) =>
      (_userData[key] as bool?) ?? fallback;

  List<bool> get habitDays {
    final raw = _userData['habitDays'];
    if (raw is List && raw.length == 7) {
      return raw.map((e) => e == true).toList();
    }
    return [true, true, true, true, true, false, false];
  }

  List<TodoItem> get agendaTasks {
    final raw = _userData['tasks'];
    if (raw is List) {
      final items = <TodoItem>[];
      for (final entry in raw) {
        if (entry is Map) items.add(TodoItem.fromJson(entry));
      }
      return items;
    }
    return const [];
  }

  List<String> get thoughts {
    final raw = _userData['thoughts'];
    if (raw is List) return raw.map((e) => e.toString()).toList();
    return const [];
  }

  List<SavedLinkItem> get savedLinks {
    final raw = _userData['savedLinks'];
    if (raw is List) {
      final items = <SavedLinkItem>[];
      for (final entry in raw) {
        if (entry is Map) items.add(SavedLinkItem.fromJson(entry));
      }
      return items;
    }
    return const [];
  }

  List<String> get photoPaths {
    final raw = _userData['photoPaths'];
    if (raw is List) return raw.map((e) => e.toString()).toList();
    return const [];
  }

  // ---- Live Epoch-Computed Timers ----
  int get pomodoroSeconds {
    final running = boolVal('pomoRunning');
    final endMs = intVal('pomoEndMs');
    if (running && endMs > 0) {
      final rem = ((endMs - _now.millisecondsSinceEpoch) / 1000).floor();
      return rem > 0 ? rem : 0;
    }
    return intVal('pomoRemainingSec', 25 * 60);
  }

  bool get pomodoroRunning => boolVal('pomoRunning') && pomodoroSeconds > 0;

  int get chronoSeconds {
    final accum = intVal('chronoAccumSec');
    final running = boolVal('chronoRunning');
    final startMs = intVal('chronoStartMs');
    if (running && startMs > 0) {
      final delta = ((_now.millisecondsSinceEpoch - startMs) / 1000).floor();
      return accum + (delta > 0 ? delta : 0);
    }
    return accum;
  }

  bool get chronoRunning => boolVal('chronoRunning');

  int get breakSeconds {
    final running = boolVal('breakRunning');
    final endMs = intVal('breakEndMs');
    if (running && endMs > 0) {
      final rem = ((endMs - _now.millisecondsSinceEpoch) / 1000).floor();
      return rem > 0 ? rem : 0;
    }
    return intVal('breakRemainingSec', 15 * 60);
  }

  bool get breakRunning => boolVal('breakRunning') && breakSeconds > 0;

  int get dual1Seconds {
    final running = boolVal('dual1Running');
    final endMs = intVal('dual1EndMs');
    if (running && endMs > 0) {
      final rem = ((endMs - _now.millisecondsSinceEpoch) / 1000).floor();
      return rem > 0 ? rem : 0;
    }
    return intVal('dual1RemainSec', 225);
  }

  bool get dual1Running => boolVal('dual1Running') && dual1Seconds > 0;

  int get fastingElapsedMin {
    if (!boolVal('fastingRunning')) return 0;
    final startMs = intVal('fastingStartMs');
    if (startMs <= 0) return 0;
    final mins = ((_now.millisecondsSinceEpoch - startMs) / 60000).floor();
    return mins > 0 ? mins : 0;
  }

  bool get fastingRunning => boolVal('fastingRunning');

  double get waterLiters => dblVal('waterLiters', 1.2);
  String get stickyNote => strVal('stickyNote', 'Tap to edit your note');

  // ---- Init & Sync ----
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _hasSeenOnboarding = prefs.getBool(_kOnboardingKey) ?? false;
    _refreshIntervalMin = prefs.getInt(_kRefreshKey) ?? 15;
    _matchPhoneTheme = prefs.getBool(_kMatchThemeKey) ?? true;
    _batterySaverPause = prefs.getBool(_kBatteryPauseKey) ?? true;
    _use24HourDefault = prefs.getBool(_kDefault24hKey) ?? false;
    _lastSyncLabel = prefs.getString(_kLastSyncKey) ?? 'Today, 09:30';

    final savedUserJson = prefs.getString(_kUserDataKey);
    if (savedUserJson != null && savedUserJson.isNotEmpty) {
      _mergeUserJson(savedUserJson);
    }

    final rawPinned = prefs.getString(_kPinnedKey);
    if (rawPinned != null && rawPinned.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawPinned) as List<dynamic>;
        _pinnedWidgets = decoded
            .map((e) => PinnedWidgetConfig.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        _pinnedWidgets = [];
      }
    }

    NativeBridge.setCallbacks(
      onLiveDataChanged: _applyNativeSnapshot,
      onOpenWidgetEditor: (cfg) {
        _upsertFromNative(cfg);
        _pendingEditorConfig = cfg;
        notifyListeners();
      },
      onWidgetPinned: (cfg) {
        _upsertFromNative(cfg);
        notifyListeners();
      },
    );

    await _readBattery();
    await refreshNativeLiveData();
    await _syncPlacedWidgetsFromNative();

    final pending = await NativeBridge.getPendingEditWidget();
    if (pending != null) {
      _upsertFromNative(pending);
      _pendingEditorConfig = pending;
    }

    await _saveAndSyncUserData();
    _initialized = true;
    notifyListeners();
  }

  void _applyNativeSnapshot(NativeLiveData data) {
    _liveData = data;
    if (data.userDataJson.isNotEmpty) {
      _mergeUserJson(data.userDataJson);
    }
    notifyListeners();
  }

  void _mergeUserJson(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        final merged = Map<String, dynamic>.from(_defaultUserData());
        merged.addAll(_userData);
        decoded.forEach((k, v) => merged[k.toString()] = v);
        _userData = merged;
      }
    } catch (_) {}
  }

  Future<void> updateUserData(
    Map<String, dynamic> updates, {
    bool refreshWeather = false,
  }) async {
    _userData = Map<String, dynamic>.from(_userData)..addAll(updates);
    notifyListeners();
    await _saveAndSyncUserData(refreshWeather: refreshWeather);
  }

  Future<void> _saveAndSyncUserData({bool refreshWeather = false}) async {
    final encoded = jsonEncode(_userData);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUserDataKey, encoded);
    await NativeBridge.saveUserDataJson(encoded, refreshWeather: refreshWeather);
  }

  // ---- Real Media & Device Actions ----
  Future<void> mediaPlayPause() async {
    final res = await NativeBridge.mediaControl('play_pause');
    if (res != null) _applyNativeSnapshot(res);
  }

  Future<void> mediaNext() async {
    final res = await NativeBridge.mediaControl('next');
    if (res != null) _applyNativeSnapshot(res);
  }

  Future<void> mediaPrev() async {
    final res = await NativeBridge.mediaControl('prev');
    if (res != null) _applyNativeSnapshot(res);
  }

  Future<void> adjustSystemVolume(int delta) async {
    final res = await NativeBridge.adjustVolume(delta);
    if (res != null) _applyNativeSnapshot(res);
  }

  Future<void> openNotificationAccess() => NativeBridge.openNotificationAccess();
  Future<void> openAlarmApp() => NativeBridge.openAlarmApp();
  Future<void> openCameraApp() async {
    await updateUserData({
      'analogRollLeft': (intVal('analogRollLeft', 24) - 1).clamp(0, 99),
    });
    await NativeBridge.openCameraApp();
  }

  // ---- Interactive Timer Actions ----
  Future<void> togglePomodoro() async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    if (pomodoroRunning) {
      await updateUserData({
        'pomoRemainingSec': pomodoroSeconds,
        'pomoRunning': false,
        'pomoEndMs': 0,
      });
    } else {
      final rem = pomodoroSeconds > 0
          ? pomodoroSeconds
          : intVal('pomoDurationSec', 25 * 60);
      await updateUserData({
        'pomoRunning': true,
        'pomoEndMs': nowMs + rem * 1000,
      });
    }
  }

  Future<void> resetPomodoro([int? minutes]) async {
    final dur = (minutes ?? (intVal('pomoDurationSec', 25 * 60) ~/ 60)) * 60;
    await updateUserData({
      'pomoDurationSec': dur,
      'pomoRemainingSec': dur,
      'pomoRunning': false,
      'pomoEndMs': 0,
    });
  }

  Future<void> toggleChrono() async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    if (chronoRunning) {
      await updateUserData({
        'chronoAccumSec': chronoSeconds,
        'chronoRunning': false,
        'chronoStartMs': 0,
      });
    } else {
      await updateUserData({
        'chronoRunning': true,
        'chronoStartMs': nowMs,
      });
    }
  }

  Future<void> resetChrono() async {
    await updateUserData({
      'chronoAccumSec': 0,
      'chronoRunning': false,
      'chronoStartMs': 0,
    });
  }

  Future<void> toggleBreakTimer() async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    if (breakRunning) {
      await updateUserData({
        'breakRemainingSec': breakSeconds,
        'breakRunning': false,
        'breakEndMs': 0,
      });
    } else {
      final rem = breakSeconds > 0 ? breakSeconds : intVal('breakDurationSec', 15 * 60);
      await updateUserData({
        'breakRunning': true,
        'breakEndMs': nowMs + rem * 1000,
      });
    }
  }

  Future<void> resetBreakTimer([int? minutes]) async {
    final dur = (minutes ?? 15) * 60;
    await updateUserData({
      'breakDurationSec': dur,
      'breakRemainingSec': dur,
      'breakRunning': false,
      'breakEndMs': 0,
    });
  }

  Future<void> toggleDualTimer() async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    if (dual1Running) {
      await updateUserData({
        'dual1RemainSec': dual1Seconds,
        'dual1Running': false,
        'dual1EndMs': 0,
      });
    } else {
      final rem = dual1Seconds > 0 ? dual1Seconds : 225;
      await updateUserData({
        'dual1Running': true,
        'dual1EndMs': nowMs + rem * 1000,
      });
    }
  }

  Future<void> resetDualTimer() async {
    await updateUserData({
      'dual1RemainSec': 225,
      'dual1Running': false,
      'dual1EndMs': 0,
    });
  }

  Future<void> toggleFasting() async {
    final running = fastingRunning;
    await updateUserData({
      'fastingRunning': !running,
      'fastingStartMs': !running ? DateTime.now().millisecondsSinceEpoch : 0,
    });
  }

  // ---- CRUD: Tasks, Habits, Notes, Thoughts, Links, Photos, Health ----
  Future<void> addTask(String title, String time) async {
    final list = agendaTasks.map((t) => t.toJson()).toList();
    list.insert(0, {'title': title.trim(), 'time': time.trim(), 'done': false});
    await updateUserData({'tasks': list});
  }

  Future<void> toggleTask(int index) async {
    final list = agendaTasks;
    if (index < 0 || index >= list.length) return;
    list[index].done = !list[index].done;
    await updateUserData({'tasks': list.map((t) => t.toJson()).toList()});
  }

  Future<void> deleteTask(int index) async {
    final list = agendaTasks;
    if (index < 0 || index >= list.length) return;
    list.removeAt(index);
    await updateUserData({'tasks': list.map((t) => t.toJson()).toList()});
  }

  Future<void> toggleHabitDay(int index) async {
    final days = habitDays;
    if (index < 0 || index >= days.length) return;
    days[index] = !days[index];
    await updateUserData({'habitDays': days});
  }

  Future<void> addThought(String text) async {
    if (text.trim().isEmpty) return;
    final list = List<String>.from(thoughts)..insert(0, text.trim());
    await updateUserData({'thoughts': list});
  }

  Future<void> deleteThought(int index) async {
    final list = List<String>.from(thoughts);
    if (index < 0 || index >= list.length) return;
    list.removeAt(index);
    await updateUserData({'thoughts': list});
  }

  Future<void> addSavedLink(String title, String url) async {
    if (title.trim().isEmpty) return;
    final list = savedLinks.map((e) => e.toJson()).toList();
    list.insert(0, {'title': title.trim(), 'url': url.trim()});
    await updateUserData({'savedLinks': list});
  }

  Future<void> deleteSavedLink(int index) async {
    final list = savedLinks.map((e) => e.toJson()).toList();
    if (index < 0 || index >= list.length) return;
    list.removeAt(index);
    await updateUserData({'savedLinks': list});
  }

  Future<void> addPhotoToGalleryList(String path) async {
    final list = List<String>.from(photoPaths);
    if (!list.contains(path)) list.insert(0, path);
    await updateUserData({'photoPaths': list});
  }

  Future<void> removePhotoFromGalleryList(int index) async {
    final list = List<String>.from(photoPaths);
    if (index < 0 || index >= list.length) return;
    list.removeAt(index);
    await updateUserData({'photoPaths': list});
  }

  Future<void> adjustWater(double delta) async {
    final next = ((waterLiters + delta) * 10).round() / 10.0;
    await updateUserData({'waterLiters': next.clamp(0.0, 8.0)});
  }

  Future<void> addWater() => adjustWater(0.2);

  // ---- Permissions & Native Widget Binding ----
  Future<void> requestLivePermissions() async {
    await NativeBridge.requestLivePermissions();
    await refreshNativeLiveData();
  }

  Future<void> refreshNativeLiveData() async {
    final data = await NativeBridge.getLiveData();
    if (data != null) _applyNativeSnapshot(data);
  }

  Future<void> refreshWeatherNow() async {
    await NativeBridge.refreshWeather();
    await refreshNativeLiveData();
  }

  Future<void> _syncPlacedWidgetsFromNative() async {
    final nativePlaced = await NativeBridge.getPlacedWidgets();
    if (nativePlaced.isEmpty) return;
    for (final n in nativePlaced) {
      _upsertFromNative(n);
    }
    await _persistPinned();
  }

  void _upsertFromNative(PinnedWidgetConfig cfg) {
    final idxByWidgetId = cfg.androidWidgetId == null
        ? -1
        : _pinnedWidgets.indexWhere((e) => e.androidWidgetId == cfg.androidWidgetId);
    final idxByInst = _pinnedWidgets.indexWhere((e) => e.instanceId == cfg.instanceId);

    if (idxByWidgetId >= 0) {
      _pinnedWidgets[idxByWidgetId] = cfg;
    } else if (idxByInst >= 0) {
      _pinnedWidgets[idxByInst] = cfg;
    } else {
      _pinnedWidgets.insert(0, cfg);
    }
    _persistPinned();
  }

  void _startTicker() {
    _clockTimer?.cancel();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _now = DateTime.now();
      notifyListeners();
    });
  }

  Future<void> _readBattery() async {
    try {
      final level = await Battery().batteryLevel;
      if (level > 0 && level <= 100) _batteryLevel = level;
    } catch (_) {}
  }

  Future<void> completeOnboarding() async {
    _hasSeenOnboarding = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOnboardingKey, true);
    await requestLivePermissions();
    notifyListeners();
  }

  Future<void> setRefreshInterval(int minutes) async {
    _refreshIntervalMin = minutes;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kRefreshKey, minutes);
  }

  Future<void> setMatchPhoneTheme(bool value) async {
    _matchPhoneTheme = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kMatchThemeKey, value);
  }

  Future<void> setBatterySaverPause(bool value) async {
    _batterySaverPause = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kBatteryPauseKey, value);
  }

  Future<void> setUse24HourDefault(bool value) async {
    _use24HourDefault = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDefault24hKey, value);
  }

  Future<void> syncNow() async {
    if (_isSyncing) return;
    _isSyncing = true;
    notifyListeners();

    await NativeBridge.refreshWeather();
    await refreshNativeLiveData();
    await _saveAndSyncUserData();
    await Future.delayed(const Duration(milliseconds: 450));

    final h = _now.hour.toString().padLeft(2, '0');
    final m = _now.minute.toString().padLeft(2, '0');
    _lastSyncLabel = 'Today, $h:$m';
    await _persistPinned();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLastSyncKey, _lastSyncLabel);

    _isSyncing = false;
    notifyListeners();
  }

  Future<void> resetAllCaches() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kPinnedKey);
    await prefs.remove(_kUserDataKey);
    _userData = _defaultUserData();
    _pinnedWidgets = [];
    await _saveAndSyncUserData();
    await _syncPlacedWidgetsFromNative();
    notifyListeners();
  }

  Future<void> _persistPinned() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kPinnedKey,
      jsonEncode(_pinnedWidgets.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> removePinned(String instanceId) async {
    _pinnedWidgets.removeWhere((e) => e.instanceId == instanceId);
    await _persistPinned();
    notifyListeners();
  }

  bool isTilePinned(String tileId) =>
      _pinnedWidgets.any((e) => e.tileId == tileId);

  Future<String> updateExistingWidget(PinnedWidgetConfig config) async {
    final idx = config.androidWidgetId != null
        ? _pinnedWidgets.indexWhere((e) => e.androidWidgetId == config.androidWidgetId)
        : _pinnedWidgets.indexWhere((e) => e.instanceId == config.instanceId);
    if (idx >= 0) {
      _pinnedWidgets[idx] = config;
    } else {
      _pinnedWidgets.insert(0, config);
    }
    await _persistPinned();
    await _saveAndSyncUserData();
    notifyListeners();

    if (config.androidWidgetId != null && config.androidWidgetId! > 0) {
      final ok = await NativeBridge.updatePlacedWidget(config);
      if (ok) return 'Home Screen widget updated live!';
    }
    return 'Widget saved to My Widgets!';
  }

  Future<String> pinNewWidgetToHomeScreen(PinnedWidgetConfig config) async {
    await requestLivePermissions();
    await _saveAndSyncUserData();

    final fresh = config.copyWith(
      instanceId: 'pin_${config.tileId}_${DateTime.now().millisecondsSinceEpoch}',
    );
    _pinnedWidgets.insert(0, fresh);
    await _persistPinned();
    notifyListeners();

    final opened = await NativeBridge.pinNewWidget(fresh);
    if (opened) {
      return 'Pin preview opened — tap Add to place your live widget!';
    }
    return 'Saved! Long-press your Home Screen → Widgets → Tilecraft (${fresh.size.label}).';
  }

  // ---- Formatting Helpers ----
  String formatClock(DateTime dt, {required bool use24h}) {
    final h = use24h ? dt.hour : (dt.hour % 12 == 0 ? 12 : dt.hour % 12);
    return '${h.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  String formatSeconds(DateTime dt) => ':${dt.second.toString().padLeft(2, '0')}';

  String formatMmSs(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  int daysUntilIso(String isoDate) {
    final parsed = DateTime.tryParse(isoDate);
    if (parsed == null) return 0;
    final diff = parsed.difference(_now).inDays;
    return diff > 0 ? diff : 0;
  }

  String weekdayShort(DateTime dt) {
    const days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    return days[(dt.weekday - 1).clamp(0, 6)];
  }

  String weekdayFull(DateTime dt) {
    const days = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday',
      'Friday', 'Saturday', 'Sunday'
    ];
    return days[(dt.weekday - 1).clamp(0, 6)];
  }

  String monthShort(DateTime dt) {
    const months = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'
    ];
    return months[(dt.month - 1).clamp(0, 11)];
  }

  String get greeting {
    final h = _now.hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }
}
