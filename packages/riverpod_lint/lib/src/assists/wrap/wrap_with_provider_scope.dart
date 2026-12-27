import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer_plugin/utilities/assist/assist.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:riverpod_analyzer_utils/riverpod_analyzer_utils.dart';

import '../../imports.dart';
import 'wrap_with_consumer.dart';

class WrapWithProviderScope extends ResolvedCorrectionProducer {
  WrapWithProviderScope({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  AssistKind get assistKind => const AssistKind(
    'wrap_with_provider_scope',
    wrapPriority - 1,
    'Wrap with ProviderScope',
  );

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final node = instanceCreationAt(this.node);
    if (node == null) return;

    final createdType = node.constructorName.type.type;
    if (createdType == null || !widgetType.isAssignableFromType(createdType)) {
      return;
    }

    await builder.addDartFileEdit(file, (builder) {
      final providerScope = builder.importProviderScope();
      builder.addSimpleInsertion(node.offset, '$providerScope(child: ');
      builder.addSimpleInsertion(node.end, ',)');
    });
  }
}

/// The instance creation that [node] is part of, when [node] is the
/// `const` or `new` keyword of the creation, its type, the prefix of its type,
/// or the name of its named constructor.
///
/// Returns null for any other node, such as a type argument of the creation.
/// Shared by the wrap assists.
InstanceCreationExpression? instanceCreationAt(AstNode? node) {
  var current = node;
  // The `.named` of a named constructor, or the prefix of an imported type
  if (current is SimpleIdentifier || current is ImportPrefixReference) {
    current = current?.parent;
  }
  if (current is NamedType) current = current.parent;
  if (current is ConstructorName) current = current.parent;
  return current is InstanceCreationExpression ? current : null;
}
