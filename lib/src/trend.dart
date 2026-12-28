part of '../ognyx_glucose_core.dart';

/// Direction of the last observed change, with no clinical thresholds.
enum TrendDirection {
  /// Latest value is higher.
  rising,

  /// Latest value is unchanged.
  unchanged,

  /// Latest value is lower.
  falling,
}

/// A backward-looking change between two actual observations.
final class ObservedTrend {
  ObservedTrend._(this.previous, this.latest, this.mmolLPerMinute);

  /// Earlier observation.
  final GlucoseReading previous;

  /// Most recent observation at the requested instant.
  final GlucoseReading latest;

  /// Signed change divided by elapsed minutes.
  final double mmolLPerMinute;

  /// Exact direction without rounding or smoothing.
  TrendDirection get direction {
    if (latest.mmolL > previous.mmolL) return TrendDirection.rising;
    if (latest.mmolL < previous.mmolL) return TrendDirection.falling;
    return TrendDirection.unchanged;
  }
}

/// Source-time checks for a descriptive trend.
extension TrendAnalysis on GlucoseSeries {
  /// Uses the latest pair at or before [asOfUtc]. Returns null for missing
  /// data, a stale last sample, or a pair farther apart than [maxGap].
  /// Both duration limits must be positive and include equality.
  ObservedTrend? observedTrend({
    required DateTime asOfUtc,
    required Duration maxAge,
    required Duration maxGap,
  }) {
    _requireUtc(asOfUtc);
    _requirePositive(maxAge);
    _requirePositive(maxGap);
    final index = readings.lastIndexWhere((r) => !r.atUtc.isAfter(asOfUtc));
    if (index < 1) return null;
    final latest = readings[index];
    if (asOfUtc.difference(latest.atUtc) > maxAge) return null;
    final previous = readings[index - 1];
    final delta = latest.atUtc.difference(previous.atUtc);
    if (delta > maxGap) return null;
    final rate = (latest.mmolL - previous.mmolL) /
        (delta.inMicroseconds / Duration.microsecondsPerMinute);
    if (!rate.isFinite) throw StateError('Trend exceeds numeric precision.');
    return ObservedTrend._(previous, latest, rate);
  }
}
