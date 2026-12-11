// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'functional_to_class_based_provider.functional_to_class_based_provider-25.assist.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Some comment

@ProviderFor(example)
final exampleProvider = ExampleProvider._();

/// Some comment

final class ExampleProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// Some comment
  ExampleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'exampleProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$exampleHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return example(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$exampleHash() => r'67898608b444d39a000852f647ca6d3326740c98';

/// Some comment

@ProviderFor(exampleFamily)
final exampleFamilyProvider = ExampleFamilyFamily._();

/// Some comment

final class ExampleFamilyProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// Some comment
  ExampleFamilyProvider._({
    required ExampleFamilyFamily super.from,
    required ({int a, String b}) super.argument,
  }) : super(
         retry: null,
         name: r'exampleFamilyProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$exampleFamilyHash();

  @override
  String toString() {
    return r'exampleFamilyProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    final argument = this.argument as ({int a, String b});
    return exampleFamily(ref, a: argument.a, b: argument.b);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ExampleFamilyProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$exampleFamilyHash() => r'70dfc6f4b2d7d251edbc3a66c3ac0f2c56aebf8b';

/// Some comment

final class ExampleFamilyFamily extends $Family
    with $FunctionalFamilyOverride<int, ({int a, String b})> {
  ExampleFamilyFamily._()
    : super(
        retry: null,
        name: r'exampleFamilyProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Some comment

  ExampleFamilyProvider call({required int a, String b = '42'}) =>
      ExampleFamilyProvider._(argument: (a: a, b: b), from: this);

  @override
  String toString() => r'exampleFamilyProvider';
}

@ProviderFor(generic)
final genericProvider = GenericFamily._();

final class GenericProvider<FirstT, SecondT>
    extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  GenericProvider._({required GenericFamily super.from})
    : super(
        argument: null,
        retry: null,
        name: r'genericProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$genericHash();

  @override
  String toString() {
    return r'genericProvider'
        '<${FirstT}, ${SecondT}>'
        '()';
  }

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return generic<FirstT, SecondT>(ref);
  }

  $R _captureGenerics<$R>($R Function<FirstT, SecondT>() cb) {
    return cb<FirstT, SecondT>();
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is GenericProvider &&
        other.runtimeType == runtimeType &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return Object.hash(runtimeType, argument);
  }
}

String _$genericHash() => r'e9a2abb8b6762a93383a1367db765fd9e2aad1a7';

final class GenericFamily extends $Family {
  GenericFamily._()
    : super(
        retry: null,
        name: r'genericProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  GenericProvider<FirstT, SecondT> call<FirstT, SecondT>() =>
      GenericProvider<FirstT, SecondT>._(from: this);

  @override
  String toString() => r'genericProvider';

  /// {@macro riverpod.override_with}
  Override overrideWith(int Function<FirstT, SecondT>(Ref ref) create) =>
      $FamilyOverride(
        from: this,
        createElement: (pointer) {
          final provider = pointer.origin as GenericProvider;
          return provider._captureGenerics(<FirstT, SecondT>() {
            provider as GenericProvider<FirstT, SecondT>;
            return provider
                .$view(create: create<FirstT, SecondT>)
                .$createElement(pointer);
          });
        },
      );
}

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
