import 'dart:io';

import 'package:ognyx_glucose_core/ognyx_glucose_core.dart';

void main() {
  // Synthetic readings only. Choose source-specific limits for your own stream.
  final start = DateTime.utc(2030, 4, 1, 8);
  final readings = GlucoseSeries([
    for (final (minutes, value) in [
      (0, 3.5),
      (2, 6.0),
      (7, 11.0),
      (20, 8.0),
      (25, 7.0)
    ])
      GlucoseReading(
          atUtc: start.add(Duration(minutes: minutes)), mmolL: value),
  ]);
  final range = GlucoseRange(lower: 3.9, upper: 10);
  final end = start.add(const Duration(minutes: 25));
  const maxGap = Duration(minutes: 5);

  final stats = readings.summarize(range)!;
  final time =
      readings.timeInRange(range, startUtc: start, endUtc: end, maxGap: maxGap);
  final profile =
      readings.dailyProfile(binMinutes: 60, offsetAt: (_) => Duration.zero);
  final trend = readings.observedTrend(
      asOfUtc: end, maxAge: const Duration(minutes: 5), maxGap: maxGap);

  stdout.writeln('Synthetic example · mmol/L');
  stdout.writeln(
      'Samples in range: ${stats.percentages.inRange.toStringAsFixed(1)}%');
  stdout.writeln('Covered time in range: ${time.inRange.inMinutes} of '
      '${time.covered.inMinutes} min · missing: ${time.missing.inMinutes} min');
  stdout.writeln('08:00 UTC median: ${profile[8].percentiles?.p50}');
  stdout.writeln('Observed change: ${trend?.mmolLPerMinute} mmol/L/min');
}
