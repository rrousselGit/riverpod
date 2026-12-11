// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'class_based_to_functional_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Some comment

@ProviderFor(Example)
final exampleProvider = ExampleProvider._();

/// Some comment
final class ExampleProvider extends $NotifierProvider<Example, int> {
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
  Example create() => Example();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $overrideWithValue(value);
  }
}

String _$exampleHash() => r'081776126bafed3e1583bba9c1fadef798215ad7';

/// Some comment

abstract class _$Example extends $Notifier<int> {
  int build();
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
    return element.handleCreate(ref, build);
  }
}

/// Some comment

@ProviderFor(ExampleFamily)
final exampleFamilyProvider = ExampleFamilyFamily._();

/// Some comment
final class ExampleFamilyProvider
    extends $NotifierProvider<ExampleFamily, int> {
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
  ExampleFamily create() => ExampleFamily();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $overrideWithValue(value);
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

String _$exampleFamilyHash() => r'37d4a4fd66999562cd92051f91266270d5a1e5ea';

/// Some comment

final class ExampleFamilyFamily extends $Family
    with
        $ClassFamilyOverride<
          ExampleFamily,
          int,
          int,
          int,
          ({int a, String b})
        > {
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

/// Some comment

abstract class _$ExampleFamily extends $Notifier<int> {
  late final _$args = ref.$arg as ({int a, String b});
  int get a => _$args.a;
  String get b => _$args.b;

  int build({required int a, String b = '42'});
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
    return element.handleCreate(ref, () => build(a: _$args.a, b: _$args.b));
  }
}

@ProviderFor(Generic)
final genericProvider = GenericFamily._();

final class GenericProvider<FirstT, SecondT>
    extends $NotifierProvider<Generic<FirstT, SecondT>, int> {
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
  Generic<FirstT, SecondT> create() => Generic<FirstT, SecondT>();

  $R _captureGenerics<$R>($R Function<FirstT, SecondT>() cb) {
    return cb<FirstT, SecondT>();
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $overrideWithValue(value);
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

String _$genericHash() => r'12e53af45495abae2504a8e9aed4ec354813c2ff';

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
  Override overrideWith(
    Generic<FirstT, SecondT> Function<FirstT, SecondT>() create,
  ) => $FamilyOverride(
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

  /// {@macro riverpod.override_with_build}
  Override overrideWithBuild(
    int Function<FirstT, SecondT>(Ref ref, Generic<FirstT, SecondT> notifier)
    build,
  ) => $FamilyOverride(
    from: this,
    createElement: (pointer) {
      final provider = pointer.origin as GenericProvider;
      return provider._captureGenerics(<FirstT, SecondT>() {
        provider as GenericProvider<FirstT, SecondT>;
        return provider
            .$view(runNotifierBuildOverride: build<FirstT, SecondT>)
            .$createElement(pointer);
      });
    },
  );
}

abstract class _$Generic<FirstT, SecondT> extends $Notifier<int> {
  int build();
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
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(NoReturnType)
final noReturnTypeProvider = NoReturnTypeProvider._();

final class NoReturnTypeProvider
    extends $NotifierProvider<NoReturnType, dynamic> {
  NoReturnTypeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noReturnTypeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noReturnTypeHash();

  @$internal
  @override
  NoReturnType create() => NoReturnType();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(dynamic value) {
    return $overrideWithValue(value);
  }
}

String _$noReturnTypeHash() => r'ede1c44baa32e33c1c4695c5019f070012c5cbe1';

abstract class _$NoReturnType extends $Notifier<dynamic> {
  dynamic build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<dynamic, dynamic>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<dynamic, dynamic>,
              dynamic,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
