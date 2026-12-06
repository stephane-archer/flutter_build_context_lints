# build_context_lints

Two Dart analyzer rules for restricting where Flutter code accepts and stores
a `BuildContext`. Both rules check files under `lib/` and use resolved types,
including inferred types and subtypes of `BuildContext`.

| Rule | Reports |
| --- | --- |
| `avoid_async_build_context_parameters` | A `BuildContext` parameter in an `async` or `async*` function, method, or closure. The declaration is flagged even if the body never awaits. |
| `avoid_storing_build_contexts` | An instance field, static field, or top-level variable typed as `BuildContext`. |

Read what you need from the context synchronously in the event handler. Pass
the values you read to the async work, such as a `NavigatorState`, a
`ScaffoldMessengerState`, localizations, or provider values. Keep Dart's
[`use_build_context_synchronously`](https://dart.dev/tools/linter-rules/use_build_context_synchronously)
enabled to catch unsafe uses of `BuildContext` across `await`.

## Use it in a project

This package requires Dart 3.11 or later. Add the top-level `plugins` section
to the consuming project's `analysis_options.yaml`. Setting a diagnostic to
`error` enables the rule and gives it error severity.

```yaml
plugins:
  build_context_lints:
    version: ^0.1.0
    diagnostics:
      avoid_async_build_context_parameters: error
      avoid_storing_build_contexts: error
```

The analyzer resolves the plugin from pub.dev. For a local checkout, replace
`version: ^0.1.0` with `path: /path/to/build_context_lints`. Relative paths are
resolved from the directory containing `analysis_options.yaml`.

Restart the Dart Analysis Server in your IDE after changing the plugin
configuration. Run `dart analyze` from the consuming project's root in CI.
On Flutter 3.44.9 (Dart 3.12.2), the IDE and `dart analyze` report the plugin's
diagnostics. `flutter analyze` can exit before the plugin reports its results.

Use `// ignore: build_context_lints/<rule>` to suppress a diagnostic on the
next line.

## Develop

Run these commands from the plugin directory.

```sh
dart pub get
dart analyze
dart test
```
