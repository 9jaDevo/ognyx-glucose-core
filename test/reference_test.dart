import 'dart:io';
import 'dart:math' as math;

import 'package:ognyx_glucose_core/ognyx_glucose_core.dart';

// The reference works on whole-minute slots. The library works on intervals.
final _epoch = DateTime.utc(2030, 5, 10);
final _limits = GlucoseRange(lower: 4, upper: 8);
DateTime _time(int minute) => _epoch.add(Duration(minutes: minute));
GlucoseReading _reading(int t, double x) =>
    GlucoseReading(atUtc: _time(t), mmolL: x);

void _check(bool ok, String label) {
  if (!ok) throw StateError(label);
}

void _equal(double actual, double expected, String label) {
  _check(actual.isFinite && (actual - expected).abs() < 1e-9, label);
}

void _referenceMinutes(Map<int, double> values, GlucoseSeries series, int start,
    int end, int gap) {
  final result = series.timeInRange(_limits,
      startUtc: _time(start),
      endUtc: _time(end),
      maxGap: Duration(minutes: gap));
  var low = 0;
  var high = 0;
  var normal = 0;
  for (var minute = start; minute < end; minute++) {
    final earlier = values.keys.where((i) => i <= minute);
    final later = values.keys.where((i) => i > minute);
    if (earlier.isEmpty || later.isEmpty) continue;
    final left = earlier.reduce(math.max);
    final right = later.reduce(math.min);
    if (right - left > gap) continue;

    switch (values[left]!) {
      case < 4:
        low++;
      case > 8:
        high++;
      default:
        normal++;
    }
  }
  final known = normal + low + high;
  _check(result.below == Duration(minutes: low), 'below');
  _check(result.inRange == Duration(minutes: normal), 'in range');
  _check(result.above == Duration(minutes: high), 'above');
  _check(result.missing == Duration(minutes: end - start - known), 'missing');
  _equal(result.coveragePercent, 100 * known / (end - start), 'coverage');
  if (known == 0) {
    _check(result.percentages == null, 'empty denominator');
  } else {
    final p = result.percentages!;
    _equal(p.inRange, 100 * normal / known, 'TIR');
    _equal(p.above, 100 * high / known, 'TAR');
    _equal(p.below, 100 * low / known, 'TBR');
  }
}

void _twoPassStats(List<double> values, GlucoseSeries series) {
  final s = series.summarize(_limits);
  if (values.isEmpty) {
    _check(s == null, 'empty summary');
    return;
  }
  final mean = values.reduce((a, b) => a + b) / values.length;
  var squares = 0.0;
  for (final x in values) {
    squares += (x - mean) * (x - mean);
  }
  final sd = math.sqrt(squares / values.length);
  _equal(s!.meanMmolL, mean, 'mean');
  _equal(s.populationSdMmolL, sd, 'population SD');
  _equal(s.cvPercent, 100 * sd / mean, 'CV');
  _equal(
      s.percentages.inRange,
      100 * values.where((v) => v >= 4 && v <= 8).length / values.length,
      'sample percentage');
}

void _checkProfile() {
  // Daily medians are 3, 5, 6, 9 and 13. Days have unequal sample counts.
  final data = GlucoseSeries([
    _reading(0, 3),
    _reading(1440, 2),
    _reading(1441, 8),
    _reading(2880, 12),
    _reading(2881, 6),
    _reading(2882, 4),
    _reading(4320, 9),
    _reading(5760, 13),
  ].reversed);
  final result =
      data.dailyProfile(binMinutes: 10, offsetAt: (_) => Duration.zero);
  final p = result.first.percentiles!;
  _equal(p.p05, 3.4, 'p05');
  _equal(p.p25, 5, 'p25');
  _equal(p.p50, 6, 'p50');
  _equal(p.p75, 9, 'p75');
  _equal(p.p95, 12.2, 'p95');
  _check(result.first.days == 5 && result.first.samples == 8, 'day weights');
  _check(result.skip(1).every((b) => b.percentiles == null), 'profile gaps');
}

void _checkTrend(Map<int, double> values, GlucoseSeries series) {
  for (var t = -1; t <= 16; t++) {
    final trend = series.observedTrend(
        asOfUtc: _time(t),
        maxAge: const Duration(minutes: 2),
        maxGap: const Duration(minutes: 4));
    final past = values.keys.where((i) => i <= t).toList()
      ..sort((a, b) => b.compareTo(a));
    if (past.length < 2 || t - past[0] > 2 || past[0] - past[1] > 4) {
      _check(trend == null, 'unavailable trend');
      continue;
    }
    final change = values[past[0]]! - values[past[1]]!;
    _equal(trend!.mmolLPerMinute, change / (past[0] - past[1]), 'rate');
    _check(
        trend.latest.atUtc == _time(past[0]) &&
            trend.previous.atUtc == _time(past[1]),
        'source times');
  }
}

void main() {
  const minutes = [0, 1, 4, 8, 13];
  const options = [null, 3.0, 5.5, 11.0];
  var windows = 0;
  for (var code = 0; code < 1024; code++) {
    final values = <int, double>{};
    var digits = code;
    for (final minute in minutes) {
      final value = options[digits % 4];
      if (value != null) values[minute] = value;
      digits ~/= 4;
    }
    final input = values.entries.map((e) => _reading(e.key, e.value)).toList();
    final series = GlucoseSeries([...input.reversed, ...input]);
    try {
      _twoPassStats(values.values.toList(), series);
      _checkTrend(values, series);
      for (final (start, end) in [(-1, 15), (1, 8), (2, 12)]) {
        for (final gap in [1, 4, 5, 13]) {
          _referenceMinutes(values, series, start, end, gap);
          windows++;
        }
      }
    } catch (_) {
      stderr.writeln('Failed synthetic case $code');
      rethrow;
    }
  }
  _checkProfile();
  _check(windows == 12288, 'incomplete reference run');
  stdout.writeln(
      'Passed 1024 series, $windows time windows, 18432 trend checks and a five-day profile');
}
