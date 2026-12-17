import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'tile_chrome.dart';

Widget buildHealthTile(TileRenderContext ctx) {
  final s = ctx.state;
  final real = ctx.useRealData;

  switch (ctx.spec.id) {
    case 'activity_rings':
      return _ActivityRingsTile(ctx: ctx);
    case 'step_counter':
      final steps = real ? s.realSteps : s.demoSteps;
      final goal = real ? s.intVal('stepGoal', 10000).clamp(1000, 50000) : 10000;
      final pct = ((steps / goal) * 100).round().clamp(0, 100);
      return MetricSmallTile(
        ctx: ctx,
        topLeft: real ? 'LIVE · $pct%' : '$pct%',
        topIcon: Icons.directions_walk_rounded,
        value: _fmtSteps(steps),
        sublabel: real ? 'Phone sensor steps' : 'Steps · 2×2',
        title: real ? 'Step Counter' : 'Steps · 2×2',
      );
    case 'hydration':
      final water = real ? s.waterLiters : 1.8;
      final goal = real ? s.dblVal('waterGoalLiters', 2.5) : 2.4;
      return MetricSmallTile(
        ctx: ctx,
        topLeft: '${water.toStringAsFixed(1)}/${goal.toStringAsFixed(1)}L',
        topIcon: Icons.water_drop_outlined,
        value: '${water.toStringAsFixed(1)}L',
        sublabel: real ? 'Tap +0.2L' : '6/8 cups',
        title: 'Water · 2×2',
        onInnerTap: real ? s.addWater : null,
      );
    case 'sleep_recovery':
      return _SleepRecoveryTile(ctx: ctx);
    case 'resting_pulse':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.favorite_rounded,
        value: '${real ? s.intVal('restingPulse', 64) : 64}',
        unit: 'bpm',
        sublabel: 'Optimal calm',
        title: 'Resting Pulse',
      );
    case 'breathwork':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.self_improvement_rounded,
        value: '${real ? s.intVal('breathMin', 5) : 12}m',
        sublabel: '4-7-8 Rhythm',
        title: 'Breathwork',
      );
    case 'weekly_run_log':
      return _WeeklyRunLog(ctx: ctx);
    case 'stand_hours':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.accessibility_new_rounded,
        value: '${real ? s.intVal('standHours', 6) : 9}/12',
        sublabel: 'Active hours',
        title: 'Stand Hours',
      );
    case 'macro_pulse':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.restaurant_rounded,
        value: '${real ? s.intVal('proteinGrams', 75) : 95}g',
        unit: '/${real ? s.intVal('proteinGoal', 130) : 130}',
        sublabel: 'Daily protein',
        title: 'Macro Pulse',
      );
    case 'peak_training':
      final score = real
          ? (60 + (s.realSteps ~/ 300) + (s.dblVal('sleepHours', 7.5) * 3).toInt()).clamp(50, 99)
          : 94;
      return Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('READINESS', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: ctx.subFg)),
                const SizedBox(height: 2),
                Text('Peak Training Day', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: ctx.fg)),
                Text(real ? 'From steps & sleep' : 'Recovery above baseline', style: TextStyle(fontSize: 11, color: ctx.subFg)),
              ],
            ),
          ),
          Text('$score', style: AppTheme.mono(size: 30, color: ctx.fg)),
        ],
      );
    case 'active_kcal':
      final kcal = real ? (s.realSteps * 0.045).round() : 540;
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.local_fire_department_rounded,
        value: '$kcal',
        sublabel: real ? 'From ${s.realSteps} steps' : 'Active burn',
        title: 'Active Kcal',
      );
    case 'caffeine':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.coffee_outlined,
        value: '${real ? s.intVal('caffeineMg', 60) : 120}',
        unit: 'mg',
        sublabel: 'Daily intake',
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
                Text(
                  real
                      ? '${s.dblVal('cyclingKm', 10.5).toStringAsFixed(1)} km · Avg ${s.dblVal('cyclingSpeed', 22.0)} km/h'
                      : '18.4 km · Avg 24.2 km/h',
                  style: TextStyle(fontSize: 11, color: ctx.subFg),
                ),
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
        value: '${real ? s.intVal('spo2', 99) : 99}%',
        sublabel: 'SpO2 steady',
        title: 'Blood Oxygen',
      );
    case 'mobility_flow':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.spa_rounded,
        value: '${real ? s.intVal('mobilityStreak', 7) : 14}',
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
        value: '${real ? s.intVal('vitaminsTaken', 1) : 2}/${real ? s.intVal('vitaminsTotal', 2) : 2}',
        sublabel: 'Daily supplements',
        title: 'Vitamins',
      );
    case 'vo2_max':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.monitor_heart_rounded,
        value: '${real ? s.intVal('vo2Max', 46) : 48}',
        sublabel: 'Cardio fitness',
        title: 'VO2 Max',
      );
    case 'fasting_window':
      final mins = real ? s.fastingElapsedMin : 800;
      final goal = real ? s.intVal('fastingGoalHours', 16) : 16;
      final lbl = real && !s.fastingRunning ? 'Ready' : '${mins ~/ 60}h ${mins % 60}m';
      return Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('NUTRITION', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: ctx.subFg)),
                const SizedBox(height: 2),
                Text('Fasting Window $goal:8', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: ctx.fg)),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: (mins / (goal * 60)).clamp(0.05, 1.0),
                    minHeight: 7,
                    backgroundColor: ctx.innerBg,
                    color: AppColors.citrus,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(lbl, style: AppTheme.mono(size: 16, color: ctx.fg)),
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
                Text('Best split ${real ? s.strVal('tempoPace', '4:45') : '4:28'} /km', style: TextStyle(fontSize: 11, color: ctx.subFg)),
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
    final s = ctx.state;
    final real = ctx.useRealData;
    final steps = real ? s.realSteps : s.demoSteps;
    final kcal = real ? (steps * 0.045).round() : 540;
    final movePct = (steps / (real ? s.intVal('stepGoal', 10000) : 10000)).clamp(0.08, 1.0);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('ACTIVITY RINGS', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: ctx.subFg)),
              const SizedBox(height: 4),
              Text('$kcal kcal', style: AppTheme.mono(size: 19, color: ctx.fg)),
              const SizedBox(height: 2),
              Text(
                real ? '$steps steps · ${s.waterLiters.toStringAsFixed(1)}L' : '42 min · 9/12 hr',
                style: TextStyle(fontSize: 11, color: ctx.subFg),
              ),
            ],
          ),
        ),
        SizedBox(
          width: 68,
          height: 68,
          child: CustomPaint(
            painter: ActivityRingsPainter(
              move: movePct,
              exercise: real ? (s.waterLiters / 2.5).clamp(0.08, 1.0) : 0.78,
              stand: real ? (s.intVal('standHours', 6) / 12).clamp(0.08, 1.0) : 0.75,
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
    final s = ctx.state;
    final real = ctx.useRealData;
    final stats = [
      ('TOTAL', real ? '${s.dblVal('sleepHours', 7.5).toStringAsFixed(1)}h' : '7h 48m', AppColors.slate, Colors.white),
      ('DEEP', real ? '${s.dblVal('sleepDeepHours', 1.8).toStringAsFixed(1)}h' : '1h 52m', ctx.innerBg, ctx.fg),
      ('REM', real ? '${s.dblVal('sleepRemHours', 2.0).toStringAsFixed(1)}h' : '2h 10m', ctx.innerBg, ctx.fg),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TileTopMeta(left: 'SLEEP & RECOVERY', color: ctx.subFg, right: TilePill(text: '92% Ready', bg: AppColors.citrus, fg: AppColors.slate)),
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
                      FittedBox(fit: BoxFit.scaleDown, child: Text(st.$2, style: AppTheme.mono(size: 16, color: st.$4))),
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
    final km = ctx.useRealData ? ctx.state.dblVal('weeklyRunKm', 12.4) : 24.6;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TileTopMeta(left: 'WEEKLY RUN LOG', color: ctx.subFg, right: Text('${km.toStringAsFixed(1)} km', style: AppTheme.mono(size: 13, color: ctx.fg))),
        const AnimatedMiniBars(values: [0.35, 0.72, 0.48, 0.9, 0.55, 0.84, 0.3], activeColor: AppColors.citrus, mutedColor: AppColors.slate, maxHeight: 36),
      ],
    );
  }
}

class _StrengthSplitTile extends StatelessWidget {
  final TileRenderContext ctx;
  const _StrengthSplitTile({required this.ctx});

  @override
  Widget build(BuildContext context) {
    final s = ctx.state;
    final real = ctx.useRealData;
    final splits = [
      ('PUSH', '${real ? s.intVal('pushMin', 45) : 45}m', AppColors.slate, Colors.white),
      ('PULL', '${real ? s.intVal('pullMin', 45) : 50}m', ctx.innerBg, ctx.fg),
      ('LEGS', '${real ? s.intVal('legsMin', 40) : 40}m', ctx.innerBg, ctx.fg),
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
