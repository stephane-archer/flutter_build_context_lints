import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

import 'build_context_type.dart';

/// Reports a field, static or not, or a top-level variable whose type is
/// `BuildContext`, in files under `lib`.
class AvoidStoringBuildContexts extends AnalysisRule {
  static const LintCode code = LintCode(
    'avoid_storing_build_contexts',
    "Don't store a 'BuildContext' in a field or a top-level variable.",
    correctionMessage:
        "Try storing what you read from the context, such as a "
        "'NavigatorState', instead.",
  );

  AvoidStoringBuildContexts()
    : super(
        name: 'avoid_storing_build_contexts',
        description:
            "Don't store a 'BuildContext' in a field or a top-level variable.",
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
      ..addFieldDeclaration(this, visitor)
      ..addTopLevelVariableDeclaration(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final AnalysisRule rule;

  final RuleContext context;

  @override
  void visitFieldDeclaration(FieldDeclaration node) => _check(node.fields);

  @override
  void visitTopLevelVariableDeclaration(TopLevelVariableDeclaration node) =>
      _check(node.variables);

  void _check(VariableDeclarationList variables) {
    if (!context.isInLibDir) return;
    for (final variable in variables.variables) {
      if (isBuildContextType(variable.declaredFragment?.element.type)) {
        rule.reportAtToken(variable.name);
      }
    }
  }
}
