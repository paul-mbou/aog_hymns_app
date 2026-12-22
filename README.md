# AG Hymns

**Assemblies of God hymnbook for phone and projection.**
Paroles, audio, partitions et mode projection, en anglais et en français.

Same experience as FGM Hymnals (list, detail, favorites, projection, settings), with an AG gold palette. Hymns are synced from Firestore (`ag_songs`), cached on the device, and fall back to the bundled `assets/ag_hymns.json` when offline on first launch. Songs are managed from the AG Hymns dashboard (`ag-hymns-dashboard`).

## Stack

Flutter, Riverpod, Flutter gen-l10n, Cloud Firestore (hymn catalog), local notifications / optional FCM.

## Flavors

Android defines two product flavors in `android/app/build.gradle.kts`:

| Flavor | Application ID |
|---|---|
| `play` | `com.apps_industry.aog_hymns` |
| `direct` | `com.apps_industry.aog_hymns.direct` |

Because of these flavors, a plain `flutter run` cannot find the APK. Always pass a flavor on Android.

## Run

```bash
flutter pub get
flutter gen-l10n
flutter run --flavor play
```

Use `flutter run --flavor direct` for the `direct` variant.

## Author

Paul Mbou — [github.com/paul-mbou](https://github.com/paul-mbou)
