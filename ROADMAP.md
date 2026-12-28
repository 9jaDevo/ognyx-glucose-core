# Ognyx Glucose Core roadmap

The goal is to make the assumptions behind a glucose report inspectable. The library stays offline, dependency-free and independent of any device or mobile application.

## Available now

- [0.1.0-dev.1 on pub.dev](https://pub.dev/packages/ognyx_glucose_core/versions/0.1.0-dev.1) with sample statistics, covered time, daily percentiles and observed trends.
- [Worked example](doc/time-in-range.md) and [Flutter explorer](https://ognjenobradovic.github.io/ognyx-glucose-core/) with synthetic data.
- Standalone tests, independent reference checks and a three-SDK verification matrix.

## Next contributions

| Work | Evidence for completion |
| --- | --- |
| [Show unavailable time versus zero percent](https://github.com/OgnjenObradovic/ognyx-glucose-core/issues/1) | A runnable example and matching documentation |
| [Add a keyboard-accessible profile table](https://github.com/OgnjenObradovic/ognyx-glucose-core/issues/2) | Keyboard and narrow-screen checks plus a test for the demo fixture |
| [Exercise a 45-minute offset across midnight](https://github.com/OgnjenObradovic/ognyx-glucose-core/issues/3) | Same expected bins in two different host time zones |

## Before a stable release

Collect reproducible examples from independent Dart and Flutter users. Review the names, units and missing-data behavior of the API. Expand reference cases with sub-minute timestamps and longer streams. Document any breaking changes and rerun the release checks against a clean consumer project.

[Suggest a case](https://github.com/OgnjenObradovic/ognyx-glucose-core/discussions) or [read the contribution guide](CONTRIBUTING.md). Share only synthetic examples. Do not include personal records, screenshots of health apps or device identifiers.
