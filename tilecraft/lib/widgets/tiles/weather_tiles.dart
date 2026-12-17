import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'tile_chrome.dart';

Widget buildWeatherTile(TileRenderContext ctx) {
  final live = ctx.state.liveData;
  final real = ctx.useRealData && live.hasWeather;
  switch (ctx.spec.id) {
    case 'sf_weather':
      return _SfWeatherTile(ctx: ctx);
    case 'air_quality':
      final aqiVal = real && live.aqi > 0 ? '${live.aqi}' : '24';
      final aqiUnit = real
          ? (live.aqi <= 50 ? 'Good' : (live.aqi <= 100 ? 'Mod' : 'Poor'))
          : 'Good';
      return MetricSmallTile(
        ctx: ctx,
        topLeft: real ? 'AQI · LIVE' : 'AQI · 2×2',
        topIcon: Icons.air_rounded,
        value: aqiVal,
        unit: aqiUnit,
        title: 'Air Quality',
      );
    case 'uv_index':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.wb_sunny_outlined,
        value: real ? '${live.uv}' : '4',
        unit: real ? (live.uv <= 2 ? 'Low' : (live.uv <= 5 ? 'Mod' : 'High')) : 'Moderate',
        title: 'UV Index',
      );
    case 'five_day_outlook':
      return _FiveDayOutlook(ctx: ctx);
    case 'wind_compass':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.explore_rounded,
        value: '12',
        unit: 'mph',
        sublabel: 'NW Gust 16',
        title: 'Wind Compass',
      );
    case 'dew_point':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.water_drop_outlined,
        value: '62%',
        sublabel: 'Dew Point 51°',
        title: 'Dew Point',
      );
    case 'rain_radar_pulse':
      return _RainRadarPulse(ctx: ctx);
    case 'lunar_phase':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.nightlight_round,
        value: '78%',
        sublabel: 'Waxing Gibbous',
        title: 'Lunar Phase',
      );
    case 'barometer':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.speed_rounded,
        value: '1018',
        sublabel: 'hPa · Steady',
        title: 'Barometer',
      );
    case 'golden_hour':
      return _GoldenHourTile(ctx: ctx);
    case 'visibility':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.visibility_rounded,
        value: '10',
        unit: 'mi',
        sublabel: 'Clear horizon',
        title: 'Visibility',
      );
    case 'feels_like':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.thermostat_rounded,
        value: '66°',
        sublabel: 'Cool breeze',
        title: 'Feels Like',
      );
    case 'ocean_swell':
      return _OceanSwellTile(ctx: ctx);
    case 'pollen_index':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.eco_rounded,
        value: 'Low',
        sublabel: 'Tree 1.2 · Grass 0.4',
        title: 'Pollen Index',
      );
    case 'frost_risk':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.ac_unit_rounded,
        value: '0%',
        sublabel: 'Overnight low 54°',
        title: 'Frost Risk',
      );
    case 'saved_cities_weather':
      return _SavedCitiesWeather(ctx: ctx);
    case 'storm_radar':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.radar_rounded,
        value: 'Clear',
        sublabel: 'No cells 50 mi',
        title: 'Storm Radar',
      );
    case 'cloud_cover':
      return MetricSmallTile(
        ctx: ctx,
        topIcon: Icons.cloud_outlined,
        value: '14%',
        sublabel: 'Light cirrus',
        title: 'Cloud Cover',
      );
    case 'dry_bike_ride':
      return _BannerWeatherTile(
        ctx: ctx,
        tag: 'COMMUTE',
        title: 'Dry Bike Ride Home',
        subtitle: '17:30 · Light tailwind 6 mph',
        icon: Icons.pedal_bike_rounded,
      );
    case 'stargazing_tonight':
      return _BannerWeatherTile(
        ctx: ctx,
        tag: 'NIGHT SKY',
        title: 'Clear Stargazing Tonight',
        subtitle: 'Peak visibility 21:00–00:30',
        icon: Icons.auto_awesome_rounded,
      );
    default:
      return _SfWeatherTile(ctx: ctx);
  }
}

class _SfWeatherTile extends StatelessWidget {
  final TileRenderContext ctx;
  const _SfWeatherTile({required this.ctx});

  @override
  Widget build(BuildContext context) {
    final hours = [
      ('10A', Icons.wb_sunny_rounded, '66°'),
      ('12P', Icons.wb_sunny_rounded, '70°'),
      ('2P', Icons.wb_cloudy_rounded, '69°'),
      ('4P', Icons.air_rounded, '64°'),
    ];

    final live = ctx.state.liveData;
    final real = ctx.useRealData && live.hasWeather;
    final cityName = real ? live.city : 'San Francisco';
    final tempText = real ? '${live.tempC}°' : '68°';
    final condText = real
        ? '${live.condition} · H:${live.highC}° L:${live.lowC}°'
        : 'Clear Sky · H:71° L:54°';

    if (ctx.isCompact) {
      return MetricSmallTile(
        ctx: ctx,
        topLeft: cityName.toUpperCase(),
        topIcon: Icons.wb_sunny_rounded,
        value: tempText,
        sublabel: condText,
        title: 'Weather & Sky',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cityName,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: ctx.fg),
                  ),
                  Text(
                    condText,
                    style: TextStyle(fontSize: 11, color: ctx.subFg, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            Text(
              tempText,
              style: AppTheme.mono(size: 32, color: ctx.accent, weight: FontWeight.w800),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: hours.map((h) {
            return Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: ctx.innerBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(h.$1, style: TextStyle(fontSize: 9.5, color: ctx.subFg, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Icon(h.$2, size: 15, color: ctx.accent),
                    const SizedBox(height: 4),
                    Text(h.$3, style: AppTheme.mono(size: 11.5, color: ctx.fg)),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _FiveDayOutlook extends StatelessWidget {
  final TileRenderContext ctx;
  const _FiveDayOutlook({required this.ctx});

  @override
  Widget build(BuildContext context) {
    final days = [
      ('Today', Icons.wb_sunny_rounded, 0.3, 0.85, '54° / 71°'),
      ('Thu', Icons.wb_cloudy_rounded, 0.25, 0.72, '52° / 68°'),
      ('Fri', Icons.cloud_rounded, 0.2, 0.65, '49° / 65°'),
      ('Sat', Icons.wb_sunny_rounded, 0.35, 0.88, '55° / 73°'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TileTopMeta(
          left: '5-DAY SKY OUTLOOK',
          color: ctx.subFg,
          right: TilePill(text: '68° Clear', bg: AppColors.citrus, fg: AppColors.slate),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: days.map((d) {
              return Row(
                children: [
                  SizedBox(
                    width: 44,
                    child: Text(d.$1, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: ctx.fg)),
                  ),
                  Icon(d.$2, size: 15, color: ctx.accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: ctx.innerBg,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: d.$4,
                        child: Container(
                          decoration: BoxDecoration(
                            color: d.$1 == 'Today' ? AppColors.citrus : AppColors.slate,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(d.$5, style: AppTheme.mono(size: 10.5, color: ctx.subFg)),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _RainRadarPulse extends StatelessWidget {
  final TileRenderContext ctx;
  const _RainRadarPulse({required this.ctx});

  @override
  Widget build(BuildContext context) {
    final tick = ctx.state.now.second % 6;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TileTopMeta(
          left: 'RAIN RADAR PULSE',
          color: ctx.subFg,
          right: Text('Next 6 Hours', style: TextStyle(fontSize: 10.5, color: ctx.subFg, fontWeight: FontWeight.w600)),
        ),
        AnimatedMiniBars(
          values: const [0.25, 0.45, 0.72, 0.92, 0.58, 0.3],
          activeColor: AppColors.citrus,
          mutedColor: ctx.theme.isDark ? Colors.white24 : AppColors.slate,
          maxHeight: 38,
          activeIndex: tick,
        ),
      ],
    );
  }
}

class _GoldenHourTile extends StatelessWidget {
  final TileRenderContext ctx;
  const _GoldenHourTile({required this.ctx});

  @override
  Widget build(BuildContext context) {
    if (ctx.isCompact) {
      return MetricSmallTile(
        ctx: ctx,
        topLeft: 'SUNSET',
        topIcon: Icons.wb_twilight_rounded,
        value: '16:52',
        title: 'Golden Hour',
      );
    }
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('GOLDEN HOUR', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: ctx.subFg)),
              const SizedBox(height: 3),
              Text('Soft Evening Light', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: ctx.fg)),
              Text('Blue hour follows at 17:44', style: TextStyle(fontSize: 11, color: ctx.subFg)),
            ],
          ),
        ),
        Text('16:52', style: AppTheme.mono(size: 24, color: ctx.fg)),
      ],
    );
  }
}

class _OceanSwellTile extends StatelessWidget {
  final TileRenderContext ctx;
  const _OceanSwellTile({required this.ctx});

  @override
  Widget build(BuildContext context) {
    final phase = ctx.state.now.second * 0.4;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TileTopMeta(left: 'COASTAL · OCEAN SWELL', color: ctx.subFg),
        Text('High tide 14:20 · 4.8 ft', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: ctx.fg)),
        SizedBox(
          height: 28,
          width: double.infinity,
          child: CustomPaint(
            painter: WaveSparkPainter(phase: phase, color: ctx.accent),
          ),
        ),
      ],
    );
  }
}

class _SavedCitiesWeather extends StatelessWidget {
  final TileRenderContext ctx;
  const _SavedCitiesWeather({required this.ctx});

  @override
  Widget build(BuildContext context) {
    final cities = [
      ('Tokyo', 'Clear', '58°', Icons.wb_sunny_rounded),
      ('London', 'Mist', '49°', Icons.cloud_rounded),
      ('Rajkot', 'Warm', '82°', Icons.wb_sunny_rounded),
      ('New York', 'Breeze', '54°', Icons.air_rounded),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TileTopMeta(left: 'SAVED CITIES WEATHER', color: ctx.subFg),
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
                          child: Builder(builder: (_) {
                            final c = cities[r * 2 + col];
                            return Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(color: ctx.innerBg, borderRadius: BorderRadius.circular(14)),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(c.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: ctx.fg)),
                                        Text(c.$2, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, color: ctx.subFg)),
                                      ],
                                    ),
                                  ),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(c.$3, style: AppTheme.mono(size: 18, color: ctx.fg)),
                                  ),
                                ],
                              ),
                            );
                          }),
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

class _BannerWeatherTile extends StatelessWidget {
  final TileRenderContext ctx;
  final String tag;
  final String title;
  final String subtitle;
  final IconData icon;

  const _BannerWeatherTile({
    required this.ctx,
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(tag, style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: ctx.accent)),
              const SizedBox(height: 3),
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: ctx.fg)),
              Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: ctx.subFg)),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: ctx.innerBg, borderRadius: BorderRadius.circular(14)),
          child: Icon(icon, color: ctx.accent, size: 20),
        ),
      ],
    );
  }
}
