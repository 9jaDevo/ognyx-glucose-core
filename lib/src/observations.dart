part of '../ognyx_glucose_core.dart';

void _requireUtc(DateTime time) {
  if (!time.isUtc) throw ArgumentError('Expected a UTC instant.');
}

void _requirePositive(Duration duration) {
  if (duration <= Duration.zero) {
    throw ArgumentError('Expected a positive duration.');
  }
}

/// A single measurement. The timestamp represents observation, not receipt.
final class GlucoseReading {
  /// Rejects local times, nonpositive numbers and nonfinite values.
  GlucoseReading({required this.atUtc, required this.mmolL}) {
    _requireUtc(atUtc);
    if (!mmolL.isFinite || mmolL <= 0) {
      throw ArgumentError('Expected a finite positive glucose value.');
    }
  }

  /// Source timestamp.
  final DateTime atUtc;

  /// Glucose concentration in mmol/L.
  final double mmolL;
}

/// An inclusive interval chosen by the caller, expressed in mmol/L.
final class GlucoseRange {
  /// Requires finite positive limits with a nonempty interior.
  GlucoseRange({required this.lower, required this.upper}) {
    if (!lower.isFinite || !upper.isFinite || lower <= 0 || lower >= upper) {
      throw ArgumentError('Expected two ordered, positive range limits.');
    }
  }

  /// Lowest in-range concentration.
  final double lower;

  /// Highest in-range concentration.
  final double upper;
}

/// A snapshot ordered by source time, for one glucose stream.
final class GlucoseSeries {
  /// Collapses identical readings and rejects conflicts at the same instant.
  factory GlucoseSeries(Iterable<GlucoseReading> readings) {
    final ordered = readings.toList()
      ..sort((a, b) => a.atUtc.compareTo(b.atUtc));
    final unique = <GlucoseReading>[];
    for (final reading in ordered) {
      if (unique.isNotEmpty && unique.last.atUtc == reading.atUtc) {
        if (unique.last.mmolL != reading.mmolL) {
          throw ArgumentError('Conflicting measurements at one timestamp.');
        }
        continue;
      }
      unique.add(reading);
    }
    return GlucoseSeries._(List.unmodifiable(unique));
  }

  GlucoseSeries._(this.readings);

  /// Chronological, immutable observations. No measurements are interpolated.
  final List<GlucoseReading> readings;
}
