import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../models/widget_tile.dart';
import '../../theme/app_theme.dart';
import 'tile_chrome.dart';

Widget buildMediaTile(TileRenderContext ctx) {
  final s = ctx.state;
  final real = ctx.useRealData;
  final live = s.liveData;

  switch (ctx.spec.id) {
    case 'now_playing':
      return _NowPlayingTile(ctx: ctx);
    case 'photo_frame':
      return _PhotoFrameTile(ctx: ctx, title: 'Photo Frame');
    case 'podcast_player':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.podcasts_rounded,
        value: real ? live.mediaTitle.split(' ').first : 'Ep. 412',
        sublabel: real ? live.mediaArtist : 'Studio Talks',
        title: 'Podcasts',
        onInnerTap: real ? s.mediaPlayPause : null,
      );
    case 'wallpaper_collage':
      return _WallpaperCollageTile(ctx: ctx);
    case 'rainforest_sound':
      return MetricSmallTile(
        ctx: ctx,
        topLeft: real && live.isAudioActive ? 'PLAYING' : 'AMBIENT',
        topIcon: Icons.forest_rounded,
        value: real && live.isAudioActive ? 'On' : 'Rain',
        sublabel: 'Tap play/pause',
        title: 'Rainforest',
        onInnerTap: s.mediaPlayPause,
      );
    case 'polaroid':
      return _PolaroidTile(ctx: ctx);
    case 'audio_equalizer':
      return _AudioEqualizerTile(ctx: ctx);
    case 'fm_tuner':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.radio_rounded,
        value: real ? s.dblVal('fmFreq', 98.5).toStringAsFixed(1) : '98.5',
        unit: 'FM',
        sublabel: 'Preset station',
        title: 'FM Tuner',
      );
    case 'curated_drops':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.album_rounded,
        value: real ? '${live.mediaVol}%' : '12',
        sublabel: real ? live.mediaTitle : 'Fresh albums',
        title: 'Curated Drops',
      );
    case 'sunday_mixtape':
      return _MixtapeTile(ctx: ctx);
    case 'solaris_ep':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.music_note_rounded,
        value: real ? (live.isAudioActive ? 'LIVE' : 'IDLE') : '01:18',
        sublabel: real ? live.mediaArtist : 'Khruangbin',
        title: real ? live.mediaTitle : 'Solaris EP',
        onInnerTap: real ? s.mediaPlayPause : null,
      );
    case 'earbuds_battery':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.headphones_rounded,
        value: '${real ? s.batteryLevel : 92}%',
        sublabel: real ? 'Device battery' : 'L 94% · R 90%',
        title: 'Earbuds',
      );
    case 'analog_roll':
      return Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('CAMERA', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: ctx.subFg)),
                const SizedBox(height: 2),
                Text('35mm Analog Roll', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: ctx.fg)),
                Text(
                  '${real ? s.intVal('analogRollLeft', 24) : 24} of ${real ? s.intVal('analogRollTotal', 36) : 36} exposures left',
                  style: TextStyle(fontSize: 11, color: ctx.subFg),
                ),
              ],
            ),
          ),
          Icon(Icons.camera_alt_outlined, size: 26, color: ctx.fg),
        ],
      );
    case 'id_track':
      return MetricSmallTile(
        ctx: ctx,
        topLeft: 'NOW PLAYING',
        topIcon: Icons.graphic_eq_rounded,
        value: real ? (live.isAudioActive ? 'ON' : 'ID') : 'ID',
        sublabel: real ? live.mediaTitle : 'Tap to identify',
        title: 'ID Track',
      );
    case 'voice_memo':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.mic_rounded,
        value: real ? '${s.intVal('voiceMemosCount', 0)}' : '00:00',
        sublabel: real ? 'Saved memos' : 'Quick record',
        title: 'Voice Memo',
      );
    case 'studio_moodboard':
      return _MoodboardTile(ctx: ctx);
    case 'media_vol':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.volume_up_rounded,
        value: '${real ? live.mediaVol : 65}%',
        sublabel: 'System output',
        title: 'Media Vol',
      );
    case 'up_next':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.queue_music_rounded,
        value: real ? 'Next' : '14',
        sublabel: real ? 'Tap to skip track' : 'Tracks queued',
        title: 'Up Next',
        onInnerTap: real ? s.mediaNext : null,
      );
    case 'audiobook_chapter':
      return Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('AUDIOBOOK', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: ctx.subFg)),
                const SizedBox(height: 2),
                Text(real ? live.mediaTitle : 'Chapter 08 · Deep Craft', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: ctx.fg)),
                Text(real ? live.mediaArtist : '24m remaining · 1.2× speed', style: TextStyle(fontSize: 11, color: ctx.subFg)),
              ],
            ),
          ),
          Icon(Icons.menu_book_rounded, size: 24, color: ctx.fg),
        ],
      );
    case 'live_lyrics':
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TileTopMeta(left: 'LIVE MEDIA · SYNCED', color: ctx.subFg),
          Text(
            real ? live.mediaTitle : '"Golden light across the morning floor..."',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: ctx.fg),
          ),
          Text(real ? live.mediaArtist : 'Synced · 01:42', style: AppTheme.mono(size: 10.5, color: ctx.subFg)),
        ],
      );
    default:
      return _NowPlayingTile(ctx: ctx);
  }
}

class _NowPlayingTile extends StatelessWidget {
  final TileRenderContext ctx;
  const _NowPlayingTile({required this.ctx});

  @override
  Widget build(BuildContext context) {
    final s = ctx.state;
    final real = ctx.useRealData;
    final live = s.liveData;
    final title = real ? live.mediaTitle : 'Morning Haze';
    final artist = real ? live.mediaArtist : 'Khruangbin';
    final playing = real ? live.isAudioActive : true;

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF475569), Color(0xFF1E293B)]),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.album_rounded, color: AppColors.citrus, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: ctx.fg)),
                  Text('$artist · ${ctx.size.compactLabel}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: ctx.subFg)),
                ],
              ),
            ),
            if (real && !ctx.isCompact) ...[
              IconButton(
                onPressed: ctx.interactive ? s.mediaPrev : null,
                icon: Icon(Icons.skip_previous_rounded, color: ctx.fg, size: 20),
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.symmetric(horizontal: 4),
              ),
            ],
            GestureDetector(
              onTap: ctx.interactive ? s.mediaPlayPause : null,
              child: Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(color: AppColors.citrus, shape: BoxShape.circle),
                child: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded, color: AppColors.slate, size: 21),
              ),
            ),
            if (real && !ctx.isCompact) ...[
              IconButton(
                onPressed: ctx.interactive ? s.mediaNext : null,
                icon: Icon(Icons.skip_next_rounded, color: ctx.fg, size: 20),
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.symmetric(horizontal: 4),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: real ? (live.mediaVol / 100.0).clamp(0.05, 1.0) : 0.42,
            minHeight: 5,
            backgroundColor: ctx.innerBg,
            color: AppColors.citrus,
          ),
        ),
      ],
    );
  }
}

class _PhotoFrameTile extends StatelessWidget {
  final TileRenderContext ctx;
  final String title;
  const _PhotoFrameTile({required this.ctx, required this.title});

  @override
  Widget build(BuildContext context) {
    final photos = ctx.useRealData ? ctx.state.photoPaths : const <String>[];
    final validPhoto = photos.firstWhere((p) => File(p).existsSync(), orElse: () => '');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TileTopMeta(left: ctx.size.compactLabel, color: ctx.subFg, right: Icon(Icons.photo_outlined, size: 15, color: ctx.subFg)),
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [ctx.innerBg, AppColors.citrus.withAlpha(65)]),
              borderRadius: BorderRadius.circular(14),
            ),
            clipBehavior: Clip.antiAlias,
            child: validPhoto.isNotEmpty
                ? Image.file(File(validPhoto), fit: BoxFit.cover, width: double.infinity, height: double.infinity)
                : Center(child: Icon(Icons.landscape_rounded, size: 28, color: ctx.subFg)),
          ),
        ),
        Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: ctx.fg)),
      ],
    );
  }
}

class _PolaroidTile extends StatelessWidget {
  final TileRenderContext ctx;
  const _PolaroidTile({required this.ctx});

  @override
  Widget build(BuildContext context) {
    final photos = ctx.useRealData ? ctx.state.photoPaths : const <String>[];
    final validPhoto = photos.firstWhere((p) => File(p).existsSync(), orElse: () => '');
    return Column(
      children: [
        Expanded(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFD9CDB8), Color(0xFF9E8D76)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
              borderRadius: BorderRadius.circular(14),
            ),
            clipBehavior: Clip.antiAlias,
            child: validPhoto.isNotEmpty
                ? Image.file(File(validPhoto), fit: BoxFit.cover)
                : const Center(child: Icon(Icons.local_florist_rounded, color: Colors.white70, size: 32)),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Polaroid', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: ctx.fg)),
            Text(ctx.size.compactLabel, style: TextStyle(fontSize: 10, color: ctx.subFg, fontWeight: FontWeight.w700)),
          ],
        ),
      ],
    );
  }
}

class _WallpaperCollageTile extends StatelessWidget {
  final TileRenderContext ctx;
  const _WallpaperCollageTile({required this.ctx});

  @override
  Widget build(BuildContext context) {
    final palettes = [
      const [Color(0xFF0B1524), Color(0xFF1F3659)],
      const [Color(0xFFA3F145), Color(0xFF65A30D)],
      const [Color(0xFFD6CFC4), Color(0xFFA69882)],
      const [Color(0xFF334155), Color(0xFF0F172A)],
    ];
    final photos = ctx.useRealData
        ? ctx.state.photoPaths.where((p) => File(p).existsSync()).toList()
        : const <String>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TileTopMeta(
          left: 'WALLPAPER COLLAGE',
          color: ctx.subFg,
          right: TilePill(text: photos.isNotEmpty ? '${photos.length} Photos' : 'Custom Photo', bg: AppColors.citrus, fg: AppColors.slate),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: Column(
            children: [
              for (int r = 0; r < 2; r++) ...[
                if (r > 0) const SizedBox(height: 8),
                Expanded(
                  child: Row(
                    children: [
                      for (int col = 0; col < 2; col++) ...[
                        if (col > 0) const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: palettes[r * 2 + col]),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: photos.isNotEmpty
                                ? Image.file(File(photos[(r * 2 + col) % photos.length]), fit: BoxFit.cover)
                                : Center(child: Icon(Icons.photo_library_outlined, color: Colors.white.withAlpha(170), size: 22)),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _AudioEqualizerTile extends StatelessWidget {
  final TileRenderContext ctx;
  const _AudioEqualizerTile({required this.ctx});

  @override
  Widget build(BuildContext context) {
    final sec = ctx.displayNow.second;
    final playing = ctx.useRealData ? ctx.state.liveData.isAudioActive : true;
    final bars = List.generate(7, (i) {
      if (!playing) return 0.25;
      return 0.3 + 0.65 * ((math.sin(sec * 1.4 + i * 0.9) + 1) / 2);
    });

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('AUDIO EQUALIZER', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: ctx.subFg)),
              const SizedBox(height: 3),
              Text(
                ctx.useRealData ? 'Vol ${ctx.state.liveData.mediaVol}% · ${playing ? 'Active' : 'Standby'}' : 'Studio Bass · Active',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: ctx.fg),
              ),
            ],
          ),
        ),
        SizedBox(
          width: 96,
          child: AnimatedMiniBars(values: bars, activeColor: AppColors.switchActive, mutedColor: AppColors.slate, maxHeight: 34),
        ),
      ],
    );
  }
}

class _MixtapeTile extends StatelessWidget {
  final TileRenderContext ctx;
  const _MixtapeTile({required this.ctx});

  @override
  Widget build(BuildContext context) {
    final live = ctx.state.liveData;
    final playing = ctx.useRealData ? live.isAudioActive : true;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('MIXTAPE', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: ctx.accent)),
              const SizedBox(height: 2),
              Text(ctx.useRealData ? live.mediaTitle : 'Sunday Morning Acoustics', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: ctx.fg)),
              Text(ctx.useRealData ? live.mediaArtist : '24 tracks · 1h 28m', style: TextStyle(fontSize: 11, color: ctx.subFg)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: ctx.interactive ? ctx.state.mediaPlayPause : null,
          child: Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(color: AppColors.citrus, shape: BoxShape.circle),
            child: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded, color: AppColors.slate),
          ),
        ),
      ],
    );
  }
}

class _MoodboardTile extends StatelessWidget {
  final TileRenderContext ctx;
  const _MoodboardTile({required this.ctx});

  @override
  Widget build(BuildContext context) {
    const swatches = [AppColors.slate, AppColors.citrus, Color(0xFFE2E8F0), Color(0xFF94A3B8)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TileTopMeta(left: 'STUDIO MOODBOARD', color: ctx.subFg),
        const SizedBox(height: 10),
        Expanded(
          child: Row(
            children: swatches.map((c) {
              return Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(14)),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
