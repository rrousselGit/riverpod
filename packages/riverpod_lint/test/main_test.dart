import 'package:analysis_server_plugin/registry.dart';
import 'package:analysis_server_plugin/src/correction/fix_generators.dart';
import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/error/error.dart';
import 'package:riverpod_lint/main.dart';
import 'package:riverpod_lint/src/assists/consumers/convert_to_stateful_base_widget.dart';
import 'package:riverpod_lint/src/assists/consumers/convert_to_stateless_base_widget.dart';
import 'package:riverpod_lint/src/assists/providers/class_based_to_functional_provider.dart';
import 'package:riverpod_lint/src/assists/providers/functional_to_class_based_provider.dart';
import 'package:riverpod_lint/src/assists/wrap/wrap_with_consumer.dart';
import 'package:riverpod_lint/src/assists/wrap/wrap_with_provider_scope.dart';
import 'package:riverpod_lint/src/lints/async_value_nullable_pattern.dart';
import 'package:riverpod_lint/src/lints/functional_ref.dart';
import 'package:riverpod_lint/src/lints/missing_provider_scope.dart';
import 'package:riverpod_lint/src/lints/notifier_build.dart';
import 'package:riverpod_lint/src/lints/notifier_extends.dart';
import 'package:riverpod_lint/src/lints/provider_dependencies.dart';
import 'package:test/test.dart';

/// Records what a plugin registers.
class _Registry implements PluginRegistry {
  final warningRules = <AbstractAnalysisRule>[];
  final fixes = <(DiagnosticCode, ProducerGenerator)>[];
  final assists = <ProducerGenerator>[];

  @override
  void registerWarningRule(AbstractAnalysisRule rule) => warningRules.add(rule);

  @override
  void registerFixForRule(DiagnosticCode code, ProducerGenerator generator) =>
      fixes.add((code, generator));

  @override
  void registerAssist(ProducerGenerator generator) => assists.add(generator);

  @override
  Object? noSuchMethod(Invocation invocation) =>
      fail('Unexpected call: ${invocation.memberName}');
}

void main() {
  final registry = _Registry();
  plugin.register(registry);

  test('is named riverpod_lint', () {
    expect(plugin.name, 'riverpod_lint');
  });

  test('registers every lint as a warning', () {
    expect(registry.warningRules.map((rule) => rule.name), [
      'async_value_nullable_pattern',
      'avoid_build_context_in_providers',
      'avoid_public_notifier_properties',
      'avoid_ref_inside_state_dispose',
      'functional_ref',
      'missing_provider_scope',
      'notifier_build',
      'notifier_extends',
      'only_use_keep_alive_inside_keep_alive',
      'prefer_keep_alive_annotation',
      'protected_notifier_properties',
      'provider_dependencies',
      'provider_parameters',
      'riverpod_syntax_error',
      'scoped_providers_should_specify_dependencies',
      'unsupported_provider_value',
    ]);
  });

  test('registers the fixes of each lint', () {
    expect(registry.fixes, [
      (
        AsyncValueNullablePattern.code,
        RemoveNullCheckPatternAndAddHasDataCheck.new,
      ),
      (FunctionalRef.code, FunctionalRefFix.new),
      (MissingProviderScope.code, AddProviderScope.new),
      (NotifierBuild.code, AddBuildMethodFix.new),
      (NotifierExtends.code, NotifierExtendsFix.new),
      (ProviderDependencies.code, ProviderDependenciesFix.new),
    ]);
  });

  test('registers every assist', () {
    expect(registry.assists, [
      WrapWithConsumer.new,
      WrapWithProviderScope.new,
      ClassBasedToFunctionalProvider.new,
      FunctionalToClassBasedProvider.new,
      ConvertToHookConsumerWidget.new,
      ConvertToHookWidget.new,
      ConvertToConsumerWidget.new,
      ConvertToStatelessWidget.new,
      ConvertToStatefulHookConsumerWidget.new,
      ConvertToStatefulHookWidget.new,
      ConvertToConsumerStatefulWidget.new,
      ConvertToStatefulWidget.new,
    ]);
  });
}
