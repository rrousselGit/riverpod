// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'positional_family.functional_to_class_based_provider-11.assist.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(PositionalFamily)
final positionalFamilyProvider = PositionalFamilyFamily._();

final class PositionalFamilyProvider
    extends $NotifierProvider<PositionalFamily, int> {
  PositionalFamilyProvider._({
    required PositionalFamilyFamily super.from,
    required (int, String) super.argument,
  }) : super(
         retry: null,
         name: r'positionalFamilyProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$positionalFamilyHash();

  @override
  String toString() {
    return r'positionalFamilyProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  PositionalFamily create() => PositionalFamily();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $overrideWithValue(value);
  }

  @override
  bool operator ==(Object other) {
    return other is PositionalFamilyProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$positionalFamilyHash() => r'aa96969292f66afafb7b07d4314201ae857e223e';

final class PositionalFamilyFamily extends $Family
    with $ClassFamilyOverride<PositionalFamily, int, int, int, (int, String)> {
  PositionalFamilyFamily._()
    : super(
        retry: null,
        name: r'positionalFamilyProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PositionalFamilyProvider call(int a, [String b = '42']) =>
      PositionalFamilyProvider._(argument: (a, b), from: this);

  @override
  String toString() => r'positionalFamilyProvider';
}

abstract class _$PositionalFamily extends $Notifier<int> {
  late final _$args = ref.$arg as (int, String);
  int get a => _$args.$1;
  String get b => _$args.$2;

  int build(int a, [String b = '42']);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}
