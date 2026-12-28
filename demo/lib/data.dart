import 'package:ognyx_glucose_core/ognyx_glucose_core.dart';

final start = DateTime.utc(2030, 4, 1, 8);
final limits = GlucoseRange(lower: 3.9, upper: 10);
final sample = GlucoseSeries([
  for (final (minute, value) in [
    (0, 3.5),
    (2, 6.0),
    (7, 11.0),
    (20, 8.0),
    (25, 7.0),
  ])
    GlucoseReading(
      atUtc: start.add(Duration(minutes: minute)),
      mmolL: value,
    ),
]);

List<ProfileBin> profile(int days) {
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
    6.2,
  ];
  final series = GlucoseSeries([
    for (var day = 0; day < days; day++)
      for (final (hour, value) in hourly.indexed)
        GlucoseReading(
          atUtc: DateTime.utc(2030, 4, day + 1, hour),
          mmolL: value + (day - 6.5) * (value - 3) / 22,
        ),
  ]);
  return series.dailyProfile(binMinutes: 60, offsetAt: (_) => Duration.zero);
}
