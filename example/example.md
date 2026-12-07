# Example

Enable the rules in your app's `analysis_options.yaml`:

```yaml
plugins:
  build_context_lints:
    version: ^0.1.0
    diagnostics:
      avoid_async_build_context_parameters: error
      avoid_storing_build_contexts: error
```

## Before

This helper edits a meal in a bottom sheet, saves it, then offers to undo the
change. A list row calls it when it's tapped.

```dart
Future<void> editMealWithUndo(BuildContext context, Meal meal) async {
  final edited = await showModalBottomSheet<Meal>(
    context: context,
    builder: (_) => EditMealSheet(meal: meal),
  );
  if (edited == null) return;
  await saveMeal(edited);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: const Text('Meal updated'),
    action: SnackBarAction(label: 'Undo', onPressed: () => saveMeal(meal)),
  ));
}
```

```dart
onTap: () => editMealWithUndo(context, meal),
```

`use_build_context_synchronously` accepts this code, because the context is
checked before it's used after the `await`. But the context belongs to the row.
If the row is replaced or removed while the sheet is open, `context.mounted` is
false and the undo snack bar never appears, even though the scaffold messenger
is still there.

`avoid_async_build_context_parameters` reports the `context` parameter.

## After

In the tap handler, look up the scaffold messenger and open the sheet using the
row's context. This preserves the sheet's theme and localized dismiss label.
Pass the sheet's result future and the messenger to the async helper. After
saving, check that the messenger is still mounted before you use it.

```dart
Future<void> editMealWithUndo({
  required Future<Meal?> editResult,
  required ScaffoldMessengerState messenger,
  required Meal meal,
}) async {
  final edited = await editResult;
  if (edited == null) return;
  await saveMeal(edited);
  if (!messenger.mounted) return;
  messenger.showSnackBar(SnackBar(
    content: const Text('Meal updated'),
    action: SnackBarAction(label: 'Undo', onPressed: () => saveMeal(meal)),
  ));
}
```

```dart
onTap: () {
  final messenger = ScaffoldMessenger.of(context);
  final editResult = showModalBottomSheet<Meal>(
    context: context,
    builder: (_) => EditMealSheet(meal: meal),
  );
  editMealWithUndo(editResult: editResult, messenger: messenger, meal: meal);
},
```

The undo snack bar can still appear if the row is replaced or removed while the
sheet is open, as long as the messenger remains mounted and has a registered
descendant `Scaffold` when the save completes.

`Meal`, `EditMealSheet` and `saveMeal` stand for your app's own types and
functions.
