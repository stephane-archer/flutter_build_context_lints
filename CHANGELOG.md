## 0.1.1

- Add an example that opens a bottom sheet in the tap handler and passes its
  result future and a `ScaffoldMessengerState` to an async helper.
- Document checking `mounted` on a captured `NavigatorState` or
  `ScaffoldMessengerState` before using it after an `await`.
- Note that `flutter analyze` reports the plugin's diagnostics from
  Flutter 3.50, and that `cannot-ignore` doesn't apply to plugin rules.

## 0.1.0

- Add `avoid_async_build_context_parameters` to flag `BuildContext`
  parameters in `async` and `async*` functions, methods, and closures.
- Add `avoid_storing_build_contexts` to flag `BuildContext` fields and
  top-level variables.
