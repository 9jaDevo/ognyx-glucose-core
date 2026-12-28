# Ognyx Glucose Core

**Offline glucose statistics for Dart and Flutter.** Measure how much of a timeline is covered, compare readings with elapsed time, and build a typical day from multiple days of data.

`Dart 3.4+` · `No dependencies` · `mmol/L` · [MIT](LICENSE)

![Of five synthetic readings, three are in range. Of twelve covered minutes, ten are in range. Thirteen minutes are unknown.](doc/images/coverage.svg)

**Why are 60% and 83.3% both correct?** The first counts readings. The second counts covered minutes. In this example the sensor has a 13-minute gap, so only 48% of the requested time is covered. Always show coverage next to a time-based percentage.

[Quick start](#quick-start) · [Calculation methods](doc/METHODS.md) · [Example](example/ognyx_glucose_core_example.dart) · [Contributing](CONTRIBUTING.md) · [Security](SECURITY.md)

## Quick start

Use a Dart SDK from 3.4 up to, but excluding, 4.0. Download and extract the [source ZIP](https://github.com/OgnjenObradovic/ognyx-glucose-core/archive/refs/heads/main.zip) or clone the repository. From the folder containing `pubspec.yaml`, run the examples.

```sh
dart pub get --offline
dart run example/ognyx_glucose_core_example.dart
dart run example/profile.dart
```

For a local dependency, put the two project directories side by side and name the extracted library directory `ognyx-glucose-core`. Add this entry under your project's existing `dependencies` section and run `dart pub get` or `flutter pub get`.

```yaml
dependencies:
  ognyx_glucose_core:
    path: ../ognyx-glucose-core
```

For the hosted pre-release, once it is available on [pub.dev](https://pub.dev/packages/ognyx_glucose_core/versions/0.1.0-dev.1), use the following command instead of a local path.

```sh
dart pub add ognyx_glucose_core:0.1.0-dev.1
```

## Calculate covered time

The times, values, limits and gap policy below are synthetic. Choose an appropriate range and sampling policy for your own data source.

```dart
import 'dart:io';

import 'package:ognyx_glucose_core/ognyx_glucose_core.dart';

void main() {
  final start = DateTime.utc(2030, 4, 1, 8);
  final samples = [(0, 3.5), (2, 6.0), (7, 11.0), (20, 8.0), (25, 7.0)];
  final series = GlucoseSeries([
    for (final (minute, value) in samples)
      GlucoseReading(
        atUtc: start.add(Duration(minutes: minute)),
        mmolL: value,
      ),
  ]);
  final range = GlucoseRange(lower: 3.9, upper: 10);
  final result = series.timeInRange(
    range,
    startUtc: start,
    endUtc: start.add(const Duration(minutes: 25)),
    maxGap: const Duration(minutes: 5),
  );
  final shares = result.percentages;
  if (shares == null) {
    stdout.writeln('No covered time');
    return;
  }
  stdout.writeln('In range ${shares.inRange.toStringAsFixed(1)}%');
  stdout.writeln('Covered ${result.coveragePercent.toStringAsFixed(1)}%');
}
```

Expected output is `In range 83.3%` and `Covered 48.0%`. The reading at minute 25 closes the last interval. It adds no time beyond that endpoint.

## Explore the API

| Operation | Result | Missing data |
| --- | --- | --- |
| `summarize(range)` | Count, mean, population SD, CV and shares of readings below, within and above range | Empty series returns `null` |
| `timeInRange(...)` | Time below, in and above range, coverage and missing duration | Long gaps stay unknown. Zero covered time gives `null` percentages |
| `dailyProfile(...)` | Per-bin counts and five percentiles of daily medians | Unobserved bins have `null` percentiles |
| `observedTrend(...)` | Last observed change in mmol/L/min and its direction | No result for stale, insufficient or widely spaced observations |

Use one stream per series. Pass UTC **source** times and positive finite concentrations in mmol/L. The series sorts readings and collapses identical repeats. Conflicting values at one timestamp raise `ArgumentError`. The library cannot identify a mislabeled unit.

## Build a daily profile

![Synthetic hourly profile over 14 days with a median line and two percentile bands.](doc/images/profile.svg)

The [profile example](example/profile.dart) generates 14 invented days. At 14:00 UTC the median is 8.50 mmol/L and the P05–P95 band spans 7.04–9.96 mmol/L. The lines connect hourly bins for display. Each contributing day has one vote in each bin.

Provide a UTC offset for each observation to handle local calendar days and daylight saving changes. [Methods and assumptions](doc/METHODS.md) describe binning, weighting, gaps and numerical conventions.

## Scope and safety

The library operates on data you pass in. It has no sensor, device, database, account or network integration. It does not provide medical advice, recommend insulin doses, predict future glucose or replace a monitoring device. Its calculations have not been clinically validated.

## Verify locally

```sh
dart analyze --fatal-infos
dart run test/core_test.dart
dart run test/reference_test.dart
```

The SDK-only tests include independent minute-by-minute comparisons for irregular streams. See [contributing](CONTRIBUTING.md) for the full checks.

## License

Copyright © 2026 OgnjenObradovic. The [MIT license](LICENSE) covers this library and the accompanying files in this distribution. Keep the copyright and permission notice in copies or substantial portions. The separate Ognyx Gluco application and its artwork are outside this distribution.
