import 'dart:io';
import 'package:flutter/services.dart';
import '../models/widget_tile.dart';
import '../theme/app_theme.dart';

class NativeLiveData {
  final int steps;
  final bool hasStepPermission;
  final int battery;
  final bool isCharging;
  final int mediaVol;
  final bool isAudioActive;
  final String mediaTitle;
  final String mediaArtist;
  final String mediaAlbum;
  final bool mediaHasSession;
  final bool hasNotificationAccess;
  final int storagePct;
  final String storageLabel;
  final bool hasWeather;
  final String city;
  final int tempC;
  final int feelsC;
  final String condition;
  final int highC;
  final int lowC;
  final int humidity;
  final int dewC;
  final int windKmh;
  final String windDir;
  final int pressure;
  final int cloud;
  final int uv;
  final int visKm;
  final int aqi;
  final String sunrise;
  final String sunset;
  final String hourlyJson;
  final String dailyJson;
  final String citiesJson;
  final String userDataJson;

  const NativeLiveData({
    this.steps = 0,
    this.hasStepPermission = false,
    this.battery = 86,
    this.isCharging = false,
    this.mediaVol = 65,
    this.isAudioActive = false,
    this.mediaTitle = 'No Media Playing',
    this.mediaArtist = 'Open any music app',
    this.mediaAlbum = '',
    this.mediaHasSession = false,
    this.hasNotificationAccess = false,
    this.storagePct = 0,
    this.storageLabel = '--',
    this.hasWeather = false,
    this.city = 'Local Sky',
    this.tempC = 0,
    this.feelsC = 0,
    this.condition = 'Syncing...',
    this.highC = 0,
    this.lowC = 0,
    this.humidity = 0,
    this.dewC = 0,
    this.windKmh = 0,
    this.windDir = 'N',
    this.pressure = 1013,
    this.cloud = 0,
    this.uv = 0,
    this.visKm = 10,
    this.aqi = 0,
    this.sunrise = '06:45',
    this.sunset = '18:10',
    this.hourlyJson = '[]',
    this.dailyJson = '[]',
    this.citiesJson = '[]',
    this.userDataJson = '',
  });

  factory NativeLiveData.fromMap(Map<dynamic, dynamic> map) {
    return NativeLiveData(
      steps: (map['steps'] as num?)?.toInt() ?? 0,
      hasStepPermission: map['hasStepPermission'] as bool? ?? false,
      battery: (map['battery'] as num?)?.toInt() ?? 86,
      isCharging: map['isCharging'] as bool? ?? false,
      mediaVol: (map['mediaVol'] as num?)?.toInt() ?? 65,
      isAudioActive: map['isAudioActive'] as bool? ?? false,
      mediaTitle: map['mediaTitle'] as String? ?? 'No Media Playing',
      mediaArtist: map['mediaArtist'] as String? ?? 'Open any music app',
      mediaAlbum: map['mediaAlbum'] as String? ?? '',
      mediaHasSession: map['mediaHasSession'] as bool? ?? false,
      hasNotificationAccess: map['hasNotificationAccess'] as bool? ?? false,
      storagePct: (map['storagePct'] as num?)?.toInt() ?? 0,
      storageLabel: map['storageLabel'] as String? ?? '--',
      hasWeather: map['hasWeather'] as bool? ?? false,
      city: map['city'] as String? ?? 'Local Sky',
      tempC: (map['tempC'] as num?)?.toInt() ?? 0,
      feelsC: (map['feelsC'] as num?)?.toInt() ?? 0,
      condition: map['condition'] as String? ?? 'Syncing...',
      highC: (map['highC'] as num?)?.toInt() ?? 0,
      lowC: (map['lowC'] as num?)?.toInt() ?? 0,
      humidity: (map['humidity'] as num?)?.toInt() ?? 0,
      dewC: (map['dewC'] as num?)?.toInt() ?? 0,
      windKmh: (map['windKmh'] as num?)?.toInt() ?? 0,
      windDir: map['windDir'] as String? ?? 'N',
      pressure: (map['pressure'] as num?)?.toInt() ?? 1013,
      cloud: (map['cloud'] as num?)?.toInt() ?? 0,
      uv: (map['uv'] as num?)?.toInt() ?? 0,
      visKm: (map['visKm'] as num?)?.toInt() ?? 10,
      aqi: (map['aqi'] as num?)?.toInt() ?? 0,
      sunrise: map['sunrise'] as String? ?? '06:45',
      sunset: map['sunset'] as String? ?? '18:10',
      hourlyJson: map['hourlyJson'] as String? ?? '[]',
      dailyJson: map['dailyJson'] as String? ?? '[]',
      citiesJson: map['citiesJson'] as String? ?? '[]',
      userDataJson: map['userDataJson'] as String? ?? '',
    );
  }
}

class NativeBridge {
  static const MethodChannel _ch = MethodChannel('com.tilecraft/native');

  static void setCallbacks({
    required void Function(NativeLiveData data) onLiveDataChanged,
    required void Function(PinnedWidgetConfig config) onOpenWidgetEditor,
    required void Function(PinnedWidgetConfig config) onWidgetPinned,
  }) {
    if (!Platform.isAndroid) return;
    _ch.setMethodCallHandler((call) async {
      if (call.method == 'onLiveDataChanged' && call.arguments is Map) {
        onLiveDataChanged(NativeLiveData.fromMap(call.arguments as Map));
      } else if (call.method == 'openWidgetEditor' && call.arguments is Map) {
        onOpenWidgetEditor(configFromNativeMap(call.arguments as Map));
      } else if (call.method == 'onWidgetPinned' && call.arguments is Map) {
        onWidgetPinned(configFromNativeMap(call.arguments as Map));
      }
    });
  }

  static PinnedWidgetConfig configFromNativeMap(Map<dynamic, dynamic> m) {
    final sizeName = m['size'] as String? ?? 'medium4x2';
    final themeName = m['theme'] as String? ?? 'slate';
    final size = TileSize.values.firstWhere(
      (s) => s.name == sizeName,
      orElse: () => TileSize.medium4x2,
    );
    final theme = TileThemeVariant.values.firstWhere(
      (t) => t.name == themeName,
      orElse: () => TileThemeVariant.slate,
    );
    return PinnedWidgetConfig(
      instanceId: m['instanceId'] as String? ?? 'placed_${m['appWidgetId']}',
      androidWidgetId: (m['appWidgetId'] as num?)?.toInt(),
      tileId: m['tileId'] as String? ?? 'minimal_flip_clock',
      size: size,
      theme: theme,
      backgroundPhotoPath: (m['photoPath'] as String?)?.isNotEmpty == true
          ? m['photoPath'] as String
          : null,
      showLiveSeconds: m['showLiveSeconds'] as bool? ?? true,
      use24HourClock: m['use24HourClock'] as bool? ?? false,
      pinnedAt: DateTime.now(),
    );
  }

  static Map<String, dynamic> configToNativeMap(PinnedWidgetConfig cfg) => {
        'appWidgetId': cfg.androidWidgetId ?? -1,
        'instanceId': cfg.instanceId,
        'tileId': cfg.tileId,
        'size': cfg.size.name,
        'theme': cfg.theme.name,
        'photoPath': cfg.backgroundPhotoPath ?? '',
        'showLiveSeconds': cfg.showLiveSeconds,
        'use24HourClock': cfg.use24HourClock,
      };

  static Future<void> requestLivePermissions() async {
    if (!Platform.isAndroid) return;
    try {
      await _ch.invokeMethod('requestLivePermissions');
    } catch (_) {}
  }

  static Future<void> openNotificationAccess() async {
    if (!Platform.isAndroid) return;
    try {
      await _ch.invokeMethod('openNotificationAccess');
    } catch (_) {}
  }

  static Future<NativeLiveData?> mediaControl(String action) async {
    if (!Platform.isAndroid) return null;
    try {
      final res = await _ch.invokeMethod('mediaControl', {'action': action});
      if (res is Map) return NativeLiveData.fromMap(res);
    } catch (_) {}
    return null;
  }

  static Future<NativeLiveData?> adjustVolume(int delta) async {
    if (!Platform.isAndroid) return null;
    try {
      final res = await _ch.invokeMethod('adjustVolume', {'delta': delta});
      if (res is Map) return NativeLiveData.fromMap(res);
    } catch (_) {}
    return null;
  }

  static Future<void> openAlarmApp() async {
    if (!Platform.isAndroid) return;
    try {
      await _ch.invokeMethod('openAlarmApp');
    } catch (_) {}
  }

  static Future<void> openCameraApp() async {
    if (!Platform.isAndroid) return;
    try {
      await _ch.invokeMethod('openCameraApp');
    } catch (_) {}
  }

  static Future<NativeLiveData?> getLiveData() async {
    if (!Platform.isAndroid) return null;
    try {
      final res = await _ch.invokeMethod('getLiveData');
      if (res is Map) return NativeLiveData.fromMap(res);
    } catch (_) {}
    return null;
  }

  static Future<void> refreshWeather() async {
    if (!Platform.isAndroid) return;
    try {
      await _ch.invokeMethod('refreshWeather');
    } catch (_) {}
  }

  static Future<void> saveUserDataJson(
    String json, {
    bool refreshWeather = false,
  }) async {
    if (!Platform.isAndroid) return;
    try {
      await _ch.invokeMethod('saveUserDataJson', {
        'json': json,
        'refreshWeather': refreshWeather,
      });
    } catch (_) {}
  }

  static Future<PinnedWidgetConfig?> getPendingEditWidget() async {
    if (!Platform.isAndroid) return null;
    try {
      final res = await _ch.invokeMethod('getPendingEditWidget');
      if (res is Map) return configFromNativeMap(res);
    } catch (_) {}
    return null;
  }

  static Future<List<PinnedWidgetConfig>> getPlacedWidgets() async {
    if (!Platform.isAndroid) return const [];
    try {
      final res = await _ch.invokeListMethod<dynamic>('getPlacedWidgets');
      if (res != null) {
        final items = <PinnedWidgetConfig>[];
        for (final entry in res) {
          if (entry is Map) {
            items.add(configFromNativeMap(entry));
          }
        }
        return items;
      }
    } catch (_) {}
    return const [];
  }

  static Future<bool> updatePlacedWidget(PinnedWidgetConfig cfg) async {
    if (!Platform.isAndroid || cfg.androidWidgetId == null) return false;
    try {
      final ok = await _ch.invokeMethod('updatePlacedWidget', configToNativeMap(cfg));
      return ok == true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> pinNewWidget(PinnedWidgetConfig cfg) async {
    if (!Platform.isAndroid) return false;
    try {
      final ok = await _ch.invokeMethod('pinNewWidget', configToNativeMap(cfg));
      return ok == true;
    } catch (_) {
      return false;
    }
  }
}
