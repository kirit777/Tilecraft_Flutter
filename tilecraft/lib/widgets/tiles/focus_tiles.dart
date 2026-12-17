import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'tile_chrome.dart';

Widget buildFocusTile(TileRenderContext ctx) {
  final s = ctx.state;
  final real = ctx.useRealData;

  switch (ctx.spec.id) {
    case 'habit_streak_grid':
      return _HabitStreakTile(ctx: ctx);
    case 'device_power':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.battery_charging_full_rounded,
        value: '${real ? s.batteryLevel : 86}%',
        sublabel: real && s.liveData.isCharging ? 'Charging now' : 'Phone & Watch',
        title: 'Device Power',
      );
    case 'sticky_note':
      return _StickyNoteTile(ctx: ctx);
    case 'todays_agenda':
      return _TodaysAgendaTile(ctx: ctx);
    case 'deep_work':
      final m = real ? s.intVal('deepWorkMin', 90) : 210;
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.bolt_rounded,
        value: '${(m / 60).toStringAsFixed(1)}h',
        sublabel: 'Flow sessions',
        title: 'Deep Work',
      );
    case 'wednesday_date':
      final now = ctx.displayNow;
      return MetricSmallTile(
        ctx: ctx,
        topLeft: s.monthShort(now),
        value: '${now.day}',
        sublabel: s.weekdayFull(now),
        title: 'Calendar',
      );
    case 'screen_time_budget':
      return _ScreenTimeTile(ctx: ctx);
    case 'book_progress':
      final pg = real ? s.intVal('bookPage', 120) : 142;
      final tot = real ? s.intVal('bookTotalPages', 320).clamp(1, 9999) : 222;
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.menu_book_rounded,
        value: '${(pg * 100 / tot).round()}%',
        sublabel: real ? 'Pg $pg / $tot' : 'Ch. 9 · 142 pages',
        title: real ? s.strVal('bookTitle', 'Book Progress') : 'Book Progress',
      );
    case 'unread_mail':
      final cnt = real ? s.intVal('unreadCount', 0) : 4;
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.mail_outline_rounded,
        value: cnt.toString().padLeft(2, '0'),
        sublabel: 'Priority inbox',
        title: 'Unread Mail',
      );
    case 'daily_quote':
      return _QuoteTile(ctx: ctx);
    case 'new_thought':
      final list = s.thoughts;
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.lightbulb_outline_rounded,
        value: real ? '${list.length}' : '+ New',
        sublabel: real && list.isNotEmpty ? list.first : 'Voice or text note',
        title: 'Quick Thought',
      );
    case 'focus_score':
      final done = s.agendaTasks.where((t) => t.done).length;
      final score = real ? (45 + done * 15 + s.intVal('sprintsToday', 2) * 5).clamp(10, 100) : 92;
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.track_changes_rounded,
        value: '$score',
        sublabel: real ? 'From tasks & sprints' : 'Top 8% today',
        title: 'Focus Score',
      );
    case 'code_commit_pulse':
      return _CodeCommitPulse(ctx: ctx);
    case 'saved_links':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.bookmark_outline_rounded,
        value: '${real ? s.savedLinks.length : 19}',
        sublabel: 'Reading list',
        title: 'Saved Links',
      );
    case 'next_meeting':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.videocam_outlined,
        value: real ? s.strVal('nextMeetingTime', '14:00') : '14:00',
        sublabel: real ? s.strVal('nextMeetingTitle', 'Team Sync') : 'Design Sprint',
        title: 'Calendar',
      );
    case 'sprint_board':
      return _SprintBoardTile(ctx: ctx);
    case 'sprints_today':
      final sp = real ? s.intVal('sprintsToday', 2) : 6;
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.flash_on_rounded,
        value: sp.toString().padLeft(2, '0'),
        sublabel: 'Pomodoros done',
        title: 'Sprints Today',
      );
    case 'cloud_drive':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.cloud_done_outlined,
        value: real ? '${s.liveData.storagePct}%' : '72%',
        sublabel: real ? s.liveData.storageLabel : '144 / 200 GB',
        title: real ? 'Device Storage' : 'Cloud Drive',
      );
    case 'weekly_spend':
      final spent = real ? s.dblVal('weeklySpend', 85).round() : 215;
      final budget = real ? s.dblVal('weeklyBudget', 250).round() : 260;
      final rem = budget - spent;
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
                Text(rem >= 0 ? 'Under budget by \$$rem' : 'Over budget by \$${rem.abs()}',
                    style: TextStyle(fontSize: 11, color: ctx.subFg)),
              ],
            ),
          ),
          Text('\$$spent', style: AppTheme.mono(size: 24, color: ctx.fg)),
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
                Text('Tasks · Timer · Notes', style: TextStyle(fontSize: 10.5, color: ctx.subFg)),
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
    final days = ctx.useRealData ? ctx.state.habitDays : [true, true, true, true, true, false, false];
    final doneCount = days.where((d) => d).length;
    final title = ctx.useRealData ? ctx.state.strVal('habitName', 'Morning Run') : 'Morning Run · 12-day streak';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: ctx.fg)),
            ),
            Text('$doneCount/7', style: AppTheme.mono(size: 12, color: AppColors.switchActive)),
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
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: active ? AppColors.slate : ctx.subFg),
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
    final note = ctx.useRealData ? ctx.state.stickyNote : 'Ship v2 widgets before 5 PM';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TileTopMeta(left: 'NOTE', color: ctx.subFg, right: Icon(Icons.push_pin_rounded, size: 14, color: ctx.fg)),
        const Spacer(),
        Text(note, maxLines: 3, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: ctx.fg, height: 1.25)),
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
    final tasks = ctx.useRealData
        ? ctx.state.agendaTasks
        : [
            (title: 'Ship widget customizer spec', time: '09:30', done: true),
            (title: 'Widget Sync Review', time: '11:00', done: false),
            (title: 'Review iOS 18 lock icons', time: '14:00', done: false),
          ];
    final count = ctx.useRealData ? ctx.state.agendaTasks.length : 3;
    final done = ctx.useRealData
        ? ctx.state.agendaTasks.where((t) => t.done).length
        : 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text("Today's Top $count", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: ctx.fg)),
            ),
            TilePill(text: '$done/$count DONE', bg: AppColors.citrus, fg: AppColors.slate),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: count == 0
              ? Center(child: Text('Add tasks below', style: TextStyle(fontSize: 12, color: ctx.subFg)))
              : Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(count.clamp(0, 3), (i) {
                    final isDone = ctx.useRealData ? ctx.state.agendaTasks[i].done : (tasks[i] as dynamic).done as bool;
                    final title = ctx.useRealData ? ctx.state.agendaTasks[i].title : (tasks[i] as dynamic).title as String;
                    final time = ctx.useRealData ? ctx.state.agendaTasks[i].time : (tasks[i] as dynamic).time as String;
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: ctx.interactive && ctx.useRealData ? () => ctx.state.toggleTask(i) : null,
                      child: Row(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              color: isDone ? AppColors.switchActive : Colors.transparent,
                              shape: BoxShape.circle,
                              border: Border.all(color: isDone ? AppColors.switchActive : ctx.subFg, width: 1.8),
                            ),
                            child: isDone ? const Icon(Icons.check, size: 12, color: Colors.white) : null,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isDone ? ctx.subFg : ctx.fg,
                                decoration: isDone ? TextDecoration.lineThrough : null,
                              ),
                            ),
                          ),
                          Text(time, style: AppTheme.mono(size: 10, color: ctx.subFg)),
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
    final title = ctx.useRealData ? ctx.state.strVal('nextMeetingTitle', 'Team Sync') : 'Product Sync · Room 4B';
    final time = ctx.useRealData ? ctx.state.strVal('nextMeetingTime', '14:00') : '11:00';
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
                  Text('NEXT UP', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: ctx.accent)),
                  const SizedBox(height: 2),
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: ctx.fg)),
                ],
              ),
            ),
            TilePill(text: time, bg: ctx.innerBg, fg: ctx.fg, fontSize: 11),
          ],
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(value: 0.42, minHeight: 7, backgroundColor: ctx.innerBg, color: AppColors.citrus),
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
    final q = ctx.useRealData
        ? ctx.state.strVal('quoteText', 'Simplicity is about subtracting the obvious.')
        : 'Simplicity is about subtracting the obvious and adding the meaningful.';
    final author = ctx.useRealData ? ctx.state.strVal('quoteAuthor', 'John Maeda') : 'John Maeda';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('DAILY QUOTE', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: ctx.subFg)),
        Text('"$q"', maxLines: 3, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: ctx.fg, height: 1.3)),
        Text('— $author', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: ctx.subFg)),
      ],
    );
  }
}

class _CodeCommitPulse extends StatelessWidget {
  final TileRenderContext ctx;
  const _CodeCommitPulse({required this.ctx});

  @override
  Widget build(BuildContext context) {
    final commits = ctx.useRealData ? ctx.state.intVal('commitsThisWeek', 12) : 42;
    final shades = [1, 3, 2, 4, 4, 2, 3, 1, 4, 3, 2, 4];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TileTopMeta(left: 'CODE COMMIT PULSE', color: ctx.subFg, right: Text('$commits THIS WEEK', style: AppTheme.mono(size: 10, color: ctx.fg))),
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
    final s = ctx.state;
    final real = ctx.useRealData;
    final cols = [
      ('TO DO', (real ? s.intVal('kanbanTodo', 3) : 5).toString().padLeft(2, '0'), ctx.innerBg, ctx.fg),
      ('DOING', (real ? s.intVal('kanbanDoing', 1) : 2).toString().padLeft(2, '0'), AppColors.slate, Colors.white),
      ('DONE', (real ? s.intVal('kanbanDone', 5) : 14).toString().padLeft(2, '0'), AppColors.citrus, AppColors.slate),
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
