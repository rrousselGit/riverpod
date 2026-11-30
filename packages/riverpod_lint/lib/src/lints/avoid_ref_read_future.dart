import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:riverpod_analyzer_utils/riverpod_analyzer_utils.dart';

class AvoidRefReadFuture extends AnalysisRule {
  AvoidRefReadFuture()
    : super(name: code.name, description: code.problemMessage);

  static const code = LintCode(
    'avoid_ref_read_future',
    'Avoid `read(provider.future)`. '
        'A provider that is only read is paused, '
        'so its future may never complete.',
    correctionMessage:
        'Read the provider inside a mutation instead, with '
        '`tsx.get(provider.future)`, which keeps it alive until the mutation '
        'completes.',
    severity: DiagnosticSeverity.WARNING,
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this);
    registry.addMethodInvocation(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final AnalysisRule rule;

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final targetType = node.realTarget?.staticType;
    if (node.methodName.name != 'read' || targetType == null) return;
    if (!isRiverpodRef(targetType) &&
        !widgetRefType.isAssignableFromType(targetType) &&
        !providerContainerType.isAssignableFromType(targetType)) {
      return;
    }

    final property = switch (node.argumentList.arguments
        .whereType<Expression>()
        .singleOrNull
        ?.unParenthesized) {
      PropertyAccess(:final propertyName) => propertyName,
      PrefixedIdentifier(:final identifier) => identifier,
      _ => null,
    };
    final owner = property?.element?.enclosingElement;

    if (property?.name == 'future' &&
        owner != null &&
        isFromRiverpod.isExactly(owner)) {
      rule.reportAtNode(node);
    }
  }
}
