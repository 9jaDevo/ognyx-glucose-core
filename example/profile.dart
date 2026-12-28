import 'dart:io';

import 'package:ognyx_glucose_core/ognyx_glucose_core.dart';

/// Fourteen invented UTC days with one observation per hour.
List<ProfileBin> syntheticProfile() {
  const hourly = [
    6.0,
    5.8,
    5.5,
    5.4,
    5.4,
    5.6,
    5.9,
    6.4,
    7.8,
    8.1,
    7.4,
    6.5,
    6.4,
    7.6,
    8.5,
    7.4,
    6.5,
    6.2,
    6.5,
    7.4,
    8.0,
    7.2,
    6.5,
    6.2
  ];
  final series = GlucoseSeries([
    for (var day = 0; day < 14; day++)
      for (final (hour, value) in hourly.indexed)
        GlucoseReading(
          atUtc: DateTime.utc(2030, 4, day + 1, hour),
          mmolL: value + (day - 6.5) * (value - 3) / 22,
        ),
  ]);
  return series.dailyProfile(binMinutes: 60, offsetAt: (_) => Duration.zero);
}

void main() {
  stdout.writeln('UTC hour,days,P05,P25,P50,P75,P95');
  for (final bin in syntheticProfile()) {
    final p = bin.percentiles!;
    final values = [p.p05, p.p25, p.p50, p.p75, p.p95];
    stdout.writeln(
        '${bin.startMinute ~/ 60},${bin.days},${values.map((v) => v.toStringAsFixed(2)).join(",")}');
  }
}
