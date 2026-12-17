import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../models/widget_tile.dart';
import '../../services/app_state.dart';
import '../../theme/app_theme.dart';

class TileRenderContext {
  final WidgetTileSpec spec;
  final AppState state;
  final TileSize size;
  final TileThemeVariant theme;
  final String? backgroundPhotoPath;
  final bool showLiveSeconds;
  final bool use24HourClock;
  final bool interactive;
  final bool useRealData;

  const TileRenderContext({
    required this.spec,
    required this.state,
    required this.size,
    required this.theme,
    this.backgroundPhotoPath,
    this.showLiveSeconds = true,
    this.use24HourClock = false,
    this.interactive = true,
    this.useRealData = false,
  });

  DateTime get displayNow => useRealData ? state.now : state.demoNow;

  bool get hasPhoto =>
      backgroundPhotoPath != null &&
      backgroundPhotoPath!.isNotEmpty &&
      File(backgroundPhotoPath!).existsSync();

  Color get fg => hasPhoto ? Colors.white : theme.foreground;
  Color get subFg =>
      hasPhoto ? Colors.white.withAlpha(205) : theme.secondaryForeground;
  Color get accent => hasPhoto ? AppColors.citrus : theme.accent;
  Color get innerBg =>
      hasPhoto ? Colors.black.withAlpha(110) : theme.surfaceInner;
  bool get isCompact => size == TileSize.small2x2;
  bool get isLarge => size == TileSize.large4x4;
}

class TileShell extends StatefulWidget {
  final TileRenderContext ctx;
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;

  const TileShell({
    super.key,
    required this.ctx,
    required this.child,
    this.onTap,
    this.padding,
  });

  @override
  State<TileShell> createState() => _TileShellState();
}

class _TileShellState extends State<TileShell> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final ctx = widget.ctx;
    final hasPhoto = ctx.hasPhoto;

    return GestureDetector(
      onTapDown: widget.onTap == null ? null : (_) => setState(() => _pressed = true),
      onTapUp: widget.onTap == null ? null : (_) => setState(() => _pressed = false),
      onTapCancel: widget.onTap == null ? null : () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: ctx.theme.background,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: hasPhoto
                  ? Colors.white.withAlpha(45)
                  : ctx.theme.borderColor,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: ctx.theme.isDark
                    ? Colors.black.withAlpha(35)
                    : const Color(0xFF0B1524).withAlpha(12),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (hasPhoto) ...[
                Image.file(
                  File(ctx.backgroundPhotoPath!),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withAlpha(90),
                        Colors.black.withAlpha(165),
                      ],
                    ),
                  ),
                ),
              ],
              Padding(
                padding: widget.padding ??
                    EdgeInsets.all(ctx.isCompact ? 13 : 16),
                child: widget.child,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TilePill extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;
  final double fontSize;

  const TilePill({
    super.key,
    required this.text,
    required this.bg,
    required this.fg,
    this.fontSize = 9.5,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: fg,
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class TileTopMeta extends StatelessWidget {
  final String left;
  final Widget? right;
  final Color color;

  const TileTopMeta({
    super.key,
    required this.left,
    this.right,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            left,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
        ),
        if (right != null) right!,
      ],
    );
  }
}

/// Standard 2x2 Metric Card Layout (matches the Tilecraft grid style)
class MetricSmallTile extends StatelessWidget {
  final TileRenderContext ctx;
  final String topLeft;
  final IconData? topIcon;
  final String value;
  final String? unit;
  final String title;
  final String? sublabel;
  final VoidCallback? onInnerTap;

  const MetricSmallTile({
    super.key,
    required this.ctx,
    this.topLeft = '2×2',
    this.topIcon,
    required this.value,
    this.unit,
    required this.title,
    this.sublabel,
    this.onInnerTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TileTopMeta(
          left: topLeft,
          color: ctx.subFg,
          right: topIcon == null
              ? null
              : Icon(topIcon, size: 15, color: ctx.accent),
        ),
        const Spacer(),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: AppTheme.mono(
                  size: ctx.isCompact ? 26 : 32,
                  weight: FontWeight.w800,
                  color: ctx.fg,
                ),
              ),
              if (unit != null) ...[
                const SizedBox(width: 4),
                Text(
                  unit!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: ctx.accent,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (sublabel != null) ...[
          const SizedBox(height: 2),
          Text(
            sublabel!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
              color: ctx.subFg,
            ),
          ),
        ],
        const Spacer(),
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: ctx.fg,
          ),
        ),
      ],
    );

    if (onInnerTap != null && ctx.interactive) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onInnerTap,
        child: content,
      );
    }
    return content;
  }
}

/// Swiss Railway / Atelier Live Analog Clock Painter
class AnalogDialPainter extends CustomPainter {
  final DateTime now;
  final Color ringColor;
  final Color handColor;
  final Color accentColor;
  final bool showSeconds;

  AnalogDialPainter({
    required this.now,
    required this.ringColor,
    required this.handColor,
    required this.accentColor,
    this.showSeconds = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 2;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Hour ticks
    for (int i = 0; i < 12; i++) {
      final angle = (i * 30 - 90) * math.pi / 180;
      final isMajor = i % 3 == 0;
      final inner = radius - (isMajor ? 6.5 : 3.8);
      final p1 = Offset(
        center.dx + inner * math.cos(angle),
        center.dy + inner * math.sin(angle),
      );
      final p2 = Offset(
        center.dx + (radius - 1.5) * math.cos(angle),
        center.dy + (radius - 1.5) * math.sin(angle),
      );
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = isMajor ? handColor.withAlpha(190) : ringColor
          ..strokeWidth = isMajor ? 1.8 : 1.0
          ..strokeCap = StrokeCap.round,
      );
    }

    final hourAngle =
        ((now.hour % 12) * 30 + now.minute * 0.5 - 90) * math.pi / 180;
    final minAngle = (now.minute * 6 + now.second * 0.1 - 90) * math.pi / 180;
    final secAngle = (now.second * 6 - 90) * math.pi / 180;

    // Hour hand
    canvas.drawLine(
      center,
      Offset(
        center.dx + radius * 0.48 * math.cos(hourAngle),
        center.dy + radius * 0.48 * math.sin(hourAngle),
      ),
      Paint()
        ..color = handColor
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round,
    );

    // Minute hand
    canvas.drawLine(
      center,
      Offset(
        center.dx + radius * 0.72 * math.cos(minAngle),
        center.dy + radius * 0.72 * math.sin(minAngle),
      ),
      Paint()
        ..color = handColor
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );

    // Live second hand
    if (showSeconds) {
      canvas.drawLine(
        center,
        Offset(
          center.dx + radius * 0.78 * math.cos(secAngle),
          center.dy + radius * 0.78 * math.sin(secAngle),
        ),
        Paint()
          ..color = accentColor
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round,
      );
    }

    canvas.drawCircle(center, 2.8, Paint()..color = accentColor);
  }

  @override
  bool shouldRepaint(covariant AnalogDialPainter oldDelegate) =>
      oldDelegate.now.second != now.second ||
      oldDelegate.handColor != handColor ||
      oldDelegate.showSeconds != showSeconds;
}

class SolarArcPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color activeColor;
  final Color sunColor;

  SolarArcPainter({
    required this.progress,
    required this.trackColor,
    required this.activeColor,
    required this.sunColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final p0 = Offset(4, size.height - 6);
    final p1 = Offset(size.width / 2, -size.height * 0.55);
    final p2 = Offset(size.width - 4, size.height - 6);

    final trackPath = Path()
      ..moveTo(p0.dx, p0.dy)
      ..quadraticBezierTo(p1.dx, p1.dy, p2.dx, p2.dy);

    canvas.drawPath(
      trackPath,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );

    final t = progress.clamp(0.05, 0.95);
    final sunX = (1 - t) * (1 - t) * p0.dx +
        2 * (1 - t) * t * p1.dx +
        t * t * p2.dx;
    final sunY = (1 - t) * (1 - t) * p0.dy +
        2 * (1 - t) * t * p1.dy +
        t * t * p2.dy;

    canvas.drawCircle(
      Offset(sunX, sunY),
      8,
      Paint()..color = sunColor.withAlpha(65),
    );
    canvas.drawCircle(
      Offset(sunX, sunY),
      4.5,
      Paint()..color = activeColor,
    );
  }

  @override
  bool shouldRepaint(covariant SolarArcPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class ActivityRingsPainter extends CustomPainter {
  final double move;
  final double exercise;
  final double stand;
  final Color trackColor;

  ActivityRingsPainter({
    required this.move,
    required this.exercise,
    required this.stand,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = math.min(size.width, size.height) / 2 - 4;
    final rings = [
      (maxR, move, AppColors.citrus),
      (maxR - 8, exercise, const Color(0xFF4ADE80)),
      (maxR - 16, stand, const Color(0xFF38BDF8)),
    ];

    for (final (r, pct, col) in rings) {
      if (r <= 2) continue;
      final rect = Rect.fromCircle(center: center, radius: r);
      canvas.drawArc(
        rect,
        0,
        math.pi * 2,
        false,
        Paint()
          ..color = trackColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5.5,
      );
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * pct.clamp(0.05, 1.0),
        false,
        Paint()
          ..color = col
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 5.5,
      );
    }
  }

  @override
  bool shouldRepaint(covariant ActivityRingsPainter oldDelegate) =>
      oldDelegate.move != move || oldDelegate.exercise != exercise;
}

class WaveSparkPainter extends CustomPainter {
  final double phase;
  final Color color;

  WaveSparkPainter({required this.phase, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    for (double x = 0; x <= size.width; x += 2) {
      final y = size.height / 2 +
          math.sin((x / size.width) * math.pi * 3.5 + phase) *
              (size.height * 0.32);
      if (x == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant WaveSparkPainter oldDelegate) =>
      oldDelegate.phase != phase;
}

class AnimatedMiniBars extends StatelessWidget {
  final List<double> values;
  final Color activeColor;
  final Color mutedColor;
  final double maxHeight;
  final int activeIndex;

  const AnimatedMiniBars({
    super.key,
    required this.values,
    required this.activeColor,
    required this.mutedColor,
    this.maxHeight = 28,
    this.activeIndex = -1,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: maxHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(values.length, (i) {
          final v = values[i].clamp(0.15, 1.0);
          final highlight = activeIndex < 0 ? i.isEven : i == activeIndex;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 360),
                curve: Curves.easeOutCubic,
                height: maxHeight * v,
                decoration: BoxDecoration(
                  color: highlight ? activeColor : mutedColor,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
