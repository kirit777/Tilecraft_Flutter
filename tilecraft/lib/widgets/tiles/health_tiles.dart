import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'tile_chrome.dart';

Widget buildHealthTile(TileRenderContext ctx) {
  switch (ctx.spec.id) {
    case 'activity_rings':
      return _ActivityRingsTile(ctx: ctx);
    case 'step_counter':
      final steps = ctx.state.steps;
      final pct = ((steps / 10000) * 100).round().clamp(0, 100);
      return MetricSmallTile(
        ctx: ctx,
        topLeft: '$pct%',
        topIcon: Icons.directions_walk_rounded,
        value: _fmtSteps(steps),
        sublabel: 'Tap +250 steps',
        title: 'Steps · 2×2',
        onInnerTap: () => ctx.state.addSteps(250),
      );
    case 'hydration':
      final water = ctx.state.waterLiters;
      final cups = (water / 0.3).round();
      return MetricSmallTile(
        ctx: ctx,
        topLeft: '$cups/8',
        topIcon: Icons.water_drop_outlined,
        value: '${water.toStringAsFixed(1)}L',
        sublabel: 'Tap +0.2L',
        title: 'Water · 2×2',
        onInnerTap: ctx.state.addWater,
      );
    case 'sleep_recovery':
      return _SleepRecoveryTile(ctx: ctx);
    case 'resting_pulse':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.favorite_rounded,
        value: '64',
        unit: 'bpm',
        sublabel: 'Optimal calm',
        title: 'Resting Pulse',
      );
    case 'breathwork':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.self_improvement_rounded,
        value: '12m',
        sublabel: '4-7-8 Rhythm',
        title: 'Breathwork',
      );
    case 'weekly_run_log':
      return _WeeklyRunLog(ctx: ctx);
    case 'stand_hours':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.accessibility_new_rounded,
        value: '9/12',
        sublabel: 'Active hours',
        title: 'Stand Hours',
      );
    case 'macro_pulse':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.restaurant_rounded,
        value: '95g',
        unit: '/130',
        sublabel: 'Daily protein',
        title: 'Macro Pulse',
      );
    case 'peak_training':
      return Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('HRV +8 MS', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: ctx.subFg)),
                const SizedBox(height: 2),
                Text('Peak Training Day', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: ctx.fg)),
                Text('Recovery above baseline', style: TextStyle(fontSize: 11, color: ctx.subFg)),
              ],
            ),
          ),
          Text('94', style: AppTheme.mono(size: 30, color: ctx.fg)),
        ],
      );
    case 'active_kcal':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.local_fire_department_rounded,
        value: '540',
        sublabel: 'Active burn',
        title: 'Active Kcal',
      );
    case 'caffeine':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.coffee_outlined,
        value: '120',
        unit: 'mg',
        sublabel: '2 espressos',
        title: 'Caffeine',
      );
    case 'morning_cycling':
      return Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('CARDIO', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: ctx.accent)),
                const SizedBox(height: 2),
                Text('Morning Cycling Log', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: ctx.fg)),
                Text('18.4 km · Avg 24.2 km/h', style: TextStyle(fontSize: 11, color: ctx.subFg)),
              ],
            ),
          ),
          Icon(Icons.directions_bike_rounded, size: 28, color: ctx.accent),
        ],
      );
    case 'blood_oxygen':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.bloodtype_outlined,
        value: '99%',
        sublabel: 'SpO2 steady',
        title: 'Blood Oxygen',
      );
    case 'mobility_flow':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.spa_rounded,
        value: '14',
        unit: 'days',
        sublabel: 'Stretch streak',
        title: 'Mobility Flow',
      );
    case 'strength_split':
      return _StrengthSplitTile(ctx: ctx);
    case 'vitamins':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.medication_outlined,
        value: '2/2',
        sublabel: 'D3 + Omega-3',
        title: 'Vitamins',
      );
    case 'vo2_max':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.monitor_heart_rounded,
        value: '48',
        sublabel: 'Superior zone',
        title: 'VO2 Max',
      );
    case 'fasting_window':
      return Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('NUTRITION', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: ctx.subFg)),
                const SizedBox(height: 2),
                Text('Fasting Window 16:8', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: ctx.fg)),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: 0.83,
                    minHeight: 7,
                    backgroundColor: ctx.innerBg,
                    color: AppColors.citrus,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text('13h 20m', style: AppTheme.mono(size: 16, color: ctx.fg)),
        ],
      );
    case 'tempo_pace':
      return Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('RUNNING', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: ctx.subFg)),
                const SizedBox(height: 2),
                Text('5K Tempo Pace', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: ctx.fg)),
                Text('Best split 4:28 /km', style: TextStyle(fontSize: 11, color: ctx.subFg)),
              ],
            ),
          ),
          Icon(Icons.directions_run_rounded, size: 28, color: ctx.fg),
        ],
      );
    default:
      return _ActivityRingsTile(ctx: ctx);
  }
}

String _fmtSteps(int steps) {
  final s = steps.toString();
  if (s.length <= 3) return s;
  return '${s.substring(0, s.length - 3)},${s.substring(s.length - 3)}';
}

class _ActivityRingsTile extends StatelessWidget {
  final TileRenderContext ctx;
  const _ActivityRingsTile({required this.ctx});

  @override
  Widget build(BuildContext context) {
    final movePct = (ctx.state.steps / 10000).clamp(0.2, 1.0);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('ACTIVITY RINGS', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: ctx.subFg)),
              const SizedBox(height: 4),
              Text('540 kcal', style: AppTheme.mono(size: 19, color: ctx.fg)),
              const SizedBox(height: 2),
              Text('42 min · 9/12 hr', style: TextStyle(fontSize: 11, color: ctx.subFg)),
            ],
          ),
        ),
        SizedBox(
          width: 68,
          height: 68,
          child: CustomPaint(
            painter: ActivityRingsPainter(
              move: movePct,
              exercise: 0.78,
              stand: 0.75,
              trackColor: ctx.subFg.withAlpha(45),
            ),
          ),
        ),
      ],
    );
  }
}

class _SleepRecoveryTile extends StatelessWidget {
  final TileRenderContext ctx;
  const _SleepRecoveryTile({required this.ctx});

  @override
  Widget build(BuildContext context) {
    final stats = [
      ('TOTAL', '7h 48m', AppColors.slate, Colors.white),
      ('DEEP', '1h 52m', ctx.innerBg, ctx.fg),
      ('REM', '2h 10m', ctx.innerBg, ctx.fg),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TileTopMeta(
          left: 'SLEEP & RECOVERY',
          color: ctx.subFg,
          right: TilePill(text: '92% Ready', bg: AppColors.citrus, fg: AppColors.slate),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Row(
            children: stats.map((st) {
              return Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: st.$3, borderRadius: BorderRadius.circular(14)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(st.$1, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: st.$4.withAlpha(180))),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(st.$2, style: AppTheme.mono(size: 16, color: st.$4)),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _WeeklyRunLog extends StatelessWidget {
  final TileRenderContext ctx;
  const _WeeklyRunLog({required this.ctx});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TileTopMeta(
          left: 'WEEKLY RUN LOG',
          color: ctx.subFg,
          right: Text('24.6 km', style: AppTheme.mono(size: 13, color: ctx.fg)),
        ),
        AnimatedMiniBars(
          values: const [0.35, 0.72, 0.48, 0.9, 0.55, 0.84, 0.3],
          activeColor: AppColors.citrus,
          mutedColor: AppColors.slate,
          maxHeight: 36,
        ),
      ],
    );
  }
}

class _StrengthSplitTile extends StatelessWidget {
  final TileRenderContext ctx;
  const _StrengthSplitTile({required this.ctx});

  @override
  Widget build(BuildContext context) {
    final splits = [
      ('PUSH', '45m', AppColors.slate, Colors.white),
      ('PULL', '50m', ctx.innerBg, ctx.fg),
      ('LEGS', '40m', ctx.innerBg, ctx.fg),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TileTopMeta(left: 'TRAINING · STRENGTH SPLIT', color: ctx.subFg),
        const SizedBox(height: 12),
        Expanded(
          child: Row(
            children: splits.map((sp) {
              return Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: sp.$3, borderRadius: BorderRadius.circular(14)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(sp.$1, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: sp.$4.withAlpha(180))),
                      Text(sp.$2, style: AppTheme.mono(size: 20, color: sp.$4)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
