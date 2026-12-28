part of '../ognyx_glucose_core.dart';

/// Percentages based on either sample counts or covered time.
typedef RangePercentages = ({double below, double inRange, double above});

final class _Buckets {
  _Buckets(this.range);
  final GlucoseRange range;
  int below = 0;
  int inRange = 0;
  int above = 0;

  void add(double value, int weight) {
    if (value < range.lower) {
      below += weight;
    } else if (value > range.upper) {
      above += weight;
    } else {
      inRange += weight;
    }
  }

  int get total => below + inRange + above;

  RangePercentages get percentages => (
        below: below / total * 100,
        inRange: inRange / total * 100,
        above: above / total * 100,
      );
}

/// Statistics that weight each distinct sample equally.
final class SampleStatistics {
  SampleStatistics._(this.count, this.meanMmolL, this.populationSdMmolL,
      this.cvPercent, this.percentages);

  /// Number of distinct observations.
  final int count;

  /// Arithmetic mean, in mmol/L.
  final double meanMmolL;

  /// Standard deviation of this population, using N as divisor.
  final double populationSdMmolL;

  /// Population SD divided by the mean, expressed as a percentage.
  final double cvPercent;

  /// Shares of samples below, within and above the inclusive interval.
  final RangePercentages percentages;
}

/// Estimated time allocation, with missing time kept separate.
final class TimeInRange {
  TimeInRange._(_Buckets buckets, this.window)
      : below = Duration(microseconds: buckets.below),
        inRange = Duration(microseconds: buckets.inRange),
        above = Duration(microseconds: buckets.above),
        percentages = buckets.total == 0 ? null : buckets.percentages;

  /// Full requested duration.
  final Duration window;

  /// Estimated duration below the lower limit.
  final Duration below;

  /// Estimated duration inside the range, including both boundaries.
  final Duration inRange;

  /// Estimated duration above the upper limit.
  final Duration above;

  /// Time accounted for by eligible intervals.
  Duration get covered => below + inRange + above;

  /// Time without eligible intervals, including gaps and uncovered edges.
  Duration get missing => window - covered;

  /// Percentage of the requested window that is covered.
  double get coveragePercent =>
      covered.inMicroseconds / window.inMicroseconds * 100;

  /// TBR, TIR and TAR as percentages of covered time, or null without coverage.
  final RangePercentages? percentages;
}

/// Descriptive statistics for a single stream.
extension GlucoseStatistics on GlucoseSeries {
  /// Summarizes the entire series, or returns null if it is empty.
  SampleStatistics? summarize(GlucoseRange range) {
    if (readings.isEmpty) return null;
    final counts = _Buckets(range);
    var mean = 0.0;
    var m2 = 0.0;
    // Welford's update avoids subtracting nearly equal sums of squares.
    for (final reading in readings) {
      final x = reading.mmolL;
      counts.add(x, 1);
      final delta = x - mean;
      mean += delta / counts.total;
      m2 += delta * (x - mean);
    }
    final sd = math.sqrt(m2 / counts.total);
    final cv = sd / mean * 100;
    if (!mean.isFinite || !sd.isFinite || !cv.isFinite) {
      throw StateError('Statistics exceed numeric precision.');
    }
    return SampleStatistics._(counts.total, mean, sd, cv, counts.percentages);
  }

  /// Estimates time in `[startUtc, endUtc)` using adjacent observed pairs.
  ///
  /// Each pair no more than [maxGap] apart contributes its earlier value
  /// until the next reading, clipped to the window. Longer pairs contribute
  /// nothing. Supply bracketing samples if available. No extrapolation.
  TimeInRange timeInRange(
    GlucoseRange range, {
    required DateTime startUtc,
    required DateTime endUtc,
    required Duration maxGap,
  }) {
    _requireUtc(startUtc);
    _requireUtc(endUtc);
    _requirePositive(maxGap);
    final window = endUtc.difference(startUtc);
    _requirePositive(window);
    final buckets = _Buckets(range);
    for (var i = 1; i < readings.length; i++) {
      final left = readings[i - 1];
      final right = readings[i].atUtc;
      if (!left.atUtc.isBefore(endUtc)) break;
      if (!right.isAfter(startUtc) || right.difference(left.atUtc) > maxGap) {
        continue;
      }
      final from = left.atUtc.isBefore(startUtc) ? startUtc : left.atUtc;
      final to = right.isAfter(endUtc) ? endUtc : right;
      buckets.add(left.mmolL, to.difference(from).inMicroseconds);
    }
    return TimeInRange._(buckets, window);
  }
}
