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
  final bool useRealData;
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
    this.useRealData = false,
    this.onTap,
  });

  factory TileRenderer.fromPinned({
    Key? key,
    required PinnedWidgetConfig config,
    required AppState state,
    bool interactive = true,
    bool useRealData = true,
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
      useRealData: useRealData,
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
      useRealData: useRealData,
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

/// Enforces exact 2x2 (1:1), 4x2 (2.08:1), and 4x4 (1:1) proportions everywhere.
class SizedTileFrame extends StatelessWidget {
  final TileSize size;
  final Widget child;
  final double? maxSmallWidth;
  final double? maxLargeWidth;

  const SizedTileFrame({
    super.key,
    required this.size,
    required this.child,
    this.maxSmallWidth,
    this.maxLargeWidth,
  });

  @override
  Widget build(BuildContext context) {
    if (size == TileSize.small2x2 && maxSmallWidth != null) {
      return Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxSmallWidth!),
          child: AspectRatio(aspectRatio: size.aspectRatio, child: child),
        ),
      );
    }
    if (size == TileSize.large4x4 && maxLargeWidth != null) {
      return Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxLargeWidth!),
          child: AspectRatio(aspectRatio: size.aspectRatio, child: child),
        ),
      );
    }
    return AspectRatio(
      aspectRatio: size.aspectRatio,
      child: child,
    );
  }
}
