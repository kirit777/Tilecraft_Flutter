import 'package:flutter/material.dart';
import '../models/widget_tile.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/tile_ui.dart';
import 'customizer_screen.dart';
import 'gallery_screen.dart';
import 'my_widgets_screen.dart';
import 'settings_screen.dart';

class MainShell extends StatefulWidget {
  final AppState state;

  const MainShell({super.key, required this.state});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    widget.state.addListener(_checkPendingWidgetEdit);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkPendingWidgetEdit());
  }

  void _checkPendingWidgetEdit() {
    final pending = widget.state.consumePendingEditorConfig();
    if (pending == null || !mounted) return;
    final spec = TileCatalog.byId(pending.tileId);
    Navigator.of(context).push(
      tilecraftRoute(
        WidgetCustomizerScreen(
          state: widget.state,
          spec: spec,
          existingConfig: pending,
        ),
      ),
    );
  }

  @override
  void dispose() {
    widget.state.removeListener(_checkPendingWidgetEdit);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final barColor = isDark ? AppColors.slate : Colors.white;
    final borderColor = isDark ? const Color(0xFF1C2C44) : AppColors.border;

    return AnimatedBuilder(
      animation: widget.state,
      builder: (_, __) {
        return Scaffold(
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: KeyedSubtree(
              key: ValueKey(_tab),
              child: switch (_tab) {
                0 => GalleryScreen(
                    state: widget.state,
                    onJumpToPinned: () => setState(() => _tab = 1),
                  ),
                1 => MyWidgetsScreen(
                    state: widget.state,
                    onExploreGallery: () => setState(() => _tab = 0),
                  ),
                _ => SettingsScreen(state: widget.state),
              },
            ),
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: barColor,
              border: Border(top: BorderSide(color: borderColor)),
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 64,
                child: Row(
                  children: [
                    _NavItem(
                      label: 'Gallery',
                      icon: Icons.grid_view_outlined,
                      activeIcon: Icons.grid_view_rounded,
                      active: _tab == 0,
                      isDark: isDark,
                      onTap: () => setState(() => _tab = 0),
                    ),
                    _NavItem(
                      label: 'My Widgets',
                      icon: Icons.layers_outlined,
                      activeIcon: Icons.layers_rounded,
                      active: _tab == 1,
                      isDark: isDark,
                      onTap: () => setState(() => _tab = 1),
                    ),
                    _NavItem(
                      label: 'Setup',
                      icon: Icons.system_update_outlined,
                      activeIcon: Icons.system_update_rounded,
                      active: _tab == 2,
                      isDark: isDark,
                      onTap: () => setState(() => _tab = 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NavItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool active;
  final bool isDark;
  final VoidCallback onTap;

  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.active,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = isDark ? AppColors.citrus : AppColors.slate;
    final inactiveColor = isDark ? Colors.white54 : AppColors.textSecondary;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: active ? 1.1 : 1.0,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutBack,
              child: Icon(
                active ? activeIcon : icon,
                size: 22,
                color: active ? activeColor : inactiveColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                color: active ? activeColor : inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
