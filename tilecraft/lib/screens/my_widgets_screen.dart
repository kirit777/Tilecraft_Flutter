import 'package:flutter/material.dart';
import '../models/widget_tile.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/tile_renderer.dart';
import '../widgets/tile_ui.dart';
import 'customizer_screen.dart';

class MyWidgetsScreen extends StatefulWidget {
  final AppState state;
  final VoidCallback onExploreGallery;

  const MyWidgetsScreen({
    super.key,
    required this.state,
    required this.onExploreGallery,
  });

  @override
  State<MyWidgetsScreen> createState() => _MyWidgetsScreenState();
}

class _MyWidgetsScreenState extends State<MyWidgetsScreen> {
  TileSize? _sizeFilter;

  Future<void> _pushSingleToHome(PinnedWidgetConfig cfg) async {
    final msg = cfg.androidWidgetId != null
        ? await widget.state.updateExistingWidget(cfg)
        : await widget.state.pinNewWidgetToHomeScreen(cfg);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.slate,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Text(msg, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final allPinned = widget.state.pinnedWidgets;
    final filtered = _sizeFilter == null
        ? allPinned
        : allPinned.where((w) => w.size == _sizeFilter).toList();

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Live Phone Data',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? Colors.white60
                              : AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        'My Widgets',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.7,
                          color: isDark ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.citrus,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${allPinned.length} Saved',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.citrusBadgeText,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              children: [
                _filterPill('All', _sizeFilter == null, () {
                  setState(() => _sizeFilter = null);
                }, isDark),
                const SizedBox(width: 8),
                ...TileSize.values.map((s) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _filterPill(
                      s.label,
                      _sizeFilter == s,
                      () => setState(() => _sizeFilter = s),
                      isDark,
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.slateSurface
                                  : AppColors.mist,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Icon(
                              Icons.layers_outlined,
                              size: 30,
                              color: isDark
                                  ? AppColors.citrus
                                  : AppColors.slate,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'No widgets pinned yet',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? Colors.white
                                  : AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Pick any tile from the gallery to pin it with live phone data.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark
                                  ? Colors.white60
                                  : AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 18),
                          ElevatedButton(
                            onPressed: widget.onExploreGallery,
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  isDark ? AppColors.citrus : AppColors.slate,
                              foregroundColor:
                                  isDark ? AppColors.slate : Colors.white,
                              shape: const StadiumBorder(),
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 12,
                              ),
                            ),
                            child: const Text(
                              'Browse Gallery',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 16),
                    itemBuilder: (_, idx) {
                      final cfg = filtered[idx];
                      final spec = TileCatalog.byId(cfg.tileId);
                      final isPlaced = cfg.androidWidgetId != null &&
                          cfg.androidWidgetId! > 0;
                      return StaggeredFadeSlide(
                        index: idx,
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.slate : Colors.white,
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(
                              color: isDark
                                  ? const Color(0xFF1D2D46)
                                  : AppColors.border,
                            ),
                          ),
                          child: Column(
                            children: [
                              SizedTileFrame(
                                size: cfg.size,
                                maxSmallWidth: 184,
                                maxLargeWidth: 320,
                                child: TileRenderer.fromPinned(
                                  config: cfg,
                                  state: widget.state,
                                  useRealData: true,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      tilecraftRoute(
                                        WidgetCustomizerScreen(
                                          state: widget.state,
                                          spec: spec,
                                          existingConfig: cfg,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          spec.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            color: isDark
                                                ? Colors.white
                                                : AppColors.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          isPlaced
                                              ? '${cfg.size.label} · On Home (#${cfg.androidWidgetId})'
                                              : '${cfg.size.label} · ${cfg.theme.label}',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: isPlaced
                                                ? AppColors.switchActive
                                                : (isDark
                                                    ? Colors.white60
                                                    : AppColors.textSecondary),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: () => _pushSingleToHome(cfg),
                                    icon: Icon(
                                      isPlaced
                                          ? Icons.sync_rounded
                                          : Icons.push_pin_outlined,
                                      size: 16,
                                    ),
                                    label: Text(isPlaced ? 'Sync' : 'Pin'),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.switchActive,
                                      textStyle: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () =>
                                        widget.state.removePinned(cfg.instanceId),
                                    icon: Icon(
                                      Icons.delete_outline_rounded,
                                      size: 20,
                                      color: isDark
                                          ? Colors.white54
                                          : AppColors.dangerText,
                                    ),
                                    tooltip: 'Remove widget',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _filterPill(
    String label,
    bool active,
    VoidCallback onTap,
    bool isDark,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        decoration: BoxDecoration(
          color: active
              ? (isDark ? AppColors.citrus : AppColors.slate)
              : (isDark ? AppColors.slate : Colors.white),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: active
                ? Colors.transparent
                : (isDark ? const Color(0xFF1D2D46) : AppColors.border),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: active
                ? (isDark ? AppColors.slate : Colors.white)
                : (isDark ? Colors.white70 : AppColors.textPrimary),
          ),
        ),
      ),
    );
  }
}
