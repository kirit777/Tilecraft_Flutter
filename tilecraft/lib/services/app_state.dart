import 'dart:async';
import 'dart:convert';
import 'package:battery_plus/battery_plus.dart';
import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/widget_tile.dart';
import '../theme/app_theme.dart';

class TodoItem {
  final String title;
  final String time;
  bool done;

  TodoItem({required this.title, required this.time, this.done = false});
}

class AppState extends ChangeNotifier {
  static const _kPinnedKey = 'tilecraft_pinned_widgets_v2';
  static const _kOnboardingKey = 'tilecraft_onboarding_done';
  static const _kRefreshKey = 'tilecraft_refresh_interval';
  static const _kMatchThemeKey = 'tilecraft_match_theme';
  static const _kBatteryPauseKey = 'tilecraft_battery_pause';
  static const _kDefault24hKey = 'tilecraft_default_24h';
  static const _kLastSyncKey = 'tilecraft_last_sync';
  static const _kWaterKey = 'tilecraft_water_liters';
  static const _kStepsKey = 'tilecraft_steps';

  Timer? _clockTimer;
  DateTime _now = DateTime.now();
  DateTime get now => _now;

  bool _initialized = false;
  bool get initialized => _initialized;

  bool _hasSeenOnboarding = false;
  bool get hasSeenOnboarding => _hasSeenOnboarding;

  // Live Interactive Widget Values
  int _batteryLevel = 86;
  int get batteryLevel => _batteryLevel;

  int _pomodoroSeconds = 25 * 60;
  bool _pomodoroRunning = false;
  int get pomodoroSeconds => _pomodoroSeconds;
  bool get pomodoroRunning => _pomodoroRunning;

  int _chronoSeconds = 42;
  bool _chronoRunning = false;
  int get chronoSeconds => _chronoSeconds;
  bool get chronoRunning => _chronoRunning;

  int _steps = 8420;
  int get steps => _steps;

  double _waterLiters = 1.8;
  double get waterLiters => _waterLiters;

  bool _isMediaPlaying = true;
  bool get isMediaPlaying => _isMediaPlaying;

  double _mediaProgress = 0.42;
  double get mediaProgress => _mediaProgress;

  int _mediaTrackIndex = 0;
  int get mediaTrackIndex => _mediaTrackIndex;

  static const List<(String, String)> sampleTracks = [
    ('Morning Haze', 'Khruangbin'),
    ('Midnight Sun · Lo-Fi', 'Tilecraft Radio'),
    ('Solaris Echoes', 'Analog Drift'),
  ];

  (String, String) get currentTrack =>
      sampleTracks[_mediaTrackIndex % sampleTracks.length];

  final List<bool> habitDays = [true, true, true, true, true, false, false];

  final List<TodoItem> agendaTasks = [
    TodoItem(title: 'Ship widget customizer spec', time: '09:30', done: true),
    TodoItem(title: 'Widget Sync Review', time: '11:00', done: false),
    TodoItem(title: 'Review iOS 18 lock icons', time: '14:00', done: false),
  ];

  String stickyNote = 'Ship v2 widgets before 5 PM';

  // Settings & Sync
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

  // Pinned Widgets
  List<PinnedWidgetConfig> _pinnedWidgets = [];
  List<PinnedWidgetConfig> get pinnedWidgets =>
      List.unmodifiable(_pinnedWidgets);

  AppState() {
    _startTicker();
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _hasSeenOnboarding = prefs.getBool(_kOnboardingKey) ?? false;
    _refreshIntervalMin = prefs.getInt(_kRefreshKey) ?? 15;
    _matchPhoneTheme = prefs.getBool(_kMatchThemeKey) ?? true;
    _batterySaverPause = prefs.getBool(_kBatteryPauseKey) ?? true;
    _use24HourDefault = prefs.getBool(_kDefault24hKey) ?? false;
    _lastSyncLabel = prefs.getString(_kLastSyncKey) ?? 'Today, 09:30';
    _waterLiters = prefs.getDouble(_kWaterKey) ?? 1.8;
    _steps = prefs.getInt(_kStepsKey) ?? 8420;

    final rawPinned = prefs.getString(_kPinnedKey);
    if (rawPinned != null && rawPinned.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawPinned) as List<dynamic>;
        _pinnedWidgets = decoded
            .map((e) => PinnedWidgetConfig.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        _seedDefaultPinned();
      }
    } else {
      _seedDefaultPinned();
    }

    await _readBattery();
    _initialized = true;
    notifyListeners();
  }

  void _seedDefaultPinned() {
    final now = DateTime.now();
    _pinnedWidgets = [
      PinnedWidgetConfig(
        instanceId: 'seed_flip',
        tileId: 'minimal_flip_clock',
        size: TileSize.medium4x2,
        theme: TileThemeVariant.slate,
        showLiveSeconds: true,
        use24HourClock: false,
        pinnedAt: now,
      ),
      PinnedWidgetConfig(
        instanceId: 'seed_weather',
        tileId: 'sf_weather',
        size: TileSize.medium4x2,
        theme: TileThemeVariant.slate,
        pinnedAt: now,
      ),
      PinnedWidgetConfig(
        instanceId: 'seed_pomodoro',
        tileId: 'pomodoro',
        size: TileSize.small2x2,
        theme: TileThemeVariant.citrus,
        pinnedAt: now,
      ),
      PinnedWidgetConfig(
        instanceId: 'seed_hydration',
        tileId: 'hydration',
        size: TileSize.small2x2,
        theme: TileThemeVariant.citrus,
        pinnedAt: now,
      ),
    ];
  }

  void _startTicker() {
    _clockTimer?.cancel();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _now = DateTime.now();
      if (_pomodoroRunning && _pomodoroSeconds > 0) {
        _pomodoroSeconds--;
        if (_pomodoroSeconds == 0) _pomodoroRunning = false;
      }
      if (_chronoRunning) {
        _chronoSeconds++;
      }
      if (_isMediaPlaying) {
        _mediaProgress += 0.004;
        if (_mediaProgress >= 1.0) _mediaProgress = 0.0;
      }
      notifyListeners();
    });
  }

  Future<void> _readBattery() async {
    try {
      final level = await Battery().batteryLevel;
      if (level > 0 && level <= 100) {
        _batteryLevel = level;
      }
    } catch (_) {}
  }

  Future<void> completeOnboarding() async {
    _hasSeenOnboarding = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOnboardingKey, true);
    notifyListeners();
  }

  // Interactive Tile Actions
  void togglePomodoro() {
    _pomodoroRunning = !_pomodoroRunning;
    notifyListeners();
  }

  void resetPomodoro() {
    _pomodoroRunning = false;
    _pomodoroSeconds = 25 * 60;
    notifyListeners();
  }

  void toggleChrono() {
    _chronoRunning = !_chronoRunning;
    notifyListeners();
  }

  void resetChrono() {
    _chronoRunning = false;
    _chronoSeconds = 0;
    notifyListeners();
  }

  void addWater() async {
    _waterLiters = double.parse(((_waterLiters + 0.2) % 3.2).toStringAsFixed(1));
    if (_waterLiters < 0.2) _waterLiters = 0.2;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_kWaterKey, _waterLiters);
  }

  void addSteps([int delta = 250]) async {
    _steps += delta;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kStepsKey, _steps);
  }

  void toggleHabitDay(int index) {
    if (index < 0 || index >= habitDays.length) return;
    habitDays[index] = !habitDays[index];
    notifyListeners();
  }

  void toggleTask(int index) {
    if (index < 0 || index >= agendaTasks.length) return;
    agendaTasks[index].done = !agendaTasks[index].done;
    notifyListeners();
  }

  void toggleMediaPlay() {
    _isMediaPlaying = !_isMediaPlaying;
    notifyListeners();
  }

  void nextTrack() {
    _mediaTrackIndex = (_mediaTrackIndex + 1) % sampleTracks.length;
    _mediaProgress = 0.08;
    _isMediaPlaying = true;
    notifyListeners();
  }

  // Settings Actions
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

    await Future.delayed(const Duration(milliseconds: 900));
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
    _seedDefaultPinned();
    await _persistPinned();
    try {
      await HomeWidget.saveWidgetData<String>('tilecraft_small_img', null);
      await HomeWidget.saveWidgetData<String>('tilecraft_medium_img', null);
      await HomeWidget.saveWidgetData<String>('tilecraft_large_img', null);
    } catch (_) {}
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

  /// Renders the exact Flutter widget to a high-DPI PNG and pushes it to the
  /// native Android/iOS Home Screen widget provider + opens Android Pin Dialog.
  Future<String> pinWidgetToHomeScreen({
    required PinnedWidgetConfig config,
    required Widget widgetToRender,
    bool triggerSystemPinDialog = true,
  }) async {
    final existingIdx =
        _pinnedWidgets.indexWhere((e) => e.instanceId == config.instanceId);
    if (existingIdx >= 0) {
      _pinnedWidgets[existingIdx] = config;
    } else {
      _pinnedWidgets.insert(0, config);
    }
    await _persistPinned();
    notifyListeners();

    try {
      await HomeWidget.renderFlutterWidget(
        Material(
          color: Colors.transparent,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: widgetToRender,
          ),
        ),
        key: config.size.homeWidgetImageKey,
        logicalSize: config.size.renderLogicalSize,
        pixelRatio: 2.5,
      );

      final spec = TileCatalog.byId(config.tileId);
      await HomeWidget.saveWidgetData<String>(
        '${config.size.homeWidgetImageKey}_title',
        spec.title,
      );

      await HomeWidget.updateWidget(
        androidName: config.size.androidProviderName,
        qualifiedAndroidName: config.size.androidQualifiedName,
      );

      if (triggerSystemPinDialog) {
        final supported = await HomeWidget.isRequestPinWidgetSupported();
        if (supported == true) {
          await HomeWidget.requestPinWidget(
            androidName: config.size.androidProviderName,
            qualifiedAndroidName: config.size.androidQualifiedName,
          );
          return 'Widget rendered & pin dialog opened!';
        }
      }
      return 'Widget saved & synced to ${config.size.label} slot!';
    } catch (_) {
      return 'Saved to My Widgets! Add Tilecraft (${config.size.label}) from your Home Screen widget picker.';
    }
  }

  // Formatting Helpers (zero intl version issues)
  String formatClock(DateTime dt, {required bool use24h}) {
    final h = use24h
        ? dt.hour
        : (dt.hour % 12 == 0 ? 12 : dt.hour % 12);
    final hh = h.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  String formatSeconds(DateTime dt) => ':${dt.second.toString().padLeft(2, '0')}';

  String weekdayShort(DateTime dt) {
    const days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    return days[(dt.weekday - 1).clamp(0, 6)];
  }

  String weekdayFull(DateTime dt) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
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
