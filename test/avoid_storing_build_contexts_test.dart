import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:build_context_lints/src/avoid_storing_build_contexts.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidStoringBuildContextsTest);
  });
}

const _widgets = "import 'package:flutter/widgets.dart';\n";

@reflectiveTest
class AvoidStoringBuildContextsTest extends AnalysisRuleTest {
  @override
  bool get addFlutterPackageDep => true;

  @override
  void setUp() {
    rule = AvoidStoringBuildContexts();
    super.setUp();
  }

  /// Asserts that the rule reports each of [names], variable names that occur
  /// once in [code].
  Future<void> assertLintsAt(String code, List<String> names) =>
      assertDiagnostics(code, [
        for (final name in names) lint(code.indexOf(name), name.length),
      ]);

  Future<void> test_instanceField() => assertLintsAt(
    '${_widgets}class A {\n'
    '  final BuildContext saved;\n'
    '  A(this.saved);\n'
    '}\n',
    ['saved'],
  );

  Future<void> test_lateField() => assertLintsAt(
    '${_widgets}class A {\n'
    '  late final BuildContext saved;\n'
    '}\n',
    ['saved'],
  );

  Future<void> test_nullableStaticField() => assertLintsAt(
    '${_widgets}abstract final class Toasts {\n'
    '  static BuildContext? saved;\n'
    '}\n',
    ['saved'],
  );

  Future<void> test_topLevelVariable() =>
      assertLintsAt('${_widgets}BuildContext? saved;\n', ['saved']);

  Future<void> test_inferredType() => assertLintsAt(
    '${_widgets}BuildContext get current => throw 0;\n'
    'final saved = current;\n',
    ['saved'],
  );

  Future<void> test_subtype() => assertLintsAt(
    '${_widgets}abstract class Ctx implements BuildContext {}\n'
    'Ctx? saved;\n',
    ['saved'],
  );

  Future<void> test_everyVariable() => assertLintsAt(
    '${_widgets}BuildContext? first, second;\n',
    ['first', 'second'],
  );

  Future<void> test_localVariable() => assertNoDiagnostics(
    '${_widgets}void f(BuildContext context) {\n'
    '  final local = context;\n'
    '  local;\n'
    '}\n',
  );

  Future<void> test_getter() => assertNoDiagnostics(
    '${_widgets}abstract final class Navigation {\n'
    '  static BuildContext? get current => null;\n'
    '}\n'
    'BuildContext? get current => Navigation.current;\n',
  );

  Future<void> test_builderField() => assertNoDiagnostics(
    '${_widgets}class A {\n'
    '  A(this.builder);\n'
    '  final Widget Function(BuildContext) builder;\n'
    '}\n',
  );

  Future<void> test_navigatorStateField() => assertNoDiagnostics(
    '${_widgets}class A {\n'
    '  A(this.navigator);\n'
    '  final NavigatorState navigator;\n'
    '}\n',
  );

  Future<void> test_fileOutsideLib() async {
    final path = '$testPackageRootPath/test/a_test.dart';
    newFile(path, '${_widgets}BuildContext? saved;\n');
    await assertNoDiagnosticsInFile(path);
  }
}
