import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

import 'build_context_type.dart';

/// Reports a `BuildContext` parameter of a function, method or closure whose
/// body is `async` or `async*`, in files under `lib`.
class AvoidAsyncBuildContextParameters extends AnalysisRule {
  static const LintCode code = LintCode(
    'avoid_async_build_context_parameters',
    "Don't declare a 'BuildContext' parameter in an async function.",
    correctionMessage:
        'Try reading what the function needs from the context before calling '
        'it, and passing those values instead.',
  );

  AvoidAsyncBuildContextParameters()
    : super(
        name: 'avoid_async_build_context_parameters',
        description:
            "Don't declare a 'BuildContext' parameter in a function, method or "
            'closure with an async or async* body.',
      );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);
    registry
      ..addFunctionExpression(this, visitor)
      ..addMethodDeclaration(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final AnalysisRule rule;

  final RuleContext context;

  @override
  void visitFunctionExpression(FunctionExpression node) =>
      _check(node.parameters, node.body);

  @override
  void visitMethodDeclaration(MethodDeclaration node) =>
      _check(node.parameters, node.body);

  void _check(FormalParameterList? parameters, FunctionBody body) {
    if (parameters == null || !body.isAsynchronous || !context.isInLibDir) {
      return;
    }
    for (final parameter in parameters.parameters) {
      if (isBuildContextType(parameter.declaredFragment?.element.type)) {
        rule.reportAtNode(parameter);
      }
    }
  }
}
