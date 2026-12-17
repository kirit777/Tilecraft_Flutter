import 'package:flutter/material.dart';
import '../models/widget_tile.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/tile_renderer.dart';
import '../widgets/tile_ui.dart';
import 'collection_screen.dart';
import 'customizer_screen.dart';

class GalleryScreen extends StatefulWidget {
  final AppState state;
  final VoidCallback onJumpToPinned;

  const GalleryScreen({
    super.key,
    required this.state,
    required this.onJumpToPinned,
  });

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openCustomizer(
    WidgetTileSpec spec, {
    TileSize? size,
    TileThemeVariant? theme,
  }) {
    Navigator.of(context).push(
      tilecraftRoute(
        WidgetCustomizerScreen(
          state: widget.state,
          spec: spec,
          existingConfig: (size != null || theme != null)
              ? PinnedWidgetConfig(
                  instanceId:
                      'pin_${spec.id}_${DateTime.now().millisecondsSinceEpoch}',
                  tileId: spec.id,
                  size: size ?? spec.defaultSize,
                  theme: theme ?? spec.defaultTheme,
                  pinnedAt: DateTime.now(),
                )
              : null,
        ),
      ),
    );
  }

  void _openCollection(TileCollection collection) {
    Navigator.of(context).push(
      tilecraftRoute(
        CollectionScreen(state: widget.state, collection: collection),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = widget.state;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.greeting,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? Colors.white60
                                    : AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              'Widget Studio',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.7,
                                color: isDark
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: widget.onJumpToPinned,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.citrus,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: const BoxDecoration(
                                  color: AppColors.citrusBadgeText,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${state.pinnedWidgets.length} Pinned',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.citrusBadgeText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    height: 46,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.slate : Colors.white,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFF1E2F4A)
                            : AppColors.border,
                      ),
                    ),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _query = v.trim()),
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.white : AppColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search clocks, weather, habits...',
                        hintStyle: TextStyle(
                          fontSize: 13.5,
                          color: isDark ? Colors.white38 : AppColors.textMuted,
                        ),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          size: 20,
                          color: isDark ? Colors.white54 : AppColors.textSecondary,
                        ),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close_rounded, size: 18),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() => _query = '');
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (_query.isNotEmpty)
            _buildSearchSliver(isDark)
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // 1. Clocks & Time
                  StaggeredFadeSlide(
                    index: 0,
                    child: _StudioSection(
                      title: 'Clocks & Time',
                      onSeeAll: () => _openCollection(TileCollection.clocks),
                      child: Column(
                        children: [
                          SizedTileFrame(
                            size: TileSize.medium4x2,
                            child: TileRenderer(
                              spec: TileCatalog.byId('minimal_flip_clock'),
                              state: state,
                              onTap: () => _openCustomizer(
                                TileCatalog.byId('minimal_flip_clock'),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: SizedTileFrame(
                                  size: TileSize.small2x2,
                                  child: TileRenderer(
                                    spec: TileCatalog.byId('swiss_dial'),
                                    state: state,
                                    onTap: () => _openCustomizer(
                                      TileCatalog.byId('swiss_dial'),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: SizedTileFrame(
                                  size: TileSize.small2x2,
                                  child: TileRenderer(
                                    spec: TileCatalog.byId('pomodoro'),
                                    state: state,
                                    onTap: () => _openCustomizer(
                                      TileCatalog.byId('pomodoro'),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 2. Weather & Sky
                  StaggeredFadeSlide(
                    index: 1,
                    child: _StudioSection(
                      title: 'Weather & Sky',
                      onSeeAll: () => _openCollection(TileCollection.weather),
                      child: Column(
                        children: [
                          SizedTileFrame(
                            size: TileSize.medium4x2,
                            child: TileRenderer(
                              spec: TileCatalog.byId('sf_weather'),
                              state: state,
                              onTap: () => _openCustomizer(
                                TileCatalog.byId('sf_weather'),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: SizedTileFrame(
                                  size: TileSize.small2x2,
                                  child: TileRenderer(
                                    spec: TileCatalog.byId('air_quality'),
                                    state: state,
                                    onTap: () => _openCustomizer(
                                      TileCatalog.byId('air_quality'),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: SizedTileFrame(
                                  size: TileSize.small2x2,
                                  child: TileRenderer(
                                    spec: TileCatalog.byId('golden_hour'),
                                    state: state,
                                    sizeOverride: TileSize.small2x2,
                                    themeOverride: TileThemeVariant.mist,
                                    onTap: () => _openCustomizer(
                                      TileCatalog.byId('golden_hour'),
                                      size: TileSize.small2x2,
                                      theme: TileThemeVariant.mist,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 3. Focus & Tasks
                  StaggeredFadeSlide(
                    index: 2,
                    child: _StudioSection(
                      title: 'Focus & Tasks',
                      onSeeAll: () => _openCollection(TileCollection.focus),
                      child: Column(
                        children: [
                          SizedTileFrame(
                            size: TileSize.medium4x2,
                            child: TileRenderer(
                              spec: TileCatalog.byId('todays_agenda'),
                              state: state,
                              sizeOverride: TileSize.medium4x2,
                              onTap: () => _openCustomizer(
                                TileCatalog.byId('todays_agenda'),
                                size: TileSize.medium4x2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedTileFrame(
                            size: TileSize.medium4x2,
                            child: TileRenderer(
                              spec: TileCatalog.byId('screen_time_budget'),
                              state: state,
                              onTap: () => _openCustomizer(
                                TileCatalog.byId('screen_time_budget'),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 4. Health & Habits
                  StaggeredFadeSlide(
                    index: 3,
                    child: _StudioSection(
                      title: 'Health & Habits',
                      onSeeAll: () => _openCollection(TileCollection.health),
                      child: Column(
                        children: [
                          SizedTileFrame(
                            size: TileSize.medium4x2,
                            child: TileRenderer(
                              spec: TileCatalog.byId('habit_streak_grid'),
                              state: state,
                              onTap: () => _openCustomizer(
                                TileCatalog.byId('habit_streak_grid'),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: SizedTileFrame(
                                  size: TileSize.small2x2,
                                  child: TileRenderer(
                                    spec: TileCatalog.byId('step_counter'),
                                    state: state,
                                    themeOverride: TileThemeVariant.mist,
                                    onTap: () => _openCustomizer(
                                      TileCatalog.byId('step_counter'),
                                      theme: TileThemeVariant.mist,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: SizedTileFrame(
                                  size: TileSize.small2x2,
                                  child: TileRenderer(
                                    spec: TileCatalog.byId('hydration'),
                                    state: state,
                                    onTap: () => _openCustomizer(
                                      TileCatalog.byId('hydration'),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 5. Media & Device
                  StaggeredFadeSlide(
                    index: 4,
                    child: _StudioSection(
                      title: 'Media & Device',
                      onSeeAll: () => _openCollection(TileCollection.media),
                      child: Column(
                        children: [
                          SizedTileFrame(
                            size: TileSize.medium4x2,
                            child: TileRenderer(
                              spec: TileCatalog.byId('now_playing'),
                              state: state,
                              onTap: () => _openCustomizer(
                                TileCatalog.byId('now_playing'),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: SizedTileFrame(
                                  size: TileSize.small2x2,
                                  child: TileRenderer(
                                    spec: TileCatalog.byId('device_power'),
                                    state: state,
                                    themeOverride: TileThemeVariant.white,
                                    onTap: () => _openCustomizer(
                                      TileCatalog.byId('device_power'),
                                      theme: TileThemeVariant.white,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: SizedTileFrame(
                                  size: TileSize.small2x2,
                                  child: TileRenderer(
                                    spec: TileCatalog.byId('polaroid'),
                                    state: state,
                                    onTap: () => _openCustomizer(
                                      TileCatalog.byId('polaroid'),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ]),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchSliver(bool isDark) {
    final q = _query.toLowerCase();
    final matches = TileCatalog.all.where((t) {
      return t.title.toLowerCase().contains(q) ||
          t.subtitle.toLowerCase().contains(q) ||
          t.collection.title.toLowerCase().contains(q);
    }).toList();

    if (matches.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Text(
            'No widgets match "$_query"',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white60 : AppColors.textSecondary,
            ),
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
      sliver: SliverList.separated(
        itemCount: matches.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, idx) {
          final spec = matches[idx];
          return SizedTileFrame(
            size: spec.defaultSize,
            maxSmallWidth: 184,
            child: TileRenderer(
              spec: spec,
              state: widget.state,
              onTap: () => _openCustomizer(spec),
            ),
          );
        },
      ),
    );
  }
}

class _StudioSection extends StatelessWidget {
  final String title;
  final VoidCallback onSeeAll;
  final Widget child;

  const _StudioSection({
    required this.title,
    required this.onSeeAll,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 17.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ),
            GestureDetector(
              onTap: onSeeAll,
              child: Row(
                children: const [
                  Text(
                    'See All',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.switchActive,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 15,
                    color: AppColors.switchActive,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}
