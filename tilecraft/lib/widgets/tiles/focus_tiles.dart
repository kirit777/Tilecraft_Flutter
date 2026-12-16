import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'tile_chrome.dart';

Widget buildFocusTile(TileRenderContext ctx) {
  switch (ctx.spec.id) {
    case 'habit_streak_grid':
      return _HabitStreakTile(ctx: ctx);
    case 'device_power':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.battery_charging_full_rounded,
        value: '${ctx.state.batteryLevel}%',
        sublabel: 'Phone & Watch',
        title: 'Device Power',
      );
    case 'sticky_note':
      return _StickyNoteTile(ctx: ctx);
    case 'todays_agenda':
      return _TodaysAgendaTile(ctx: ctx);
    case 'deep_work':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.bolt_rounded,
        value: '3.5h',
        sublabel: 'Flow sessions',
        title: 'Deep Work',
      );
    case 'wednesday_date':
      final now = ctx.state.now;
      return MetricSmallTile(
        ctx: ctx,
        topLeft: ctx.state.monthShort(now),
        value: '${now.day}',
        sublabel: ctx.state.weekdayFull(now),
        title: 'Calendar',
      );
    case 'screen_time_budget':
      return _ScreenTimeTile(ctx: ctx);
    case 'book_progress':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.menu_book_rounded,
        value: '64%',
        sublabel: 'Ch. 9 · 142 pages',
        title: 'Book Progress',
      );
    case 'unread_mail':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.mail_outline_rounded,
        value: '04',
        sublabel: 'Priority inbox',
        title: 'Unread Mail',
      );
    case 'daily_quote':
      return _QuoteTile(ctx: ctx);
    case 'new_thought':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.mic_none_rounded,
        value: '+ New',
        sublabel: 'Voice or text note',
        title: 'Quick Thought',
      );
    case 'focus_score':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.track_changes_rounded,
        value: '92',
        sublabel: 'Top 8% today',
        title: 'Focus Score',
      );
    case 'code_commit_pulse':
      return _CodeCommitPulse(ctx: ctx);
    case 'saved_links':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.bookmark_outline_rounded,
        value: '19',
        sublabel: 'Reading list',
        title: 'Saved Links',
      );
    case 'next_meeting':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.videocam_outlined,
        value: '14:00',
        sublabel: 'Design Sprint',
        title: 'Calendar',
      );
    case 'sprint_board':
      return _SprintBoardTile(ctx: ctx);
    case 'sprints_today':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.flash_on_rounded,
        value: '06',
        sublabel: 'Pomodoros done',
        title: 'Sprints Today',
      );
    case 'cloud_drive':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.cloud_done_outlined,
        value: '72%',
        sublabel: '144 / 200 GB',
        title: 'Cloud Drive',
      );
    case 'weekly_spend':
      return Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('BUDGET', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: ctx.subFg)),
                const SizedBox(height: 2),
                Text('Weekly Spend', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: ctx.fg)),
                Text('Under budget by \$45', style: TextStyle(fontSize: 11, color: ctx.subFg)),
              ],
            ),
          ),
          Text('\$215', style: AppTheme.mono(size: 24, color: ctx.fg)),
        ],
      );
    case 'quick_workflow_dock':
      return Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('ACTIONS', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: ctx.accent)),
                const SizedBox(height: 3),
                Text('Quick Workflow Dock', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: ctx.fg)),
                Text('Scan · Voice Memo · Focus', style: TextStyle(fontSize: 10.5, color: ctx.subFg)),
              ],
            ),
          ),
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(color: AppColors.citrus, shape: BoxShape.circle),
            child: const Icon(Icons.play_arrow_rounded, color: AppColors.slate),
          ),
        ],
      );
    default:
      return _HabitStreakTile(ctx: ctx);
  }
}

class _HabitStreakTile extends StatelessWidget {
  final TileRenderContext ctx;
  const _HabitStreakTile({required this.ctx});

  @override
  Widget build(BuildContext context) {
    const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final days = ctx.state.habitDays;
    final doneCount = days.where((d) => d).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Morning Run · 12-day streak',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: ctx.fg),
              ),
            ),
            Text(
              '$doneCount/7',
              style: AppTheme.mono(size: 12, color: AppColors.switchActive),
            ),
          ],
        ),
        Row(
          children: List.generate(7, (i) {
            final active = days[i];
            return Expanded(
              child: GestureDetector(
                onTap: ctx.interactive ? () => ctx.state.toggleHabitDay(i) : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.symmetric(horizontal: 2.5),
                  height: 28,
                  decoration: BoxDecoration(
                    color: active ? AppColors.citrus : ctx.innerBg,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    labels[i],
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: active ? AppColors.slate : ctx.subFg,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _StickyNoteTile extends StatelessWidget {
  final TileRenderContext ctx;
  const _StickyNoteTile({required this.ctx});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TileTopMeta(left: 'NOTE', color: ctx.subFg, right: Icon(Icons.push_pin_rounded, size: 14, color: ctx.fg)),
        const Spacer(),
        Text(
          ctx.state.stickyNote,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: ctx.fg, height: 1.25),
        ),
        const Spacer(),
        Text('Sticky Note', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: ctx.subFg)),
      ],
    );
  }
}

class _TodaysAgendaTile extends StatelessWidget {
  final TileRenderContext ctx;
  const _TodaysAgendaTile({required this.ctx});

  @override
  Widget build(BuildContext context) {
    final tasks = ctx.state.agendaTasks;
    final done = tasks.where((t) => t.done).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                "Today's Top ${tasks.length}",
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: ctx.fg),
              ),
            ),
            TilePill(text: '$done/${tasks.length} DONE', bg: AppColors.citrus, fg: AppColors.slate),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(tasks.length, (i) {
              final t = tasks[i];
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: ctx.interactive ? () => ctx.state.toggleTask(i) : null,
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: t.done ? AppColors.switchActive : Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: t.done ? AppColors.switchActive : ctx.subFg,
                          width: 1.8,
                        ),
                      ),
                      child: t.done ? const Icon(Icons.check, size: 12, color: Colors.white) : null,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        t.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: t.done ? ctx.subFg : ctx.fg,
                          decoration: t.done ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ),
                    Text(t.time, style: AppTheme.mono(size: 10, color: ctx.subFg)),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _ScreenTimeTile extends StatelessWidget {
  final TileRenderContext ctx;
  const _ScreenTimeTile({required this.ctx});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('NEXT UP · IN 18 MIN', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: ctx.accent)),
                  const SizedBox(height: 2),
                  Text('Product Sync · Room 4B', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: ctx.fg)),
                ],
              ),
            ),
            TilePill(text: '11:00', bg: ctx.innerBg, fg: ctx.fg, fontSize: 11),
          ],
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: 0.42,
            minHeight: 7,
            backgroundColor: ctx.innerBg,
            color: AppColors.citrus,
          ),
        ),
      ],
    );
  }
}

class _QuoteTile extends StatelessWidget {
  final TileRenderContext ctx;
  const _QuoteTile({required this.ctx});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('DAILY QUOTE', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: ctx.subFg)),
        Text(
          '"Simplicity is about subtracting the obvious and adding the meaningful."',
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: ctx.fg, height: 1.3),
        ),
        Text('— John Maeda', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: ctx.subFg)),
      ],
    );
  }
}

class _CodeCommitPulse extends StatelessWidget {
  final TileRenderContext ctx;
  const _CodeCommitPulse({required this.ctx});

  @override
  Widget build(BuildContext context) {
    final shades = [1, 3, 2, 4, 4, 2, 3, 1, 4, 3, 2, 4];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TileTopMeta(
          left: 'CODE COMMIT PULSE',
          color: ctx.subFg,
          right: Text('42 THIS WEEK', style: AppTheme.mono(size: 10, color: ctx.fg)),
        ),
        Row(
          children: shades.map((lvl) {
            return Expanded(
              child: Container(
                height: 22,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: lvl >= 4
                      ? AppColors.slate
                      : lvl == 3
                          ? AppColors.citrus
                          : lvl == 2
                              ? AppColors.citrus.withAlpha(140)
                              : ctx.innerBg,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _SprintBoardTile extends StatelessWidget {
  final TileRenderContext ctx;
  const _SprintBoardTile({required this.ctx});

  @override
  Widget build(BuildContext context) {
    final cols = [
      ('TO DO', '05', ctx.innerBg, ctx.fg),
      ('DOING', '02', AppColors.slate, Colors.white),
      ('DONE', '14', AppColors.citrus, AppColors.slate),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TileTopMeta(left: 'KANBAN · SPRINT BOARD', color: ctx.subFg),
        const SizedBox(height: 10),
        Expanded(
          child: Row(
            children: cols.map((c) {
              return Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: c.$3, borderRadius: BorderRadius.circular(14)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(c.$1, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: c.$4.withAlpha(180))),
                      Text(c.$2, style: AppTheme.mono(size: 24, color: c.$4)),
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
