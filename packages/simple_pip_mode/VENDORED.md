# Vendored copy

This is `simple_pip_mode` 1.0.0 (MIT, see LICENSE), kept in the repository at
the exact revision ONSET was built against (git revision
`0da5255545e10b18883c737c9eca3ec619ccc2f6` of a fork of
https://github.com/PuntitOwO/simple_pip_mode_flutter: the upstream plugin with
its Flutter upper bound removed, analysis fixes and a PiP action name fix).

ONSET depends on it by path so the build needs no third-party git fork.

One addition is `android/src/main/res/values-fr/strings.xml`: the French
labels and descriptions of the Picture-in-picture actions (Lire, Mettre en
pause, Suivant, Précédent, Direct), next to the plugin's English ones. Android
picks them from the app's language on Android 13+ (per-app language,
`locales_config.xml`). Below Android 13 they follow the system's language,
not the language picked in the app: ONSET's activity is a `FlutterActivity`,
not an AndroidX `AppCompatActivity`, so there is no per-app language backport
there. An English device with ONSET in French shows the English labels on
these versions.
`test/guards/android_l10n_test.dart` checks that every key of `values/` has a
French entry.

`lib/simple_pip.dart` also answers `false` instead of throwing when Android
refuses `enterPipMode`, `setAutoPipMode` or `setIsPlaying` (a
`PlatformException`: below Android 12 for `setAutoPipMode`, or an activity
Android will not give picture-in-picture params). ONSET calls them without
awaiting, so the refusal was an uncaught error in Crashlytics.
`test/packages/simple_pip_mode/simple_pip_test.dart` covers it.
