# Glucose explorer

[Open the web demo](https://ognjenobradovic.github.io/ognyx-glucose-core/) · [Worked example](../doc/time-in-range.md)

This Flutter Web demo uses the library in the parent directory. Both views use invented measurements. There is no sensor connection, account, file upload or analytics. The demo itself is excluded from the pub.dev package.

## Run locally

Use Flutter 3.44.2 on Linux. From the repository root run

```sh
flutter precache --web
bash demo/tool/prepare.sh
cd demo
flutter analyze --no-pub
flutter test --no-pub
flutter run -d chrome
```

The preparation script copies Roboto from the installed SDK and resolves the locked Flutter packages. The web build includes the font license. The root Dart library requires no Flutter SDK.

## Check the examples

- Under **Time in range**, choose 1, 2, 5 and 13 minutes. The reading share stays at 60% while the time estimate moves from unavailable to 0%, 83.3% and 40%.
- Under **Daily profile**, select an hour using the slider or by tapping the plot. At 14:00 UTC across 14 days the median is 8.50 mmol/L. Compare the result to the [console example](../example/profile.dart).

## Deployment

The explorer workflow builds and tests the web app. Pull requests cannot deploy. For the main branch, a separate job publishes only the generated static web directory to GitHub Pages. No pub.dev credentials are used.
