# Contributing

Use invented series only. A useful issue includes the Dart version, the smallest synthetic input that reproduces the result, the range limits and gap policy, the expected value and the result you obtained. Never attach health records, sensor identifiers or access credentials. See [security reporting](SECURITY.md).

## Local checks

From the package root, run the following with Dart 3.14.5. The CI matrix also checks compatibility with 3.4.0 and 3.12.2. The test files are standalone Dart programs. They exit with an error on failed checks even with assertions disabled.

```sh
dart pub get --offline
dart format --output=none --set-exit-if-changed lib test example
dart analyze --fatal-infos
dart run test/core_test.dart
dart run test/reference_test.dart
dart run example/ognyx_glucose_core_example.dart
dart run example/profile.dart
dart doc --output .dart_tool/api
```

## Changes

- Keep the public entry point in `lib/ognyx_glucose_core.dart`. Use SDK libraries only.
- Describe numerical choices and assumptions in [Methods](doc/METHODS.md). Include a worked counterexample or reference calculation for each change in behavior.
- Keep reported observations distinct from estimates. Check empty inputs, gaps, duplicate timestamps and boundary equality.
- Keep pull requests small. Explain how to reproduce your checks. Confirm you have the right to contribute your changes under the [MIT license](LICENSE).
- Do not add publishing credentials, deployment workflows or real measurement fixtures.
