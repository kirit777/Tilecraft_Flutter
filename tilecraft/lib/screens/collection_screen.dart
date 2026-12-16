import 'package:flutter/material.dart';
import '../models/widget_tile.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/tile_renderer.dart';
import '../widgets/tile_ui.dart';
import 'customizer_screen.dart';

class CollectionScreen extends StatelessWidget {
  final AppState state;
  final TileCollection collection;

  const CollectionScreen({
    super.key,
    required this.state,
    required this.collection,
  });

  List<List<WidgetTileSpec>> _packRows(List<WidgetTileSpec> items) {
    final rows = <List<WidgetTileSpec>>[];
    int i = 0;
    while (i < items.length) {
      final curr = items[i];
      if (curr.defaultSize == TileSize.small2x2 &&
          i + 1 < items.length &&
          items[i + 1].defaultSize == TileSize.small2x2) {
        rows.add([curr, items[i + 1]]);
        i += 2;
      } else {
        rows.add([curr]);
        i += 1;
      }
    }
    return rows;
  }

  void _openCustomizer(BuildContext context, WidgetTileSpec spec) {
    Navigator.of(context).push(
      tilecraftRoute(WidgetCustomizerScreen(state: state, spec: spec)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final items = TileCatalog.byCollection(collection);
    final rows = _packRows(items);

    return AnimatedBuilder(
      animation: state,
      builder: (_, __) {
        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.slate : Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isDark
                                  ? const Color(0xFF1D2D46)
                                  : AppColors.border,
                            ),
                          ),
                          child: Icon(
                            Icons.arrow_back_rounded,
                            size: 19,
                            color: isDark ? Colors.white : AppColors.slate,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Gallery · Collection ${collection.collectionNumber}',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? Colors.white60
                                    : AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              collection.title,
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                                color: isDark
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.citrus,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${items.length} Tiles',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.citrusBadgeText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Grid of 20 Live Tiles
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                    itemCount: rows.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, idx) {
                      final row = rows[idx];
                      if (row.length == 2) {
                        return StaggeredFadeSlide(
                          index: idx,
                          child: Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: tileCardHeight(TileSize.small2x2),
                                  child: TileRenderer(
                                    spec: row[0],
                                    state: state,
                                    onTap: () => _openCustomizer(context, row[0]),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: SizedBox(
                                  height: tileCardHeight(TileSize.small2x2),
                                  child: TileRenderer(
                                    spec: row[1],
                                    state: state,
                                    onTap: () => _openCustomizer(context, row[1]),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      final single = row.first;
                      return StaggeredFadeSlide(
                        index: idx,
                        child: SizedBox(
                          height: tileCardHeight(single.defaultSize),
                          child: TileRenderer(
                            spec: single,
                            state: state,
                            onTap: () => _openCustomizer(context, single),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
