import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/widget_tile.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';

class WidgetDataEditorPanel extends StatefulWidget {
  final AppState state;
  final WidgetTileSpec spec;
  final ValueChanged<String>? onPhotoPickedForSingle;

  const WidgetDataEditorPanel({
    super.key,
    required this.state,
    required this.spec,
    this.onPhotoPickedForSingle,
  });

  @override
  State<WidgetDataEditorPanel> createState() => _WidgetDataEditorPanelState();
}

class _WidgetDataEditorPanelState extends State<WidgetDataEditorPanel> {
  final _textA = TextEditingController();
  final _textB = TextEditingController();

  @override
  void dispose() {
    _textA.dispose();
    _textB.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.slate : Colors.white;
    final borderColor = isDark ? const Color(0xFF1D2D46) : AppColors.border;
    final body = _buildEditorBody(context, isDark);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.tune_rounded, size: 17, color: AppColors.switchActive),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Live Controls & Data · ${widget.spec.title}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          body,
        ],
      ),
    );
  }

  Widget _buildEditorBody(BuildContext context, bool isDark) {
    final s = widget.state;
    final id = widget.spec.id;

    // 1. REAL SYSTEM MEDIA CONTROLLER (Spotify, YT Music, Apple Music, etc.)
    if (id == 'now_playing' ||
        id == 'sunday_mixtape' ||
        id == 'podcast_player' ||
        id == 'solaris_ep' ||
        id == 'audiobook_chapter' ||
        id == 'live_lyrics' ||
        id == 'rainforest_sound' ||
        id == 'id_track' ||
        id == 'curated_drops' ||
        id == 'up_next') {
      final live = s.liveData;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            live.mediaTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ),
          Text(
            '${live.mediaArtist} · Volume ${live.mediaVol}%',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.white60 : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _circleBtn(Icons.skip_previous_rounded, s.mediaPrev, isDark),
              _circleBtn(
                live.isAudioActive ? Icons.pause_rounded : Icons.play_arrow_rounded,
                s.mediaPlayPause,
                isDark,
                primary: true,
              ),
              _circleBtn(Icons.skip_next_rounded, s.mediaNext, isDark),
              _circleBtn(Icons.volume_down_rounded, () => s.adjustSystemVolume(-1), isDark),
              _circleBtn(Icons.volume_up_rounded, () => s.adjustSystemVolume(1), isDark),
            ],
          ),
          if (!live.hasNotificationAccess) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: s.openNotificationAccess,
                icon: const Icon(Icons.music_note_rounded, size: 16),
                label: const Text('Enable Live Song Title Access (Spotify / YT Music)'),
                style: OutlinedButton.styleFrom(
                  shape: const StadiumBorder(),
                  foregroundColor: AppColors.switchActive,
                  side: const BorderSide(color: AppColors.switchActive),
                ),
              ),
            ),
          ],
        ],
      );
    }

    // 2. SYSTEM VOLUME / EQUALIZER
    if (id == 'media_vol' || id == 'audio_equalizer') {
      return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Phone Media Volume', style: TextStyle(fontWeight: FontWeight.w700, color: isDark ? Colors.white : AppColors.textPrimary)),
              Text('${s.liveData.mediaVol}%', style: AppTheme.mono(size: 16, color: AppColors.switchActive)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _pillBtn('− Vol', () => s.adjustSystemVolume(-1), isDark),
              _pillBtn(s.liveData.isAudioActive ? 'Pause' : 'Play', s.mediaPlayPause, isDark, primary: true),
              _pillBtn('+ Vol', () => s.adjustSystemVolume(1), isDark),
            ],
          ),
        ],
      );
    }

    // 3. TO-DO LIST (FULL ADD / CHECK / DELETE)
    if (id == 'todays_agenda') {
      final tasks = s.agendaTasks;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                flex: 3,
                child: _inputField(_textA, 'Add new task...', isDark),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 1,
                child: _inputField(_textB, '14:00', isDark),
              ),
              const SizedBox(width: 8),
              _circleBtn(Icons.add_rounded, () {
                if (_textA.text.trim().isEmpty) return;
                s.addTask(_textA.text, _textB.text.isEmpty ? 'Today' : _textB.text);
                _textA.clear();
                _textB.clear();
              }, isDark, primary: true),
            ],
          ),
          const SizedBox(height: 12),
          if (tasks.isEmpty)
            Text('No tasks yet. Add your first task above.',
                style: TextStyle(fontSize: 12.5, color: isDark ? Colors.white60 : AppColors.textSecondary))
          else
            ...List.generate(tasks.length, (i) {
              final t = tasks[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => s.toggleTask(i),
                      child: Icon(
                        t.done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                        color: t.done ? AppColors.switchActive : Colors.grey,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        t.title,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          decoration: t.done ? TextDecoration.lineThrough : null,
                          color: isDark ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Text(t.time, style: AppTheme.mono(size: 11, color: Colors.grey)),
                    IconButton(
                      onPressed: () => s.deleteTask(i),
                      icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.dangerText),
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.only(left: 8),
                    ),
                  ],
                ),
              );
            }),
        ],
      );
    }

    // 4. HABIT STREAK (NAME + 7-DAY TOGGLES)
    if (id == 'habit_streak_grid') {
      const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
      final days = s.habitDays;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _inlineTextEdit(
            label: 'Habit Name',
            currentValue: s.strVal('habitName', 'Morning Run'),
            isDark: isDark,
            onSave: (v) => s.updateUserData({'habitName': v}),
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(7, (i) {
              final on = days[i];
              return Expanded(
                child: GestureDetector(
                  onTap: () => s.toggleHabitDay(i),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    height: 36,
                    decoration: BoxDecoration(
                      color: on ? AppColors.citrus : (isDark ? AppColors.slateSurface : AppColors.mist),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      labels[i],
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: on ? AppColors.slate : (isDark ? Colors.white60 : AppColors.textSecondary),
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

    // 5. TIMERS (POMODORO / CHRONOGRAPH / QUICK BREAK / DUAL TIMERS)
    if (id == 'pomodoro') {
      return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _pillBtn(s.pomodoroRunning ? 'Pause' : 'Start', s.togglePomodoro, isDark, primary: true),
              _pillBtn('Reset', s.resetPomodoro, isDark),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [15, 25, 45, 60].map((m) {
              return _pillBtn('${m}m', () => s.resetPomodoro(m), isDark);
            }).toList(),
          ),
        ],
      );
    }
    if (id == 'chronograph') {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _pillBtn(s.chronoRunning ? 'Pause' : 'Start', s.toggleChrono, isDark, primary: true),
          _pillBtn('Reset', s.resetChrono, isDark),
        ],
      );
    }
    if (id == 'quick_break') {
      return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _pillBtn(s.breakRunning ? 'Pause' : 'Start', s.toggleBreakTimer, isDark, primary: true),
              _pillBtn('Reset', s.resetBreakTimer, isDark),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [5, 10, 15, 20].map((m) => _pillBtn('${m}m', () => s.resetBreakTimer(m), isDark)).toList(),
          ),
        ],
      );
    }
    if (id == 'dual_timers') {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _pillBtn(s.dual1Running ? 'Pause Brew' : 'Start Brew', s.toggleDualTimer, isDark, primary: true),
          _pillBtn('Reset', s.resetDualTimer, isDark),
        ],
      );
    }

    // 6. COUNTDOWNS (TOKYO TRIP / MAYA'S BDAY)
    if (id == 'tokyo_trip' || id == 'mayas_bday') {
      final isBday = id == 'mayas_bday';
      final titleKey = isBday ? 'bdayTitle' : 'countdownTitle';
      final dateKey = isBday ? 'bdayDate' : 'countdownDate';
      final curDate = s.strVal(dateKey, isBday ? '2026-12-28' : '2027-01-14');
      return Column(
        children: [
          _inlineTextEdit(
            label: 'Event Title',
            currentValue: s.strVal(titleKey, widget.spec.title),
            isDark: isDark,
            onSave: (v) => s.updateUserData({titleKey: v}),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text('Target Date: $curDate',
                    style: TextStyle(fontWeight: FontWeight.w700, color: isDark ? Colors.white : AppColors.textPrimary)),
              ),
              _pillBtn('Pick Date', () async {
                final init = DateTime.tryParse(curDate) ?? DateTime.now().add(const Duration(days: 30));
                final picked = await showDatePicker(
                  context: context,
                  initialDate: init,
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2035),
                );
                if (picked != null) {
                  final iso =
                      '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                  s.updateUserData({dateKey: iso});
                }
              }, isDark, primary: true),
            ],
          ),
        ],
      );
    }

    // 7. ALARM / SLEEP CUE / NEXT MEETING
    if (id == 'morning_alarm' || id == 'sleep_cue' || id == 'next_meeting' || id == 'screen_time_budget') {
      final timeKey = id == 'morning_alarm'
          ? 'alarmTime'
          : (id == 'sleep_cue' ? 'sleepCueTime' : 'nextMeetingTime');
      return Column(
        children: [
          if (id == 'next_meeting' || id == 'screen_time_budget') ...[
            _inlineTextEdit(
              label: 'Event Title',
              currentValue: s.strVal('nextMeetingTitle', 'Team Sync'),
              isDark: isDark,
              onSave: (v) => s.updateUserData({'nextMeetingTitle': v}),
            ),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
              Expanded(
                child: Text('Scheduled Time: ${s.strVal(timeKey, '06:30')}',
                    style: TextStyle(fontWeight: FontWeight.w700, color: isDark ? Colors.white : AppColors.textPrimary)),
              ),
              _pillBtn('Pick Time', () async {
                final picked = await showTimePicker(context: context, initialTime: TimeOfDay.now());
                if (picked != null) {
                  final hh = picked.hour.toString().padLeft(2, '0');
                  final mm = picked.minute.toString().padLeft(2, '0');
                  s.updateUserData({timeKey: '$hh:$mm'});
                }
              }, isDark, primary: true),
              if (id == 'morning_alarm') ...[
                const SizedBox(width: 6),
                _pillBtn('Clock App', s.openAlarmApp, isDark),
              ],
            ],
          ),
        ],
      );
    }

    // 8. STICKY NOTE / DAILY QUOTE
    if (id == 'sticky_note') {
      return _inlineTextEdit(
        label: 'Sticky Note Text',
        currentValue: s.stickyNote,
        isDark: isDark,
        onSave: (v) => s.updateUserData({'stickyNote': v}),
      );
    }
    if (id == 'daily_quote') {
      return Column(
        children: [
          _inlineTextEdit(
            label: 'Quote',
            currentValue: s.strVal('quoteText'),
            isDark: isDark,
            onSave: (v) => s.updateUserData({'quoteText': v}),
          ),
          const SizedBox(height: 8),
          _inlineTextEdit(
            label: 'Author',
            currentValue: s.strVal('quoteAuthor'),
            isDark: isDark,
            onSave: (v) => s.updateUserData({'quoteAuthor': v}),
          ),
        ],
      );
    }

    // 9. QUICK THOUGHTS / SAVED LINKS
    if (id == 'new_thought') {
      final list = s.thoughts;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: _inputField(_textA, 'Capture a quick thought...', isDark)),
              const SizedBox(width: 8),
              _circleBtn(Icons.add_rounded, () {
                s.addThought(_textA.text);
                _textA.clear();
              }, isDark, primary: true),
            ],
          ),
          const SizedBox(height: 10),
          ...List.generate(list.length.clamp(0, 5), (i) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                Expanded(child: Text('• ${list[i]}', style: TextStyle(fontSize: 12.5, color: isDark ? Colors.white : AppColors.textPrimary))),
                IconButton(
                  onPressed: () => s.deleteThought(i),
                  icon: const Icon(Icons.close_rounded, size: 16, color: AppColors.dangerText),
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
          )),
        ],
      );
    }
    if (id == 'saved_links') {
      final links = s.savedLinks;
      return Column(
        children: [
          Row(
            children: [
              Expanded(child: _inputField(_textA, 'Title', isDark)),
              const SizedBox(width: 6),
              Expanded(child: _inputField(_textB, 'https://...', isDark)),
              const SizedBox(width: 6),
              _circleBtn(Icons.add_rounded, () {
                s.addSavedLink(_textA.text, _textB.text);
                _textA.clear();
                _textB.clear();
              }, isDark, primary: true),
            ],
          ),
          const SizedBox(height: 8),
          ...List.generate(links.length.clamp(0, 5), (i) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                Expanded(child: Text('${links[i].title} (${links[i].url})', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: isDark ? Colors.white : AppColors.textPrimary))),
                IconButton(
                  onPressed: () => s.deleteSavedLink(i),
                  icon: const Icon(Icons.delete_outline_rounded, size: 16, color: AppColors.dangerText),
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
          )),
        ],
      );
    }

    // 10. WEATHER COLLECTION (CUSTOM CITY + LIVE REFRESH)
    if (widget.spec.collection == TileCollection.weather) {
      return Column(
        children: [
          _inlineTextEdit(
            label: 'City Override (empty = GPS / Auto)',
            currentValue: s.strVal('customCity'),
            isDark: isDark,
            onSave: (v) => s.updateUserData({'customCity': v}, refreshWeather: true),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  s.liveData.hasWeather
                      ? 'Live: ${s.liveData.city} · ${s.liveData.tempC}°C (${s.liveData.condition})'
                      : 'Fetching live Open-Meteo data...',
                  style: TextStyle(fontSize: 12, color: isDark ? Colors.white70 : AppColors.textSecondary),
                ),
              ),
              _pillBtn('Refresh', s.refreshWeatherNow, isDark, primary: true),
            ],
          ),
        ],
      );
    }

    // 11. PHOTO FRAME / POLAROID / WALLPAPER COLLAGE
    if (id == 'photo_frame' || id == 'polaroid' || id == 'wallpaper_collage' || id == 'studio_moodboard') {
      final photos = s.photoPaths;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${photos.length} photo(s) selected for frame/collage',
                  style: TextStyle(fontSize: 12.5, color: isDark ? Colors.white70 : AppColors.textSecondary),
                ),
              ),
              _pillBtn('Add Photo', () async {
                final picked = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1200, imageQuality: 85);
                if (picked != null) {
                  await s.addPhotoToGalleryList(picked.path);
                  widget.onPhotoPickedForSingle?.call(picked.path);
                }
              }, isDark, primary: true),
            ],
          ),
          if (photos.isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 58,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: photos.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(File(photos[i]), width: 58, height: 58, fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(width: 58, height: 58, color: Colors.grey)),
                    ),
                    Positioned(
                      right: 2,
                      top: 2,
                      child: GestureDetector(
                        onTap: () => s.removePhotoFromGalleryList(i),
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                          child: const Icon(Icons.close, size: 12, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      );
    }

    // 12. NUMERIC & LOGGING CONTROLS FOR EVERY REMAINING WIDGET
    return _buildMetricControls(id, s, isDark);
  }

  Widget _buildMetricControls(String id, AppState s, bool isDark) {
    switch (id) {
      case 'step_counter':
      case 'activity_rings':
      case 'active_kcal':
        return Column(
          children: [
            _stepperRow('Daily Step Goal', '${s.intVal('stepGoal', 10000)}', isDark,
                () => s.updateUserData({'stepGoal': (s.intVal('stepGoal', 10000) - 1000).clamp(1000, 50000)}),
                () => s.updateUserData({'stepGoal': (s.intVal('stepGoal', 10000) + 1000).clamp(1000, 50000)})),
            if (!s.liveData.hasStepPermission) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: _pillBtn('Grant Physical Activity Permission', s.requestLivePermissions, isDark, primary: true),
              ),
            ],
          ],
        );
      case 'hydration':
        return Column(
          children: [
            _stepperRow('Water Logged', '${s.waterLiters.toStringAsFixed(1)} L', isDark,
                () => s.adjustWater(-0.2), () => s.adjustWater(0.2)),
            const SizedBox(height: 8),
            _stepperRow('Daily Goal', '${s.dblVal('waterGoalLiters', 2.5).toStringAsFixed(1)} L', isDark,
                () => s.updateUserData({'waterGoalLiters': (s.dblVal('waterGoalLiters', 2.5) - 0.5).clamp(1.0, 6.0)}),
                () => s.updateUserData({'waterGoalLiters': (s.dblVal('waterGoalLiters', 2.5) + 0.5).clamp(1.0, 6.0)})),
          ],
        );
      case 'caffeine':
        return _stepperRow('Caffeine Intake', '${s.intVal('caffeineMg', 60)} mg', isDark,
            () => s.updateUserData({'caffeineMg': (s.intVal('caffeineMg', 60) - 30).clamp(0, 1000)}),
            () => s.updateUserData({'caffeineMg': s.intVal('caffeineMg', 60) + 60}));
      case 'macro_pulse':
        return _stepperRow('Protein Today', '${s.intVal('proteinGrams', 75)}g / ${s.intVal('proteinGoal', 130)}g', isDark,
            () => s.updateUserData({'proteinGrams': (s.intVal('proteinGrams', 75) - 10).clamp(0, 400)}),
            () => s.updateUserData({'proteinGrams': s.intVal('proteinGrams', 75) + 10}));
      case 'vitamins':
        return _stepperRow('Vitamins Taken', '${s.intVal('vitaminsTaken', 1)} / ${s.intVal('vitaminsTotal', 2)}', isDark,
            () => s.updateUserData({'vitaminsTaken': (s.intVal('vitaminsTaken', 1) - 1).clamp(0, 10)}),
            () => s.updateUserData({'vitaminsTaken': (s.intVal('vitaminsTaken', 1) + 1).clamp(0, s.intVal('vitaminsTotal', 2))}));
      case 'stand_hours':
        return _stepperRow('Stand Hours', '${s.intVal('standHours', 6)} / 12', isDark,
            () => s.updateUserData({'standHours': (s.intVal('standHours', 6) - 1).clamp(0, 24)}),
            () => s.updateUserData({'standHours': (s.intVal('standHours', 6) + 1).clamp(0, 24)}));
      case 'sleep_recovery':
        return _stepperRow('Sleep Logged', '${s.dblVal('sleepHours', 7.5).toStringAsFixed(1)} h', isDark,
            () => s.updateUserData({'sleepHours': (s.dblVal('sleepHours', 7.5) - 0.5).clamp(1.0, 14.0)}),
            () => s.updateUserData({'sleepHours': (s.dblVal('sleepHours', 7.5) + 0.5).clamp(1.0, 14.0)}));
      case 'resting_pulse':
        return _stepperRow('Resting Pulse', '${s.intVal('restingPulse', 64)} bpm', isDark,
            () => s.updateUserData({'restingPulse': (s.intVal('restingPulse', 64) - 1).clamp(35, 160)}),
            () => s.updateUserData({'restingPulse': (s.intVal('restingPulse', 64) + 1).clamp(35, 160)}));
      case 'breathwork':
        return _stepperRow('Breathwork Minutes', '${s.intVal('breathMin', 5)} min', isDark,
            () => s.updateUserData({'breathMin': (s.intVal('breathMin', 5) - 1).clamp(0, 120)}),
            () => s.updateUserData({'breathMin': s.intVal('breathMin', 5) + 2}));
      case 'weekly_run_log':
        return _stepperRow('Weekly Run', '${s.dblVal('weeklyRunKm', 12.4).toStringAsFixed(1)} km', isDark,
            () => s.updateUserData({'weeklyRunKm': (s.dblVal('weeklyRunKm', 12.4) - 1.0).clamp(0.0, 300.0)}),
            () => s.updateUserData({'weeklyRunKm': s.dblVal('weeklyRunKm', 12.4) + 1.0}));
      case 'morning_cycling':
        return _stepperRow('Cycling Distance', '${s.dblVal('cyclingKm', 10.5).toStringAsFixed(1)} km', isDark,
            () => s.updateUserData({'cyclingKm': (s.dblVal('cyclingKm', 10.5) - 1.0).clamp(0.0, 500.0)}),
            () => s.updateUserData({'cyclingKm': s.dblVal('cyclingKm', 10.5) + 2.0}));
      case 'blood_oxygen':
        return _stepperRow('SpO2 Reading', '${s.intVal('spo2', 99)}%', isDark,
            () => s.updateUserData({'spo2': (s.intVal('spo2', 99) - 1).clamp(80, 100)}),
            () => s.updateUserData({'spo2': (s.intVal('spo2', 99) + 1).clamp(80, 100)}));
      case 'mobility_flow':
        return _stepperRow('Mobility Streak', '${s.intVal('mobilityStreak', 7)} days', isDark,
            () => s.updateUserData({'mobilityStreak': (s.intVal('mobilityStreak', 7) - 1).clamp(0, 365)}),
            () => s.updateUserData({'mobilityStreak': s.intVal('mobilityStreak', 7) + 1}));
      case 'strength_split':
        return Column(
          children: [
            _stepperRow('Push (min)', '${s.intVal('pushMin', 45)}m', isDark,
                () => s.updateUserData({'pushMin': (s.intVal('pushMin', 45) - 5).clamp(5, 180)}),
                () => s.updateUserData({'pushMin': s.intVal('pushMin', 45) + 5})),
            const SizedBox(height: 6),
            _stepperRow('Pull (min)', '${s.intVal('pullMin', 45)}m', isDark,
                () => s.updateUserData({'pullMin': (s.intVal('pullMin', 45) - 5).clamp(5, 180)}),
                () => s.updateUserData({'pullMin': s.intVal('pullMin', 45) + 5})),
          ],
        );
      case 'vo2_max':
        return _stepperRow('VO2 Max', '${s.intVal('vo2Max', 46)}', isDark,
            () => s.updateUserData({'vo2Max': (s.intVal('vo2Max', 46) - 1).clamp(20, 90)}),
            () => s.updateUserData({'vo2Max': (s.intVal('vo2Max', 46) + 1).clamp(20, 90)}));
      case 'fasting_window':
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              s.fastingRunning ? 'Elapsed: ${s.fastingElapsedMin ~/ 60}h ${s.fastingElapsedMin % 60}m' : 'Timer stopped',
              style: TextStyle(fontWeight: FontWeight.w700, color: isDark ? Colors.white : AppColors.textPrimary),
            ),
            _pillBtn(s.fastingRunning ? 'End Fast' : 'Start Fast', s.toggleFasting, isDark, primary: true),
          ],
        );
      case 'tempo_pace':
        return _inlineTextEdit(
          label: '5K Pace (mm:ss)',
          currentValue: s.strVal('tempoPace', '4:45'),
          isDark: isDark,
          onSave: (v) => s.updateUserData({'tempoPace': v}),
        );
      case 'deep_work':
        return _stepperRow('Deep Work Today', '${s.intVal('deepWorkMin', 90)} min', isDark,
            () => s.updateUserData({'deepWorkMin': (s.intVal('deepWorkMin', 90) - 15).clamp(0, 720)}),
            () => s.updateUserData({'deepWorkMin': s.intVal('deepWorkMin', 90) + 15}));
      case 'book_progress':
        return Column(
          children: [
            _inlineTextEdit(
              label: 'Book Title',
              currentValue: s.strVal('bookTitle', 'Atomic Habits'),
              isDark: isDark,
              onSave: (v) => s.updateUserData({'bookTitle': v}),
            ),
            const SizedBox(height: 8),
            _stepperRow('Current Page', '${s.intVal('bookPage', 120)} / ${s.intVal('bookTotalPages', 320)}', isDark,
                () => s.updateUserData({'bookPage': (s.intVal('bookPage', 120) - 5).clamp(0, 2000)}),
                () => s.updateUserData({'bookPage': (s.intVal('bookPage', 120) + 5).clamp(0, s.intVal('bookTotalPages', 320))})),
          ],
        );
      case 'unread_mail':
        return _stepperRow('Unread Count', '${s.intVal('unreadCount', 0)}', isDark,
            () => s.updateUserData({'unreadCount': (s.intVal('unreadCount', 0) - 1).clamp(0, 999)}),
            () => s.updateUserData({'unreadCount': s.intVal('unreadCount', 0) + 1}));
      case 'code_commit_pulse':
        return _stepperRow('Commits This Week', '${s.intVal('commitsThisWeek', 12)}', isDark,
            () => s.updateUserData({'commitsThisWeek': (s.intVal('commitsThisWeek', 12) - 1).clamp(0, 500)}),
            () => s.updateUserData({'commitsThisWeek': s.intVal('commitsThisWeek', 12) + 1}));
      case 'sprint_board':
        return Column(
          children: [
            _stepperRow('To Do', '${s.intVal('kanbanTodo', 3)}', isDark,
                () => s.updateUserData({'kanbanTodo': (s.intVal('kanbanTodo', 3) - 1).clamp(0, 99)}),
                () => s.updateUserData({'kanbanTodo': s.intVal('kanbanTodo', 3) + 1})),
            const SizedBox(height: 6),
            _stepperRow('Doing', '${s.intVal('kanbanDoing', 1)}', isDark,
                () => s.updateUserData({'kanbanDoing': (s.intVal('kanbanDoing', 1) - 1).clamp(0, 99)}),
                () => s.updateUserData({'kanbanDoing': s.intVal('kanbanDoing', 1) + 1})),
            const SizedBox(height: 6),
            _stepperRow('Done', '${s.intVal('kanbanDone', 5)}', isDark,
                () => s.updateUserData({'kanbanDone': (s.intVal('kanbanDone', 5) - 1).clamp(0, 99)}),
                () => s.updateUserData({'kanbanDone': s.intVal('kanbanDone', 5) + 1})),
          ],
        );
      case 'sprints_today':
        return _stepperRow('Sprints Completed', '${s.intVal('sprintsToday', 2)}', isDark,
            () => s.updateUserData({'sprintsToday': (s.intVal('sprintsToday', 2) - 1).clamp(0, 50)}),
            () => s.updateUserData({'sprintsToday': s.intVal('sprintsToday', 2) + 1}));
      case 'weekly_spend':
        return Column(
          children: [
            _stepperRow('Spent (\$)', '\$${s.dblVal('weeklySpend', 85).round()}', isDark,
                () => s.updateUserData({'weeklySpend': (s.dblVal('weeklySpend', 85) - 10).clamp(0.0, 99999.0)}),
                () => s.updateUserData({'weeklySpend': s.dblVal('weeklySpend', 85) + 10})),
            const SizedBox(height: 6),
            _stepperRow('Budget (\$)', '\$${s.dblVal('weeklyBudget', 250).round()}', isDark,
                () => s.updateUserData({'weeklyBudget': (s.dblVal('weeklyBudget', 250) - 25).clamp(25.0, 99999.0)}),
                () => s.updateUserData({'weeklyBudget': s.dblVal('weeklyBudget', 250) + 25})),
          ],
        );
      case 'fm_tuner':
        return _stepperRow('FM Frequency', '${s.dblVal('fmFreq', 98.5).toStringAsFixed(1)} MHz', isDark,
            () => s.updateUserData({'fmFreq': (((s.dblVal('fmFreq', 98.5) - 0.2) * 10).round() / 10.0).clamp(87.5, 108.0)}),
            () => s.updateUserData({'fmFreq': (((s.dblVal('fmFreq', 98.5) + 0.2) * 10).round() / 10.0).clamp(87.5, 108.0)}));
      case 'analog_roll':
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Exposures Left: ${s.intVal('analogRollLeft', 24)}/${s.intVal('analogRollTotal', 36)}',
                style: TextStyle(fontWeight: FontWeight.w700, color: isDark ? Colors.white : AppColors.textPrimary)),
            _pillBtn('Open Camera', s.openCameraApp, isDark, primary: true),
          ],
        );
      case 'voice_memo':
        return _stepperRow('Saved Voice Memos', '${s.intVal('voiceMemosCount', 0)}', isDark,
            () => s.updateUserData({'voiceMemosCount': (s.intVal('voiceMemosCount', 0) - 1).clamp(0, 999)}),
            () => s.updateUserData({'voiceMemosCount': s.intVal('voiceMemosCount', 0) + 1}));
      default:
        return Text(
          'Synced automatically with your phone\'s real-time clock, battery (${s.batteryLevel}%), storage (${s.liveData.storagePct}%), and sensors.',
          style: TextStyle(
            fontSize: 12.5,
            height: 1.4,
            color: isDark ? Colors.white70 : AppColors.textSecondary,
          ),
        );
    }
  }

  Widget _stepperRow(
    String label,
    String value,
    bool isDark,
    VoidCallback onMinus,
    VoidCallback onPlus,
  ) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
        _circleBtn(Icons.remove_rounded, onMinus, isDark),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            value,
            style: AppTheme.mono(
              size: 13.5,
              color: isDark ? AppColors.citrus : AppColors.slate,
            ),
          ),
        ),
        _circleBtn(Icons.add_rounded, onPlus, isDark, primary: true),
      ],
    );
  }

  Widget _inlineTextEdit({
    required String label,
    required String currentValue,
    required bool isDark,
    required ValueChanged<String> onSave,
  }) {
    final ctrl = TextEditingController(text: currentValue);
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: ctrl,
            style: TextStyle(fontSize: 13, color: isDark ? Colors.white : AppColors.textPrimary),
            decoration: InputDecoration(
              labelText: label,
              isDense: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onSubmitted: onSave,
          ),
        ),
        const SizedBox(width: 8),
        _pillBtn('Save', () => onSave(ctrl.text), isDark, primary: true),
      ],
    );
  }

  Widget _inputField(TextEditingController ctrl, String hint, bool isDark) {
    return TextField(
      controller: ctrl,
      style: TextStyle(fontSize: 13, color: isDark ? Colors.white : AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  Widget _circleBtn(IconData icon, VoidCallback onTap, bool isDark, {bool primary = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: primary ? AppColors.citrus : (isDark ? AppColors.slateSurface : AppColors.mist),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 19,
          color: primary ? AppColors.slate : (isDark ? Colors.white : AppColors.slate),
        ),
      ),
    );
  }

  Widget _pillBtn(String text, VoidCallback onTap, bool isDark, {bool primary = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: primary ? AppColors.citrus : (isDark ? AppColors.slateSurface : AppColors.mist),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: primary ? AppColors.slate : (isDark ? Colors.white : AppColors.textPrimary),
          ),
        ),
      ),
    );
  }
}
