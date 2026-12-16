import 'package:flutter/material.dart';
import '../../models/widget_tile.dart';
import '../../theme/app_theme.dart';
import 'tile_chrome.dart';

Widget buildClockTile(TileRenderContext ctx) {
  switch (ctx.spec.id) {
    case 'minimal_flip_clock':
      return _MinimalFlipClock(ctx: ctx);
    case 'swiss_dial':
      return _SwissDial(ctx: ctx);
    case 'pomodoro':
      return _PomodoroTile(ctx: ctx);
    case 'global_studio_board':
      return _GlobalStudioBoard(ctx: ctx);
    case 'tokyo_trip':
      final days = DateTime(2027, 1, 14).difference(ctx.state.now).inDays.clamp(0, 999);
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.flight_takeoff_rounded,
        value: '$days',
        unit: 'days',
        sublabel: 'Jan 14, 2027',
        title: 'Tokyo Trip',
      );
    case 'binary_matrix':
      return _BinaryMatrix(ctx: ctx);
    case 'solar_daylight_arc':
      return _SolarDaylightArc(ctx: ctx);
    case 'morning_alarm':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.alarm_rounded,
        value: '06:30',
        sublabel: 'In 7h 12m',
        title: 'Morning Alarm',
      );
    case 'year_progress':
      final now = ctx.state.now;
      final doy = now.difference(DateTime(now.year, 1, 1)).inDays + 1;
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.calendar_month_rounded,
        value: '$doy',
        unit: '/365',
        sublabel: '${((doy / 365) * 100).round()}% elapsed',
        title: 'Year Progress',
      );
    case 'nixie_glow_bar':
      return _NixieGlowBar(ctx: ctx);
    case 'chronograph':
      final sec = ctx.state.chronoSeconds;
      final mm = (sec ~/ 60).toString().padLeft(2, '0');
      final ss = (sec % 60).toString().padLeft(2, '0');
      return MetricSmallTile(
        ctx: ctx,
        topLeft: ctx.state.chronoRunning ? 'RUNNING' : 'TAP START',
        topIcon: ctx.state.chronoRunning ? Icons.pause_circle_rounded : Icons.play_circle_rounded,
        value: '$mm:$ss',
        sublabel: ctx.state.chronoRunning ? 'Live stopwatch' : 'Tap to toggle',
        title: 'Chronograph',
        onInnerTap: ctx.state.toggleChrono,
      );
    case 'sleep_cue':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.bedtime_rounded,
        value: '22:45',
        sublabel: 'Wind down cue',
        title: 'Sleep Cue',
      );
    case 'sf_london_overlap':
      return _SfLondonOverlap(ctx: ctx);
    case 'week_tracker':
      final now = ctx.state.now;
      final week = ((now.difference(DateTime(now.year, 1, 1)).inDays + 7) ~/ 7);
      return MetricSmallTile(
        ctx: ctx,
        topLeft: '${now.year}',
        topIcon: Icons.view_week_rounded,
        value: 'W${week.toString().padLeft(2, '0')}',
        sublabel: 'ISO Calendar',
        title: 'Week Tracker',
      );
    case 'zulu_clock':
      final utc = ctx.state.now.toUtc();
      return MetricSmallTile(
        ctx: ctx,
        topLeft: 'UTC',
        topIcon: Icons.public_rounded,
        value: ctx.state.formatClock(utc, use24h: true),
        sublabel: 'Zulu Aviation',
        title: 'Zulu Clock',
      );
    case 'atelier_desk_clock':
      return _AtelierDeskClock(ctx: ctx);
    case 'quick_break':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.coffee_rounded,
        value: '15m',
        sublabel: 'Eye rest timer',
        title: 'Quick Break',
      );
    case 'mayas_bday':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.cake_rounded,
        value: '12',
        unit: 'days',
        sublabel: 'Dec 28 · Reminder',
        title: "Maya's Bday",
      );
    case 'dual_timers':
      return _DualTimers(ctx: ctx);
    case 'quarter_to_ten':
      return _WordClock(ctx: ctx);
    default:
      return _MinimalFlipClock(ctx: ctx);
  }
}

class _MinimalFlipClock extends StatelessWidget {
  final TileRenderContext ctx;
  const _MinimalFlipClock({required this.ctx});

  @override
  Widget build(BuildContext context) {
    final s = ctx.state;
    final timeStr = s.formatClock(s.now, use24h: ctx.use24HourClock);
    final secStr = s.formatSeconds(s.now);
    final dateBadge = '${s.weekdayShort(s.now)} ${s.now.day}';

    if (ctx.isCompact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TileTopMeta(
            left: 'SF · PST',
            color: ctx.subFg,
            right: TilePill(
              text: dateBadge,
              bg: AppColors.citrus,
              fg: AppColors.slate,
              fontSize: 8.5,
            ),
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
                  timeStr,
                  style: AppTheme.mono(size: 30, color: ctx.fg),
                ),
                if (ctx.showLiveSeconds)
                  Text(
                    secStr,
                    style: AppTheme.mono(size: 13, color: ctx.accent),
                  ),
              ],
            ),
          ),
          const Spacer(),
          Text(
            'Minimal Flip Clock',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: ctx.subFg),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            TilePill(
              text: ctx.size.shortLabel,
              bg: ctx.innerBg,
              fg: ctx.accent,
            ),
            const Spacer(),
            Text(
              'SAN FRANCISCO · PST',
              style: TextStyle(
                color: ctx.subFg,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      timeStr,
                      style: AppTheme.mono(
                        size: ctx.isLarge ? 56 : 40,
                        weight: FontWeight.w800,
                        color: ctx.fg,
                        letterSpacing: -1.2,
                      ),
                    ),
                    if (ctx.showLiveSeconds) ...[
                      const SizedBox(width: 4),
                      Text(
                        secStr,
                        style: AppTheme.mono(
                          size: ctx.isLarge ? 20 : 16,
                          weight: FontWeight.w700,
                          color: ctx.accent,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                TilePill(
                  text: dateBadge,
                  bg: AppColors.citrus,
                  fg: AppColors.slate,
                  fontSize: 10.5,
                ),
                const SizedBox(height: 6),
                Text(
                  'Minimal Flip Clock',
                  style: TextStyle(
                    color: ctx.subFg,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
        if (ctx.isLarge)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: ctx.innerBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${s.weekdayFull(s.now)}, ${s.monthShort(s.now)} ${s.now.day}',
                  style: TextStyle(color: ctx.fg, fontSize: 12, fontWeight: FontWeight.w600),
                ),
                Row(
                  children: [
                    Icon(Icons.wb_sunny_rounded, size: 15, color: ctx.accent),
                    const SizedBox(width: 4),
                    Text(
                      '68°F',
                      style: AppTheme.mono(size: 12, color: ctx.fg),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SwissDial extends StatelessWidget {
  final TileRenderContext ctx;
  const _SwissDial({required this.ctx});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TileTopMeta(
          left: ctx.size.compactLabel,
          color: ctx.subFg,
          right: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: ctx.accent, shape: BoxShape.circle),
          ),
        ),
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 1,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: CustomPaint(
                  painter: AnalogDialPainter(
                    now: ctx.state.now,
                    ringColor: ctx.subFg.withAlpha(80),
                    handColor: ctx.fg,
                    accentColor: ctx.accent,
                    showSeconds: ctx.showLiveSeconds,
                  ),
                ),
              ),
            ),
          ),
        ),
        Text(
          'Swiss Dial',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: ctx.fg),
        ),
      ],
    );
  }
}

class _PomodoroTile extends StatelessWidget {
  final TileRenderContext ctx;
  const _PomodoroTile({required this.ctx});

  @override
  Widget build(BuildContext context) {
    final secs = ctx.state.pomodoroSeconds;
    final mm = (secs ~/ 60).toString().padLeft(2, '0');
    final ss = (secs % 60).toString().padLeft(2, '0');
    final running = ctx.state.pomodoroRunning;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: ctx.interactive ? ctx.state.togglePomodoro : null,
      onLongPress: ctx.interactive ? ctx.state.resetPomodoro : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TileTopMeta(
            left: ctx.size.compactLabel,
            color: ctx.subFg,
            right: Icon(
              running ? Icons.pause_circle_filled_rounded : Icons.timer_outlined,
              size: 16,
              color: ctx.fg,
            ),
          ),
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              '$mm:$ss',
              style: AppTheme.mono(
                size: ctx.isCompact ? 28 : 38,
                weight: FontWeight.w800,
                color: ctx.fg,
              ),
            ),
          ),
          Text(
            running ? 'Focusing · Tap pause' : 'Deep Focus · Tap start',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: ctx.subFg),
          ),
          const Spacer(),
          Text(
            'Pomodoro',
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: ctx.fg),
          ),
        ],
      ),
    );
  }
}

class _GlobalStudioBoard extends StatelessWidget {
  final TileRenderContext ctx;
  const _GlobalStudioBoard({required this.ctx});

  @override
  Widget build(BuildContext context) {
    final utc = ctx.state.now.toUtc();
    final cities = [
      ('NEW YORK', utc.subtract(const Duration(hours: 5)), true, false),
      ('LONDON', utc, false, false),
      ('TOKYO', utc.add(const Duration(hours: 9)), false, false),
      ('SYDNEY', utc.add(const Duration(hours: 11)), false, true),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TileTopMeta(left: 'GLOBAL STUDIO BOARD', color: ctx.subFg),
        const SizedBox(height: 8),
        Expanded(
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 1.45,
            ),
            itemCount: cities.length,
            itemBuilder: (_, i) {
              final (name, dt, isDark, isLime) = cities[i];
              final bg = isLime
                  ? AppColors.citrus
                  : (isDark ? AppColors.slate : ctx.innerBg);
              final fg = isLime
                  ? AppColors.slate
                  : (isDark ? Colors.white : ctx.fg);
              return Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: fg.withAlpha(180),
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        ctx.state.formatClock(dt, use24h: ctx.use24HourClock),
                        style: AppTheme.mono(size: 20, color: fg),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _BinaryMatrix extends StatelessWidget {
  final TileRenderContext ctx;
  const _BinaryMatrix({required this.ctx});

  @override
  Widget build(BuildContext context) {
    final now = ctx.state.now;
    final vals = [now.hour ~/ 10, now.hour % 10, now.minute ~/ 10, now.minute % 10];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TileTopMeta(left: 'BINARY', color: ctx.subFg),
        const Spacer(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: vals.map((digit) {
            return Column(
              children: List.generate(4, (bit) {
                final on = ((digit >> (3 - bit)) & 1) == 1;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  margin: const EdgeInsets.symmetric(vertical: 2.5),
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(
                    color: on ? ctx.accent : ctx.subFg.withAlpha(45),
                    shape: BoxShape.circle,
                  ),
                );
              }),
            );
          }).toList(),
        ),
        const Spacer(),
        Text(
          'Binary Matrix',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: ctx.fg),
        ),
      ],
    );
  }
}

class _SolarDaylightArc extends StatelessWidget {
  final TileRenderContext ctx;
  const _SolarDaylightArc({required this.ctx});

  @override
  Widget build(BuildContext context) {
    final now = ctx.state.now;
    final mins = now.hour * 60 + now.minute;
    final pct = ((mins - 408) / (1039 - 408)).clamp(0.08, 0.92);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TileTopMeta(
          left: 'SOLAR DAYLIGHT ARC',
          color: ctx.subFg,
          right: TilePill(text: '10h 31m day', bg: AppColors.citrus, fg: AppColors.slate),
        ),
        const Spacer(),
        SizedBox(
          height: 36,
          width: double.infinity,
          child: CustomPaint(
            painter: SolarArcPainter(
              progress: pct,
              trackColor: ctx.subFg.withAlpha(65),
              activeColor: ctx.accent,
              sunColor: AppColors.citrus,
            ),
          ),
        ),
        const Spacer(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('SUNRISE', style: TextStyle(fontSize: 9, color: ctx.subFg, fontWeight: FontWeight.w700)),
                Text('06:48', style: AppTheme.mono(size: 13, color: ctx.fg)),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('SUNSET', style: TextStyle(fontSize: 9, color: ctx.subFg, fontWeight: FontWeight.w700)),
                Text('17:19', style: AppTheme.mono(size: 13, color: ctx.fg)),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _NixieGlowBar extends StatelessWidget {
  final TileRenderContext ctx;
  const _NixieGlowBar({required this.ctx});

  @override
  Widget build(BuildContext context) {
    final now = ctx.state.now;
    final hh = (ctx.use24HourClock ? now.hour : (now.hour % 12 == 0 ? 12 : now.hour % 12))
        .toString()
        .padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('RETRO TUBE', style: TextStyle(fontSize: 9.5, color: ctx.subFg, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text('Nixie Glow Bar', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: ctx.fg)),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: ctx.innerBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.citrus.withAlpha(90)),
          ),
          child: Text(
            '$hh : $mm',
            style: AppTheme.mono(size: 22, color: AppColors.citrus),
          ),
        ),
      ],
    );
  }
}

class _SfLondonOverlap extends StatelessWidget {
  final TileRenderContext ctx;
  const _SfLondonOverlap({required this.ctx});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TileTopMeta(
          left: 'TEAM SYNC',
          color: ctx.subFg,
          right: TilePill(text: '8A–12P PST', bg: AppColors.citrus, fg: AppColors.slate),
        ),
        Text(
          'SF — London Overlap',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: ctx.fg),
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: 0.62,
            minHeight: 8,
            backgroundColor: ctx.innerBg,
            color: AppColors.citrus,
          ),
        ),
      ],
    );
  }
}

class _AtelierDeskClock extends StatelessWidget {
  final TileRenderContext ctx;
  const _AtelierDeskClock({required this.ctx});

  @override
  Widget build(BuildContext context) {
    final s = ctx.state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TileTopMeta(left: 'ATELIER DESK CLOCK', color: ctx.subFg),
        const SizedBox(height: 12),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: CustomPaint(
                    painter: AnalogDialPainter(
                      now: s.now,
                      ringColor: ctx.subFg.withAlpha(70),
                      handColor: ctx.fg,
                      accentColor: ctx.accent,
                      showSeconds: ctx.showLiveSeconds,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        s.formatClock(s.now, use24h: ctx.use24HourClock),
                        style: AppTheme.mono(size: 32, color: ctx.fg),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${s.weekdayFull(s.now)} · ${s.monthShort(s.now)} ${s.now.day}',
                      style: TextStyle(fontSize: 11.5, color: ctx.subFg, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 10),
                    TilePill(text: 'NEXT ALARM 06:30', bg: ctx.innerBg, fg: ctx.fg),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DualTimers extends StatelessWidget {
  final TileRenderContext ctx;
  const _DualTimers({required this.ctx});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TileTopMeta(left: 'KITCHEN · LAB', color: ctx.subFg, right: Text('Dual Timers', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: ctx.fg))),
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                decoration: BoxDecoration(color: AppColors.slate, borderRadius: BorderRadius.circular(14)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Brew', style: TextStyle(color: Colors.white70, fontSize: 11)),
                    Text('03:45', style: AppTheme.mono(size: 14, color: AppColors.citrus)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                decoration: BoxDecoration(color: ctx.innerBg, borderRadius: BorderRadius.circular(14)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Stretch', style: TextStyle(color: ctx.subFg, fontSize: 11)),
                    Text('10:00', style: AppTheme.mono(size: 14, color: ctx.fg)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _WordClock extends StatelessWidget {
  final TileRenderContext ctx;
  const _WordClock({required this.ctx});

  @override
  Widget build(BuildContext context) {
    final now = ctx.state.now;
    final words = _timeInWords(now);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('WORD CLOCK', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: ctx.subFg)),
              const SizedBox(height: 4),
              Text(
                words,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: ctx.fg, height: 1.15),
              ),
            ],
          ),
        ),
        Icon(Icons.schedule_rounded, size: 22, color: ctx.fg),
      ],
    );
  }

  String _timeInWords(DateTime dt) {
    const hours = [
      'Twelve', 'One', 'Two', 'Three', 'Four', 'Five',
      'Six', 'Seven', 'Eight', 'Nine', 'Ten', 'Eleven'
    ];
    final h = dt.hour % 12;
    final nextH = (dt.hour + 1) % 12;
    final m = dt.minute;
    if (m < 8) return "${hours[h]} O'Clock";
    if (m < 23) return 'Quarter Past ${hours[h]}';
    if (m < 38) return 'Half Past ${hours[h]}';
    if (m < 53) return 'Quarter to ${hours[nextH]}';
    return "Nearly ${hours[nextH]}";
  }
}
