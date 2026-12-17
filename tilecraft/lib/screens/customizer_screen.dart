import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/widget_tile.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/tile_renderer.dart';
import '../widgets/tile_ui.dart';
import '../widgets/widget_data_editor.dart';

class WidgetCustomizerScreen extends StatefulWidget {
  final AppState state;
  final WidgetTileSpec spec;
  final PinnedWidgetConfig? existingConfig;

  const WidgetCustomizerScreen({
    super.key,
    required this.state,
    required this.spec,
    this.existingConfig,
  });

  @override
  State<WidgetCustomizerScreen> createState() => _WidgetCustomizerScreenState();
}

class _WidgetCustomizerScreenState extends State<WidgetCustomizerScreen> {
  late WidgetTileSpec _spec;
  late TileSize _size;
  late TileThemeVariant _theme;
  String? _photoPath;
  late bool _showLiveSeconds;
  late bool _use24HourClock;
  bool _guideIsIos = false;
  bool _isWorking = false;
  bool _bookmarked = false;

  bool get _isEditingPlacedWidget =>
      widget.existingConfig?.androidWidgetId != null &&
      widget.existingConfig!.androidWidgetId! > 0;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingConfig;
    _spec = existing != null ? TileCatalog.byId(existing.tileId) : widget.spec;
    _size = existing?.size ?? _spec.defaultSize;
    _theme = existing?.theme ?? _spec.defaultTheme;
    _photoPath = existing?.backgroundPhotoPath;
    _showLiveSeconds = existing?.showLiveSeconds ?? true;
    _use24HourClock = existing?.use24HourClock ?? widget.state.use24HourDefault;
    _bookmarked = existing != null || widget.state.isTilePinned(_spec.id);
    _guideIsIos = Platform.isIOS;

    // Pull latest live phone data (steps, weather, battery, volume) on open
    widget.state.requestLivePermissions();
  }

  Future<void> _pickPhoto() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        imageQuality: 85,
      );
      if (picked != null && mounted) {
        setState(() => _photoPath = picked.path);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open photo gallery.')),
      );
    }
  }

  Future<void> _openTilePicker() async {
    final chosen = await showModalBottomSheet<WidgetTileSpec>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          maxChildSize: 0.9,
          builder: (_, scrollCtrl) {
            return Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withAlpha(110),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Switch Widget Tile',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        '${TileCatalog.all.length} tiles',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.switchActive,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    controller: scrollCtrl,
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: TileCatalog.all.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 6),
                    itemBuilder: (_, i) {
                      final item = TileCatalog.all[i];
                      final selected = item.id == _spec.id;
                      return ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        tileColor: selected
                            ? AppColors.citrus.withAlpha(65)
                            : (isDark ? AppColors.slate : Colors.white),
                        leading: Icon(
                          item.collection.icon,
                          color: isDark ? AppColors.citrus : AppColors.slate,
                        ),
                        title: Text(
                          item.title,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${item.collection.title} · ${item.subtitle}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: selected
                            ? const Icon(Icons.check_circle_rounded,
                                color: AppColors.switchActive)
                            : null,
                        onTap: () => Navigator.pop(ctx, item),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    if (chosen != null && mounted) {
      setState(() => _spec = chosen);
    }
  }

  PinnedWidgetConfig _buildCurrentConfig() {
    return PinnedWidgetConfig(
      instanceId: widget.existingConfig?.instanceId ??
          'pin_${_spec.id}_${DateTime.now().millisecondsSinceEpoch}',
      androidWidgetId: widget.existingConfig?.androidWidgetId,
      tileId: _spec.id,
      size: _size,
      theme: _theme,
      backgroundPhotoPath: _photoPath,
      showLiveSeconds: _showLiveSeconds,
      use24HourClock: _use24HourClock,
      pinnedAt: DateTime.now(),
    );
  }

  Future<void> _updatePlacedOrSave() async {
    if (_isWorking) return;
    setState(() => _isWorking = true);
    final msg = await widget.state.updateExistingWidget(_buildCurrentConfig());
    if (!mounted) return;
    setState(() {
      _isWorking = false;
      _bookmarked = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.slate,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Text(msg, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  Future<void> _pinNewWidget() async {
    if (_isWorking) return;
    setState(() => _isWorking = true);
    final msg = await widget.state.pinNewWidgetToHomeScreen(
      _buildCurrentConfig().copyWith(androidWidgetId: null),
    );
    if (!mounted) return;
    setState(() {
      _isWorking = false;
      _bookmarked = true;
    });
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
    final cardColor = isDark ? AppColors.slate : Colors.white;
    final borderColor = isDark ? const Color(0xFF1D2D46) : AppColors.border;

    return AnimatedBuilder(
      animation: widget.state,
      builder: (_, __) {


        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                // Top App Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: cardColor,
                            shape: BoxShape.circle,
                            border: Border.all(color: borderColor),
                          ),
                          child: Icon(
                            Icons.arrow_back_rounded,
                            size: 20,
                            color: isDark ? Colors.white : AppColors.slate,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              _spec.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                color: isDark ? Colors.white : AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              _isEditingPlacedWidget
                                  ? 'Editing Home Widget #${widget.existingConfig!.androidWidgetId} · Real Data'
                                  : 'Live Home Preview · Real Phone Data',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.switchActive,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: _openTilePicker,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: _bookmarked
                                ? AppColors.citrus
                                : (isDark ? AppColors.slateSurface : AppColors.mist),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.swap_horiz_rounded,
                                size: 16,
                                color: _bookmarked
                                    ? AppColors.slate
                                    : (isDark ? Colors.white : AppColors.slate),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Swap',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: _bookmarked
                                      ? AppColors.slate
                                      : (isDark ? Colors.white : AppColors.slate),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Scrollable Customizer Controls
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
                    children: [
                      // Live Real-Data Preview Canvas
                      Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(minHeight: 230),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF0E192B)
                              : const Color(0xFFF3F6F9),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: borderColor),
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final maxW = constraints.maxWidth.isFinite
                                ? constraints.maxWidth
                                : 320.0;
                            final double previewWidth = switch (_size) {
                              TileSize.small2x2 => (maxW * 0.54).clamp(150.0, 184.0),
                              TileSize.medium4x2 => maxW.clamp(220.0, 360.0),
                              TileSize.large4x4 => (maxW * 0.90).clamp(220.0, 312.0),
                            };
                            final double previewHeight =
                                previewWidth / _size.aspectRatio;
                            return Center(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 280),
                                curve: Curves.easeOutCubic,
                                width: previewWidth,
                                height: previewHeight,
                                child: TileRenderer(
                                  spec: _spec,
                                  state: widget.state,
                                  sizeOverride: _size,
                                  themeOverride: _theme,
                                  backgroundPhotoPath: _photoPath,
                                  showLiveSeconds: _showLiveSeconds,
                                  use24HourClock: _use24HourClock,
                                  interactive: true,
                                  useRealData: true,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 22),

                      // Dedicated Real Inputs & Live Controls for this Widget
                      WidgetDataEditorPanel(
                        state: widget.state,
                        spec: _spec,
                        onPhotoPickedForSingle: (path) => setState(() => _photoPath = path),
                      ),
                      const SizedBox(height: 22),

                      // Widget Size (disabled size switch only if editing an already placed Android slot)
                      _sectionLabel(
                        _isEditingPlacedWidget
                            ? 'Widget Size (Fixed on current slot)'
                            : 'Widget Size',
                        isDark,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: TileSize.values.map((s) {
                          final active = _size == s;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: GestureDetector(
                                onTap: _isEditingPlacedWidget
                                    ? null
                                    : () => setState(() => _size = s),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  padding: const EdgeInsets.symmetric(vertical: 11),
                                  decoration: BoxDecoration(
                                    color: active
                                        ? (isDark ? AppColors.citrus : AppColors.slate)
                                        : cardColor,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: active ? Colors.transparent : borderColor,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    s.label,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: active
                                          ? (isDark ? AppColors.slate : Colors.white)
                                          : (isDark ? Colors.white54 : AppColors.textSecondary),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),

                      // Color Theme
                      _sectionLabel('Color Theme', isDark),
                      const SizedBox(height: 10),
                      Row(
                        children: TileThemeVariant.values.map((variant) {
                          final active = _theme == variant;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: GestureDetector(
                                onTap: () => setState(() => _theme = variant),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: variant.background,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: active
                                          ? AppColors.switchActive
                                          : variant.borderColor,
                                      width: active ? 2.2 : 1,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    variant.label,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: variant.foreground,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),

                      // Background Photo
                      _sectionLabel('Background Photo', isDark),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: borderColor),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: isDark ? AppColors.slateSurface : AppColors.scaffold,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: borderColor),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: _photoPath != null && File(_photoPath!).existsSync()
                                  ? Image.file(File(_photoPath!), fit: BoxFit.cover)
                                  : Icon(
                                      Icons.image_outlined,
                                      size: 20,
                                      color: isDark ? Colors.white54 : AppColors.textMuted,
                                    ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Custom image',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: isDark ? Colors.white : AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    _photoPath != null
                                        ? 'Photo backdrop active'
                                        : 'Solid color active',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: isDark
                                          ? Colors.white60
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (_photoPath != null)
                              IconButton(
                                onPressed: () => setState(() => _photoPath = null),
                                icon: const Icon(Icons.close_rounded, size: 18),
                                tooltip: 'Clear photo',
                              ),
                            GestureDetector(
                              onTap: _pickPhoto,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.citrus,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  _photoPath != null ? 'Change' : 'Add Photo',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.citrusBadgeText,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Display Options
                      _sectionLabel('Display Options', isDark),
                      const SizedBox(height: 10),
                      Container(
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: borderColor),
                        ),
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Show live seconds',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: isDark ? Colors.white : AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  TileSwitch(
                                    value: _showLiveSeconds,
                                    onChanged: (v) =>
                                        setState(() => _showLiveSeconds = v),
                                  ),
                                ],
                              ),
                            ),
                            Divider(height: 1, color: borderColor),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '24-hour clock',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: isDark
                                                ? Colors.white
                                                : AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Switch between 09:41 and 21:41.',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: isDark
                                                ? Colors.white60
                                                : AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  TileSwitch(
                                    value: _use24HourClock,
                                    onChanged: (v) =>
                                        setState(() => _use24HourClock = v),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // How to Set on Phone
                      _sectionLabel('How to Set on Phone', isDark),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.slateSurface : AppColors.mist,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _guideIsIos = true),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: _guideIsIos
                                        ? (isDark ? AppColors.citrus : AppColors.slate)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.phone_iphone_rounded,
                                        size: 16,
                                        color: _guideIsIos
                                            ? (isDark ? AppColors.slate : Colors.white)
                                            : (isDark ? Colors.white70 : AppColors.textSecondary),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'iOS',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: _guideIsIos
                                              ? (isDark ? AppColors.slate : Colors.white)
                                              : (isDark ? Colors.white70 : AppColors.textSecondary),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _guideIsIos = false),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: !_guideIsIos
                                        ? (isDark ? AppColors.citrus : AppColors.slate)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.android_rounded,
                                        size: 16,
                                        color: !_guideIsIos
                                            ? (isDark ? AppColors.slate : Colors.white)
                                            : (isDark ? Colors.white70 : AppColors.textSecondary),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Android',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: !_guideIsIos
                                              ? (isDark ? AppColors.slate : Colors.white)
                                              : (isDark ? Colors.white70 : AppColors.textSecondary),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.slateSurface : const Color(0xFFEEF2F6),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(
                          _guideIsIos
                              ? '1. Long-press your iPhone Home Screen.\n2. Tap +, choose Tilecraft, and pick ${_size.label}.'
                              : _isEditingPlacedWidget
                                  ? 'Tap "Update Home Widget" below to apply your changes directly to this placed widget without affecting any other widgets.'
                                  : '1. Tap "Pin to Home Screen" below to preview and add this live widget.\n2. Tap any placed widget anytime to edit it independently.',
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.5,
                            color: isDark ? Colors.white70 : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Sticky Bottom CTA (Update in-place when editing placed widget, or Pin New)
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    border: Border(top: BorderSide(color: borderColor)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 54,
                          child: ElevatedButton.icon(
                            onPressed: _isWorking
                                ? null
                                : (_isEditingPlacedWidget
                                    ? _updatePlacedOrSave
                                    : _pinNewWidget),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  isDark ? AppColors.citrus : AppColors.slate,
                              foregroundColor:
                                  isDark ? AppColors.slate : Colors.white,
                              elevation: 0,
                              shape: const StadiumBorder(),
                            ),
                            icon: _isWorking
                                ? SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: isDark ? AppColors.slate : Colors.white,
                                    ),
                                  )
                                : Icon(
                                    _isEditingPlacedWidget
                                        ? Icons.check_circle_outline_rounded
                                        : Icons.grid_view_rounded,
                                    size: 19,
                                  ),
                            label: Text(
                              _isWorking
                                  ? 'Applying...'
                                  : (_isEditingPlacedWidget
                                      ? 'Update Home Widget'
                                      : 'Pin to Home Screen'),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (_isEditingPlacedWidget) ...[
                        const SizedBox(width: 10),
                        SizedBox(
                          height: 54,
                          child: OutlinedButton(
                            onPressed: _isWorking ? null : _pinNewWidget,
                            style: OutlinedButton.styleFrom(
                              shape: const StadiumBorder(),
                              side: BorderSide(color: borderColor),
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                            ),
                            child: const Icon(Icons.add_to_home_screen_rounded, size: 20),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sectionLabel(String text, bool isDark) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        color: isDark ? Colors.white : AppColors.textPrimary,
      ),
    );
  }
}
