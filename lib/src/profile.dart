part of '../ognyx_glucose_core.dart';

/// Profile concentration bands in mmol/L, computed across local days.
typedef GlucosePercentiles = ({
  double p05,
  double p25,
  double p50,
  double p75,
  double p95,
});

/// One wall-clock interval of an ambulatory glucose profile.
final class ProfileBin {
  ProfileBin._(this.startMinute, this.days, this.samples, this.percentiles);

  /// Inclusive start in minutes since local midnight.
  final int startMinute;

  /// Distinct local dates with observations in this interval.
  final int days;

  /// Total distinct readings used in the daily medians.
  final int samples;

  /// Percentiles of daily medians, or null for an empty bin.
  final GlucosePercentiles? percentiles;
}

// Type 7 linear interpolation. The caller supplies a sorted, nonempty list.
double _quantile(List<double> values, int percent) {
  final rank = (values.length - 1) * percent;
  final index = rank ~/ 100;
  final remainder = rank % 100;
  final low = values[index];
  if (remainder == 0) return low;
  return low + (values[index + 1] - low) * (remainder / 100);
}

/// Daily patterns, independent of the device's time zone.
extension GlucoseProfile on GlucoseSeries {
  /// Groups readings by local date and time of day.
  ///
  /// [binMinutes] must evenly divide 1440. Supply the offset for each UTC
  /// instant, including daylight saving changes. For UTC use (_) => Duration.zero.
  /// Every observed day has equal weight per bin, regardless of sample density.
  /// Missing bins remain empty. Repeated wall-clock times share the same bin.
  List<ProfileBin> dailyProfile({
    required int binMinutes,
    required Duration Function(DateTime instantUtc) offsetAt,
  }) {
    if (binMinutes < 1 || 1440 % binMinutes != 0) {
      throw ArgumentError('Bin width must be a positive divisor of 1440.');
    }
    final bins =
        List.generate(1440 ~/ binMinutes, (_) => <int, List<double>>{});
    for (final reading in readings) {
      final offset = offsetAt(reading.atUtc);
      if (offset <= const Duration(days: -1) ||
          offset >= const Duration(days: 1) ||
          Duration(minutes: offset.inMinutes) != offset) {
        throw ArgumentError(
            'Expected a whole-minute UTC offset under 24 hours.');
      }
      // Read shifted calendar fields in UTC, avoiding host-local conversions.
      final wall = reading.atUtc.add(offset);
      final date = wall.year * 10000 + wall.month * 100 + wall.day;
      final bin = (wall.hour * 60 + wall.minute) ~/ binMinutes;
      (bins[bin][date] ??= <double>[]).add(reading.mmolL);
    }

    return List.unmodifiable(bins.indexed.map((entry) {
      final (index, byDate) = entry;
      final medians = <double>[];
      var samples = 0;
      for (final values in byDate.values) {
        samples += values.length;
        values.sort();
        medians.add(_quantile(values, 50));
      }
      medians.sort();
      return ProfileBin._(
          index * binMinutes,
          medians.length,
          samples,
          medians.isEmpty
              ? null
              : (
                  p05: _quantile(medians, 5),
                  p25: _quantile(medians, 25),
                  p50: _quantile(medians, 50),
                  p75: _quantile(medians, 75),
                  p95: _quantile(medians, 95),
                ));
    }));
  }
}
