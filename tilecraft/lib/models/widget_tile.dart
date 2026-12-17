import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum TileCollection {
  clocks,
  weather,
  focus,
  health,
  media,
}

extension TileCollectionX on TileCollection {
  String get title => switch (this) {
        TileCollection.clocks => 'Clocks & Time',
        TileCollection.weather => 'Weather & Sky',
        TileCollection.focus => 'Focus & Tasks',
        TileCollection.health => 'Health & Activity',
        TileCollection.media => 'Media & Photos',
      };

  String get studioTitle => switch (this) {
        TileCollection.clocks => 'Clocks & Time',
        TileCollection.weather => 'Weather & Sky',
        TileCollection.focus => 'Focus & Tasks',
        TileCollection.health => 'Health & Habits',
        TileCollection.media => 'Media & Device',
      };

  int get collectionNumber => index + 1;

  IconData get icon => switch (this) {
        TileCollection.clocks => Icons.schedule_rounded,
        TileCollection.weather => Icons.wb_sunny_rounded,
        TileCollection.focus => Icons.check_circle_outline_rounded,
        TileCollection.health => Icons.favorite_outline_rounded,
        TileCollection.media => Icons.graphic_eq_rounded,
      };
}

enum TileSize {
  small2x2,
  medium4x2,
  large4x4,
}

extension TileSizeX on TileSize {
  String get label => switch (this) {
        TileSize.small2x2 => 'Small 2×2',
        TileSize.medium4x2 => 'Medium 4×2',
        TileSize.large4x4 => 'Large 4×4',
      };

  String get shortLabel => switch (this) {
        TileSize.small2x2 => '2×2',
        TileSize.medium4x2 => 'MEDIUM 4×2',
        TileSize.large4x4 => 'LARGE 4×4',
      };

  String get compactLabel => switch (this) {
        TileSize.small2x2 => '2×2',
        TileSize.medium4x2 => '4×2',
        TileSize.large4x4 => '4×4',
      };

  double get aspectRatio => switch (this) {
        TileSize.small2x2 => 1.0,
        TileSize.medium4x2 => 2.08,
        TileSize.large4x4 => 1.0,
      };

  Size get renderLogicalSize => switch (this) {
        TileSize.small2x2 => const Size(190, 190),
        TileSize.medium4x2 => const Size(380, 185),
        TileSize.large4x4 => const Size(380, 360),
      };

  String get androidProviderName => switch (this) {
        TileSize.small2x2 => 'TilecraftSmallWidgetProvider',
        TileSize.medium4x2 => 'TilecraftMediumWidgetProvider',
        TileSize.large4x4 => 'TilecraftLargeWidgetProvider',
      };

  String get androidQualifiedName =>
      'com.tilecraft.tilecraft.$androidProviderName';

  String get homeWidgetImageKey => switch (this) {
        TileSize.small2x2 => 'tilecraft_small_img',
        TileSize.medium4x2 => 'tilecraft_medium_img',
        TileSize.large4x4 => 'tilecraft_large_img',
      };
}

class WidgetTileSpec {
  final String id;
  final String title;
  final String subtitle;
  final TileCollection collection;
  final TileSize defaultSize;
  final TileThemeVariant defaultTheme;
  final String categoryTag;
  final bool featuredInStudio;

  const WidgetTileSpec({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.collection,
    required this.defaultSize,
    required this.defaultTheme,
    this.categoryTag = '',
    this.featuredInStudio = false,
  });
}

class PinnedWidgetConfig {
  final String instanceId;
  final int? androidWidgetId;
  final String tileId;
  final TileSize size;
  final TileThemeVariant theme;
  final String? backgroundPhotoPath;
  final bool showLiveSeconds;
  final bool use24HourClock;
  final DateTime pinnedAt;

  const PinnedWidgetConfig({
    required this.instanceId,
    this.androidWidgetId,
    required this.tileId,
    required this.size,
    required this.theme,
    this.backgroundPhotoPath,
    this.showLiveSeconds = true,
    this.use24HourClock = false,
    required this.pinnedAt,
  });

  PinnedWidgetConfig copyWith({
    String? instanceId,
    int? androidWidgetId,
    String? tileId,
    TileSize? size,
    TileThemeVariant? theme,
    String? backgroundPhotoPath,
    bool clearPhoto = false,
    bool? showLiveSeconds,
    bool? use24HourClock,
    DateTime? pinnedAt,
  }) {
    return PinnedWidgetConfig(
      instanceId: instanceId ?? this.instanceId,
      androidWidgetId: androidWidgetId ?? this.androidWidgetId,
      tileId: tileId ?? this.tileId,
      size: size ?? this.size,
      theme: theme ?? this.theme,
      backgroundPhotoPath:
          clearPhoto ? null : (backgroundPhotoPath ?? this.backgroundPhotoPath),
      showLiveSeconds: showLiveSeconds ?? this.showLiveSeconds,
      use24HourClock: use24HourClock ?? this.use24HourClock,
      pinnedAt: pinnedAt ?? this.pinnedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'instanceId': instanceId,
        'androidWidgetId': androidWidgetId,
        'tileId': tileId,
        'size': size.index,
        'theme': theme.index,
        'backgroundPhotoPath': backgroundPhotoPath,
        'showLiveSeconds': showLiveSeconds,
        'use24HourClock': use24HourClock,
        'pinnedAt': pinnedAt.toIso8601String(),
      };

  factory PinnedWidgetConfig.fromJson(Map<String, dynamic> json) {
    return PinnedWidgetConfig(
      instanceId: json['instanceId'] as String,
      androidWidgetId: (json['androidWidgetId'] as num?)?.toInt(),
      tileId: json['tileId'] as String,
      size: TileSize.values[(json['size'] as int).clamp(0, 2)],
      theme: TileThemeVariant.values[(json['theme'] as int).clamp(0, 3)],
      backgroundPhotoPath: json['backgroundPhotoPath'] as String?,
      showLiveSeconds: json['showLiveSeconds'] as bool? ?? true,
      use24HourClock: json['use24HourClock'] as bool? ?? false,
      pinnedAt: DateTime.tryParse(json['pinnedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class TileCatalog {
  static const List<WidgetTileSpec> all = [
    // ================= 1. CLOCKS & TIME (20) =================
    WidgetTileSpec(
      id: 'minimal_flip_clock',
      title: 'Minimal Flip Clock',
      subtitle: 'San Francisco · PST live flip digits',
      collection: TileCollection.clocks,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.slate,
      featuredInStudio: true,
    ),
    WidgetTileSpec(
      id: 'swiss_dial',
      title: 'Swiss Dial',
      subtitle: 'Precision analog railway watch',
      collection: TileCollection.clocks,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
      featuredInStudio: true,
    ),
    WidgetTileSpec(
      id: 'pomodoro',
      title: 'Pomodoro',
      subtitle: 'Deep Focus 25:00 interactive timer',
      collection: TileCollection.clocks,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.citrus,
      featuredInStudio: true,
    ),
    WidgetTileSpec(
      id: 'global_studio_board',
      title: 'Global Studio Board',
      subtitle: 'New York, London, Tokyo & Sydney',
      collection: TileCollection.clocks,
      defaultSize: TileSize.large4x4,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'tokyo_trip',
      title: 'Tokyo Trip',
      subtitle: 'Countdown to Jan 14, 2027',
      collection: TileCollection.clocks,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'binary_matrix',
      title: 'Binary Matrix',
      subtitle: 'LED dot-matrix binary time',
      collection: TileCollection.clocks,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.slate,
    ),
    WidgetTileSpec(
      id: 'solar_daylight_arc',
      title: 'Solar Daylight Arc',
      subtitle: 'Live sun curve · Sunrise to sunset',
      collection: TileCollection.clocks,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'morning_alarm',
      title: 'Morning Alarm',
      subtitle: 'Next wake alarm 06:30',
      collection: TileCollection.clocks,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'year_progress',
      title: 'Year Progress',
      subtitle: 'Days elapsed this year',
      collection: TileCollection.clocks,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'nixie_glow_bar',
      title: 'Nixie Glow Bar',
      subtitle: 'Retro luminous tube clock',
      collection: TileCollection.clocks,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.slate,
    ),
    WidgetTileSpec(
      id: 'chronograph',
      title: 'Chronograph',
      subtitle: 'Tap to start/pause stopwatch',
      collection: TileCollection.clocks,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'sleep_cue',
      title: 'Sleep Cue',
      subtitle: 'Wind down target 22:45',
      collection: TileCollection.clocks,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.slate,
    ),
    WidgetTileSpec(
      id: 'sf_london_overlap',
      title: 'SF — London Overlap',
      subtitle: 'Team sync working hours',
      collection: TileCollection.clocks,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'week_tracker',
      title: 'Week Tracker',
      subtitle: 'ISO calendar week badge',
      collection: TileCollection.clocks,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.citrus,
    ),
    WidgetTileSpec(
      id: 'zulu_clock',
      title: 'Zulu Clock',
      subtitle: 'Live UTC aviation reference',
      collection: TileCollection.clocks,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'atelier_desk_clock',
      title: 'Atelier Desk Clock',
      subtitle: 'Dual analog + digital studio dial',
      collection: TileCollection.clocks,
      defaultSize: TileSize.large4x4,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'quick_break',
      title: 'Quick Break',
      subtitle: '15m reset countdown',
      collection: TileCollection.clocks,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'mayas_bday',
      title: "Maya's Bday",
      subtitle: '12 days remaining',
      collection: TileCollection.clocks,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'dual_timers',
      title: 'Dual Timers',
      subtitle: 'Brew & Stretch kitchen timers',
      collection: TileCollection.clocks,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'quarter_to_ten',
      title: 'Quarter to Ten',
      subtitle: 'Typographic word clock',
      collection: TileCollection.clocks,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.citrus,
    ),

    // ================= 2. WEATHER & SKY (20) =================
    WidgetTileSpec(
      id: 'sf_weather',
      title: 'San Francisco',
      subtitle: 'Hourly sky forecast · Clear 68°',
      collection: TileCollection.weather,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.slate,
      featuredInStudio: true,
    ),
    WidgetTileSpec(
      id: 'air_quality',
      title: 'Air Quality',
      subtitle: 'AQI 24 · Good clean air',
      collection: TileCollection.weather,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
      featuredInStudio: true,
    ),
    WidgetTileSpec(
      id: 'uv_index',
      title: 'UV Index',
      subtitle: '4 Moderate · Sun protection',
      collection: TileCollection.weather,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.citrus,
    ),
    WidgetTileSpec(
      id: 'five_day_outlook',
      title: '5-Day Sky Outlook',
      subtitle: 'Temperature range bar forecast',
      collection: TileCollection.weather,
      defaultSize: TileSize.large4x4,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'wind_compass',
      title: 'Wind Compass',
      subtitle: '12 mph NW breeze vector',
      collection: TileCollection.weather,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.slate,
    ),
    WidgetTileSpec(
      id: 'dew_point',
      title: 'Dew Point',
      subtitle: '62% humidity · 51° dew',
      collection: TileCollection.weather,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'rain_radar_pulse',
      title: 'Rain Radar Pulse',
      subtitle: 'Next 6 hours precipitation bars',
      collection: TileCollection.weather,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'lunar_phase',
      title: 'Lunar Phase',
      subtitle: '78% Waxing Gibbous',
      collection: TileCollection.weather,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.slate,
    ),
    WidgetTileSpec(
      id: 'barometer',
      title: 'Barometer',
      subtitle: '1018 hPa · Steady pressure',
      collection: TileCollection.weather,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'golden_hour',
      title: 'Golden Hour',
      subtitle: 'Soft evening light at 16:52',
      collection: TileCollection.weather,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.citrus,
      featuredInStudio: true,
    ),
    WidgetTileSpec(
      id: 'visibility',
      title: 'Visibility',
      subtitle: '10 mi crystal horizon',
      collection: TileCollection.weather,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'feels_like',
      title: 'Feels Like',
      subtitle: '66° apparent temp',
      collection: TileCollection.weather,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.slate,
    ),
    WidgetTileSpec(
      id: 'ocean_swell',
      title: 'Ocean Swell & Tide',
      subtitle: 'High tide 14:20 · 4.8 ft',
      collection: TileCollection.weather,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'pollen_index',
      title: 'Pollen Index',
      subtitle: 'Low · Tree 1.2 · Grass 0.4',
      collection: TileCollection.weather,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'frost_risk',
      title: 'Frost Risk',
      subtitle: '0% overnight freeze chance',
      collection: TileCollection.weather,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'saved_cities_weather',
      title: 'Saved Cities Weather',
      subtitle: 'Tokyo 58° & London 49°',
      collection: TileCollection.weather,
      defaultSize: TileSize.large4x4,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'storm_radar',
      title: 'Storm Radar',
      subtitle: 'Clear skies within 50 mi',
      collection: TileCollection.weather,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'cloud_cover',
      title: 'Cloud Cover',
      subtitle: '14% light cirrus veil',
      collection: TileCollection.weather,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.citrus,
    ),
    WidgetTileSpec(
      id: 'dry_bike_ride',
      title: 'Dry Bike Ride Home',
      subtitle: '17:30 · Light tailwind 6 mph',
      collection: TileCollection.weather,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'stargazing_tonight',
      title: 'Clear Stargazing Tonight',
      subtitle: 'Peak visibility 21:00–00:30',
      collection: TileCollection.weather,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.slate,
    ),

    // ================= 3. FOCUS & TASKS (20) =================
    WidgetTileSpec(
      id: 'habit_streak_grid',
      title: 'Habit Streak Grid',
      subtitle: 'Interactive weekly habit pills',
      collection: TileCollection.focus,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'device_power',
      title: 'Device Power',
      subtitle: 'Live phone battery readout',
      collection: TileCollection.focus,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.slate,
    ),
    WidgetTileSpec(
      id: 'sticky_note',
      title: 'Sticky Note',
      subtitle: 'Quick pinned reminder note',
      collection: TileCollection.focus,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.citrus,
    ),
    WidgetTileSpec(
      id: 'todays_agenda',
      title: "Today's Agenda",
      subtitle: 'Interactive checklist & next event',
      collection: TileCollection.focus,
      defaultSize: TileSize.large4x4,
      defaultTheme: TileThemeVariant.white,
      featuredInStudio: true,
    ),
    WidgetTileSpec(
      id: 'deep_work',
      title: 'Deep Work',
      subtitle: '3.5h focused session log',
      collection: TileCollection.focus,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'wednesday_date',
      title: 'Minimal Date',
      subtitle: 'Today calendar card',
      collection: TileCollection.focus,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'screen_time_budget',
      title: 'Screen Time Budget',
      subtitle: '1h 42m · Under daily goal',
      collection: TileCollection.focus,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.slate,
      featuredInStudio: true,
    ),
    WidgetTileSpec(
      id: 'book_progress',
      title: 'Book Progress',
      subtitle: '64% current reading chapter',
      collection: TileCollection.focus,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'unread_mail',
      title: 'Unread Mail',
      subtitle: '04 priority inbox threads',
      collection: TileCollection.focus,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'daily_quote',
      title: 'Daily Quote',
      subtitle: 'Minimalist design wisdom',
      collection: TileCollection.focus,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.citrus,
    ),
    WidgetTileSpec(
      id: 'new_thought',
      title: '+ New Thought',
      subtitle: 'Voice or quick text capture',
      collection: TileCollection.focus,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'focus_score',
      title: 'Focus Score',
      subtitle: '92 daily flow index',
      collection: TileCollection.focus,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.slate,
    ),
    WidgetTileSpec(
      id: 'code_commit_pulse',
      title: 'Code Commit Pulse',
      subtitle: '42 commits this week',
      collection: TileCollection.focus,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'saved_links',
      title: 'Saved Links',
      subtitle: '19 bookmarked reads',
      collection: TileCollection.focus,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'next_meeting',
      title: 'Calendar 14:00',
      subtitle: 'Design Sprint · Room 4B',
      collection: TileCollection.focus,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'sprint_board',
      title: 'Sprint Board',
      subtitle: 'Kanban To Do · Doing · Done',
      collection: TileCollection.focus,
      defaultSize: TileSize.large4x4,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'sprints_today',
      title: 'Sprints Today',
      subtitle: '06 completed pomodoros',
      collection: TileCollection.focus,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.citrus,
    ),
    WidgetTileSpec(
      id: 'cloud_drive',
      title: 'Cloud Drive',
      subtitle: '72% synced storage',
      collection: TileCollection.focus,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'weekly_spend',
      title: 'Weekly Spend',
      subtitle: '\$215 · Under budget by \$45',
      collection: TileCollection.focus,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'quick_workflow_dock',
      title: 'Quick Workflow Dock',
      subtitle: 'Scan · Voice Memo · Focus Mode',
      collection: TileCollection.focus,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.slate,
    ),

    // ================= 4. HEALTH & ACTIVITY (20) =================
    WidgetTileSpec(
      id: 'activity_rings',
      title: 'Activity Rings',
      subtitle: '540 kcal · 42 min · 9/12 hr',
      collection: TileCollection.health,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.slate,
      featuredInStudio: true,
    ),
    WidgetTileSpec(
      id: 'step_counter',
      title: 'Step Counter',
      subtitle: 'Tap to log steps · Daily goal',
      collection: TileCollection.health,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
      featuredInStudio: true,
    ),
    WidgetTileSpec(
      id: 'hydration',
      title: 'Hydration',
      subtitle: 'Tap to log +0.2L water',
      collection: TileCollection.health,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.citrus,
      featuredInStudio: true,
    ),
    WidgetTileSpec(
      id: 'sleep_recovery',
      title: 'Sleep & Recovery',
      subtitle: '7h 48m total · Deep & REM',
      collection: TileCollection.health,
      defaultSize: TileSize.large4x4,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'resting_pulse',
      title: 'Resting Pulse',
      subtitle: '64 bpm optimal zone',
      collection: TileCollection.health,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.slate,
    ),
    WidgetTileSpec(
      id: 'breathwork',
      title: 'Breathwork',
      subtitle: '12m · 4-7-8 calm rhythm',
      collection: TileCollection.health,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'weekly_run_log',
      title: 'Weekly Run Log',
      subtitle: '24.6 km distance bars',
      collection: TileCollection.health,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'stand_hours',
      title: 'Stand Hours',
      subtitle: '9/12 active hours today',
      collection: TileCollection.health,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'macro_pulse',
      title: 'Macro Pulse',
      subtitle: '95g / 130g daily protein',
      collection: TileCollection.health,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'peak_training',
      title: 'Peak Training Day',
      subtitle: 'Readiness 94 · HRV +8 ms',
      collection: TileCollection.health,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.citrus,
    ),
    WidgetTileSpec(
      id: 'active_kcal',
      title: 'Active Kcal',
      subtitle: '540 active calories burned',
      collection: TileCollection.health,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'caffeine',
      title: 'Caffeine',
      subtitle: '120 mg · 2 espresso shots',
      collection: TileCollection.health,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'morning_cycling',
      title: 'Morning Cycling Log',
      subtitle: '18.4 km · Avg 24.2 km/h',
      collection: TileCollection.health,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.slate,
    ),
    WidgetTileSpec(
      id: 'blood_oxygen',
      title: 'Blood Oxygen',
      subtitle: '99% SpO2 steady reading',
      collection: TileCollection.health,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'mobility_flow',
      title: 'Mobility Flow',
      subtitle: '14 day stretch streak',
      collection: TileCollection.health,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.citrus,
    ),
    WidgetTileSpec(
      id: 'strength_split',
      title: 'Strength Split',
      subtitle: 'Push 45m · Pull 50m · Legs 40m',
      collection: TileCollection.health,
      defaultSize: TileSize.large4x4,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'vitamins',
      title: 'Vitamins',
      subtitle: '2/2 daily supplements taken',
      collection: TileCollection.health,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'vo2_max',
      title: 'VO2 Max',
      subtitle: '48 superior cardio fitness',
      collection: TileCollection.health,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.slate,
    ),
    WidgetTileSpec(
      id: 'fasting_window',
      title: 'Fasting Window 16:8',
      subtitle: '13h 20m elapsed fasting',
      collection: TileCollection.health,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'tempo_pace',
      title: '5K Tempo Pace',
      subtitle: 'Best split 4:28 /km',
      collection: TileCollection.health,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.white,
    ),

    // ================= 5. MEDIA & PHOTOS (20) =================
    WidgetTileSpec(
      id: 'now_playing',
      title: 'Midnight Sun · Lo-Fi',
      subtitle: 'Interactive play/pause mini player',
      collection: TileCollection.media,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.slate,
      featuredInStudio: true,
    ),
    WidgetTileSpec(
      id: 'photo_frame',
      title: 'Photo Frame',
      subtitle: 'Minimal custom photo frame',
      collection: TileCollection.media,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'podcast_player',
      title: 'Design Matters',
      subtitle: 'Ep. 412 · Studio talks',
      collection: TileCollection.media,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.citrus,
    ),
    WidgetTileSpec(
      id: 'wallpaper_collage',
      title: 'Wallpaper Collage',
      subtitle: '4-frame custom photo grid',
      collection: TileCollection.media,
      defaultSize: TileSize.large4x4,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'rainforest_sound',
      title: 'Rainforest',
      subtitle: 'Ambient focus soundscape',
      collection: TileCollection.media,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.slate,
    ),
    WidgetTileSpec(
      id: 'polaroid',
      title: 'Polaroid',
      subtitle: 'Instant film aesthetic frame',
      collection: TileCollection.media,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
      featuredInStudio: true,
    ),
    WidgetTileSpec(
      id: 'audio_equalizer',
      title: 'Audio Equalizer',
      subtitle: 'Studio Bass · Active live bars',
      collection: TileCollection.media,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'fm_tuner',
      title: 'FM Tuner',
      subtitle: '98.5 MHz analog station',
      collection: TileCollection.media,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'curated_drops',
      title: 'Curated Drops',
      subtitle: '12 fresh weekly albums',
      collection: TileCollection.media,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'sunday_mixtape',
      title: 'Sunday Morning Acoustics',
      subtitle: '24 tracks · 1h 28m mixtape',
      collection: TileCollection.media,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.slate,
    ),
    WidgetTileSpec(
      id: 'solaris_ep',
      title: 'Solaris EP',
      subtitle: 'Khruangbin · 01:18',
      collection: TileCollection.media,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'earbuds_battery',
      title: 'Earbuds',
      subtitle: '92% Left & Right charge',
      collection: TileCollection.media,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.citrus,
      featuredInStudio: true,
    ),
    WidgetTileSpec(
      id: 'analog_roll',
      title: '35mm Analog Roll',
      subtitle: '24 of 36 exposures left',
      collection: TileCollection.media,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'id_track',
      title: 'ID Track',
      subtitle: 'Listen now · Song recognizer',
      collection: TileCollection.media,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.slate,
    ),
    WidgetTileSpec(
      id: 'voice_memo',
      title: 'Voice Memo',
      subtitle: '00:00 quick audio note',
      collection: TileCollection.media,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'studio_moodboard',
      title: 'Studio Moodboard',
      subtitle: 'Curated color & texture grid',
      collection: TileCollection.media,
      defaultSize: TileSize.large4x4,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'media_vol',
      title: 'Media Vol',
      subtitle: '65% output gain level',
      collection: TileCollection.media,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'up_next',
      title: 'Up Next',
      subtitle: '14 tracks queued',
      collection: TileCollection.media,
      defaultSize: TileSize.small2x2,
      defaultTheme: TileThemeVariant.white,
    ),
    WidgetTileSpec(
      id: 'audiobook_chapter',
      title: 'Chapter 08 · Deep Craft',
      subtitle: '24m remaining · 1.2× speed',
      collection: TileCollection.media,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.citrus,
    ),
    WidgetTileSpec(
      id: 'live_lyrics',
      title: 'Live Lyrics',
      subtitle: 'Synced line-by-line display',
      collection: TileCollection.media,
      defaultSize: TileSize.medium4x2,
      defaultTheme: TileThemeVariant.white,
    ),
  ];

  static WidgetTileSpec byId(String id) {
    return all.firstWhere(
      (w) => w.id == id,
      orElse: () => all.first,
    );
  }

  static List<WidgetTileSpec> byCollection(TileCollection c) {
    return all.where((w) => w.collection == c).toList();
  }
}
