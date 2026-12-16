import 'package:flutter/material.dart';
import '../models/widget_tile.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import 'tiles/clocks_tiles.dart';
import 'tiles/focus_tiles.dart';
import 'tiles/health_tiles.dart';
import 'tiles/media_tiles.dart';
import 'tiles/tile_chrome.dart';
import 'tiles/weather_tiles.dart';

class TileRenderer extends StatelessWidget {
  final WidgetTileSpec spec;
  final AppState state;
  final TileSize? sizeOverride;
  final TileThemeVariant? themeOverride;
  final String? backgroundPhotoPath;
  final bool showLiveSeconds;
  final bool? use24HourClock;
  final bool interactive;
  final VoidCallback? onTap;

  const TileRenderer({
    super.key,
    required this.spec,
    required this.state,
    this.sizeOverride,
    this.themeOverride,
    this.backgroundPhotoPath,
    this.showLiveSeconds = true,
    this.use24HourClock,
    this.interactive = true,
    this.onTap,
  });

  factory TileRenderer.fromPinned({
    Key? key,
    required PinnedWidgetConfig config,
    required AppState state,
    bool interactive = true,
    VoidCallback? onTap,
  }) {
    return TileRenderer(
      key: key,
      spec: TileCatalog.byId(config.tileId),
      state: state,
      sizeOverride: config.size,
      themeOverride: config.theme,
      backgroundPhotoPath: config.backgroundPhotoPath,
      showLiveSeconds: config.showLiveSeconds,
      use24HourClock: config.use24HourClock,
      interactive: interactive,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final effectiveSize = sizeOverride ?? spec.defaultSize;
    final effectiveTheme = themeOverride ?? spec.defaultTheme;
    final use24h = use24HourClock ?? state.use24HourDefault;

    final ctx = TileRenderContext(
      spec: spec,
      state: state,
      size: effectiveSize,
      theme: effectiveTheme,
      backgroundPhotoPath: backgroundPhotoPath,
      showLiveSeconds: showLiveSeconds,
      use24HourClock: use24h,
      interactive: interactive,
    );

    final Widget body = switch (spec.collection) {
      TileCollection.clocks => buildClockTile(ctx),
      TileCollection.weather => buildWeatherTile(ctx),
      TileCollection.focus => buildFocusTile(ctx),
      TileCollection.health => buildHealthTile(ctx),
      TileCollection.media => buildMediaTile(ctx),
    };

    return TileShell(
      ctx: ctx,
      onTap: onTap,
      child: body,
    );
  }
}

/// Height helper matching Tilecraft's exact gallery proportions
double tileCardHeight(TileSize size) => switch (size) {
      TileSize.small2x2 => 164,
      TileSize.medium4x2 => 142,
      TileSize.large4x4 => 236,
    };
