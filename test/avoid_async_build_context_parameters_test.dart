import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:build_context_lints/src/avoid_async_build_context_parameters.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidAsyncBuildContextParametersTest);
  });
}

const _widgets = "import 'package:flutter/widgets.dart';\n";

@reflectiveTest
class AvoidAsyncBuildContextParametersTest extends AnalysisRuleTest {
  @override
  bool get addFlutterPackageDep => true;

  @override
  void setUp() {
    rule = AvoidAsyncBuildContextParameters();
    super.setUp();
  }

  /// Asserts that the rule reports each of [parameters], the source of
  /// parameters that occur once in [code].
  Future<void> assertLintsAt(String code, List<String> parameters) =>
      assertDiagnostics(code, [
        for (final parameter in parameters)
          lint(code.indexOf(parameter), parameter.length),
      ]);

  Future<void> test_asyncFunction() => assertLintsAt(
    '${_widgets}Future<void> run(BuildContext context) async {}\n',
    ['BuildContext context'],
  );

  Future<void> test_asyncStarFunction() => assertLintsAt(
    '${_widgets}Stream<int> run(BuildContext context) async* {}\n',
    ['BuildContext context'],
  );

  Future<void> test_method() => assertLintsAt(
    '${_widgets}class A {\n'
    '  Future<void> run(BuildContext context) async {}\n'
    '}\n',
    ['BuildContext context'],
  );

  Future<void> test_localFunction() => assertLintsAt(
    '${_widgets}void f() {\n'
    '  Future<void> run(BuildContext context) async {}\n'
    '  run;\n'
    '}\n',
    ['BuildContext context'],
  );

  Future<void> test_closure() => assertLintsAt(
    '${_widgets}final run = (BuildContext context) async {};\n',
    ['BuildContext context'],
  );

  Future<void> test_closureWithInferredType() => assertLintsAt(
    '${_widgets}void register(Future<void> Function(BuildContext) f) {}\n'
    'void f() {\n'
    '  register((inferred) async {});\n'
    '}\n',
    ['inferred'],
  );

  Future<void> test_namedParameter() => assertLintsAt(
    '${_widgets}Future<void> run({required BuildContext context}) async {}\n',
    ['required BuildContext context'],
  );

  Future<void> test_nullableOptionalParameter() => assertLintsAt(
    '${_widgets}Future<void> run([BuildContext? context]) async {}\n',
    ['BuildContext? context'],
  );

  Future<void> test_prefixedType() => assertLintsAt(
    "import 'package:flutter/widgets.dart' as widgets;\n"
    'Future<void> run(widgets.BuildContext context) async {}\n',
    ['widgets.BuildContext context'],
  );

  Future<void> test_subtype() => assertLintsAt(
    '${_widgets}abstract class Ctx implements BuildContext {}\n'
    'Future<void> run(Ctx context) async {}\n',
    ['Ctx context'],
  );

  Future<void> test_typeParameterBound() => assertLintsAt(
    '${_widgets}Future<void> run<T extends BuildContext>(T context) async {}\n',
    ['T context'],
  );

  Future<void> test_everyContextParameter() => assertLintsAt(
    '${_widgets}Future<void> run(BuildContext a, int n, BuildContext b) '
    'async {}\n',
    ['BuildContext a', 'BuildContext b'],
  );

  Future<void> test_synchronousFunction() =>
      assertNoDiagnostics('${_widgets}void run(BuildContext context) {}\n');

  Future<void>
  test_futureReturningFunctionWithoutAsync() => assertNoDiagnostics(
    '${_widgets}Future<void> run(BuildContext context) => Future.value();\n',
  );

  Future<void> test_builderParameter() => assertNoDiagnostics(
    '${_widgets}Future<void> run(Widget Function(BuildContext) builder) '
    'async {}\n',
  );

  Future<void> test_untypedClosureParameter() =>
      assertNoDiagnostics('final onStart = (context) async {};\n');

  Future<void> test_capturedContext() => assertNoDiagnostics(
    '${_widgets}void f(BuildContext context) {\n'
    '  final run = () async => context;\n'
    '  run;\n'
    '}\n',
  );

  Future<void> test_otherBuildContextClass() => assertNoDiagnostics(
    'class BuildContext {}\n'
    'Future<void> run(BuildContext context) async {}\n',
  );

  Future<void> test_fileOutsideLib() async {
    final path = '$testPackageRootPath/test/a_test.dart';
    newFile(
      path,
      '${_widgets}Future<void> run(BuildContext context) async {}\n',
    );
    await assertNoDiagnosticsInFile(path);
  }
}
