// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'record.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(functional)
final functionalProvider = FunctionalFamily._();

final class FunctionalProvider
    extends $FunctionalProvider<(int,), (int,), (int,)>
    with $Provider<(int,)> {
  FunctionalProvider._({
    required FunctionalFamily super.from,
    required (String,) super.argument,
  }) : super(
         retry: null,
         name: r'functionalProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$functionalHash();

  @override
  String toString() {
    return r'functionalProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<(int,)> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  (int,) create(Ref ref) {
    final argument = this.argument as (String,);
    return functional(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue((int,) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<(int,)>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is FunctionalProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$functionalHash() => r'ae8c0b286d26f52d8655572e5d1c0f089426cc9a';

final class FunctionalFamily extends $Family
    with $FunctionalFamilyOverride<(int,), (String,)> {
  FunctionalFamily._()
    : super(
        retry: null,
        name: r'functionalProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FunctionalProvider call((String,) arg) =>
      FunctionalProvider._(argument: arg, from: this);

  @override
  String toString() => r'functionalProvider';
}

@ProviderFor(Class)
final classProvider = ClassFamily._();

final class ClassProvider extends $NotifierProvider<Class, (String,)> {
  ClassProvider._({
    required ClassFamily super.from,
    required (String,) super.argument,
  }) : super(
         retry: null,
         name: r'classProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$classHash();

  @override
  String toString() {
    return r'classProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  Class create() => Class();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue((String,) value) {
    return $overrideWithValue(value);
  }

  @override
  bool operator ==(Object other) {
    return other is ClassProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$classHash() => r'70c009a9799af21bd814bb0212fb1f122f0595ab';

final class ClassFamily extends $Family
    with
        $ClassFamilyOverride<
          Class,
          (String,),
          (String,),
          (String,),
          (String,)
        > {
  ClassFamily._()
    : super(
        retry: null,
        name: r'classProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ClassProvider call((String,) arg) =>
      ClassProvider._(argument: arg, from: this);

  @override
  String toString() => r'classProvider';
}

abstract class _$Class extends $Notifier<(String,)> {
  late final _$args = ref.$arg as (String,);
  (String,) get arg => _$args;

  (String,) build((String,) arg);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<(String,), (String,)>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<(String,), (String,)>,
              (String,),
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

@ProviderFor(functionalAsync)
final functionalAsyncProvider = FunctionalAsyncFamily._();

final class FunctionalAsyncProvider
    extends $FunctionalProvider<AsyncValue<(int,)>, (int,), FutureOr<(int,)>>
    with $FutureModifier<(int,)>, $FutureProvider<(int,)> {
  FunctionalAsyncProvider._({
    required FunctionalAsyncFamily super.from,
    required (String,) super.argument,
  }) : super(
         retry: null,
         name: r'functionalAsyncProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$functionalAsyncHash();

  @override
  String toString() {
    return r'functionalAsyncProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<(int,)> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<(int,)> create(Ref ref) {
    final argument = this.argument as (String,);
    return functionalAsync(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is FunctionalAsyncProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$functionalAsyncHash() => r'beb9080792dd5718e15f5a99e6e46be844701bb3';

final class FunctionalAsyncFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<(int,)>, (String,)> {
  FunctionalAsyncFamily._()
    : super(
        retry: null,
        name: r'functionalAsyncProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FunctionalAsyncProvider call((String,) arg) =>
      FunctionalAsyncProvider._(argument: arg, from: this);

  @override
  String toString() => r'functionalAsyncProvider';
}

@ProviderFor(ClassAsync)
final classAsyncProvider = ClassAsyncFamily._();

final class ClassAsyncProvider
    extends $AsyncNotifierProvider<ClassAsync, (String,)> {
  ClassAsyncProvider._({
    required ClassAsyncFamily super.from,
    required (String,) super.argument,
  }) : super(
         retry: null,
         name: r'classAsyncProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$classAsyncHash();

  @override
  String toString() {
    return r'classAsyncProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ClassAsync create() => ClassAsync();

  @override
  bool operator ==(Object other) {
    return other is ClassAsyncProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$classAsyncHash() => r'202152c5d5d5238aac090c6cbee1f6cce62f497e';

final class ClassAsyncFamily extends $Family
    with
        $ClassFamilyOverride<
          ClassAsync,
          AsyncValue<(String,)>,
          (String,),
          FutureOr<(String,)>,
          (String,)
        > {
  ClassAsyncFamily._()
    : super(
        retry: null,
        name: r'classAsyncProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ClassAsyncProvider call((String,) arg) =>
      ClassAsyncProvider._(argument: arg, from: this);

  @override
  String toString() => r'classAsyncProvider';
}

abstract class _$ClassAsync extends $AsyncNotifier<(String,)> {
  late final _$args = ref.$arg as (String,);
  (String,) get arg => _$args;

  FutureOr<(String,)> build((String,) arg);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<(String,)>, (String,)>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<(String,)>, (String,)>,
              AsyncValue<(String,)>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

@ProviderFor(functionalStream)
final functionalStreamProvider = FunctionalStreamFamily._();

final class FunctionalStreamProvider
    extends $FunctionalProvider<AsyncValue<(int,)>, (int,), Stream<(int,)>>
    with $FutureModifier<(int,)>, $StreamProvider<(int,)> {
  FunctionalStreamProvider._({
    required FunctionalStreamFamily super.from,
    required (String,) super.argument,
  }) : super(
         retry: null,
         name: r'functionalStreamProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$functionalStreamHash();

  @override
  String toString() {
    return r'functionalStreamProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<(int,)> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<(int,)> create(Ref ref) {
    final argument = this.argument as (String,);
    return functionalStream(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is FunctionalStreamProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$functionalStreamHash() => r'79c5860e9515871cf57f462dd8fb7a6a7d426275';

final class FunctionalStreamFamily extends $Family
    with $FunctionalFamilyOverride<Stream<(int,)>, (String,)> {
  FunctionalStreamFamily._()
    : super(
        retry: null,
        name: r'functionalStreamProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FunctionalStreamProvider call((String,) arg) =>
      FunctionalStreamProvider._(argument: arg, from: this);

  @override
  String toString() => r'functionalStreamProvider';
}

@ProviderFor(ClassStream)
final classStreamProvider = ClassStreamFamily._();

final class ClassStreamProvider
    extends $StreamNotifierProvider<ClassStream, (String,)> {
  ClassStreamProvider._({
    required ClassStreamFamily super.from,
    required (String,) super.argument,
  }) : super(
         retry: null,
         name: r'classStreamProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$classStreamHash();

  @override
  String toString() {
    return r'classStreamProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ClassStream create() => ClassStream();

  @override
  bool operator ==(Object other) {
    return other is ClassStreamProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$classStreamHash() => r'dfc38f51e4925316befb5fc68bb0d4229aada2bb';

final class ClassStreamFamily extends $Family
    with
        $ClassFamilyOverride<
          ClassStream,
          AsyncValue<(String,)>,
          (String,),
          Stream<(String,)>,
          (String,)
        > {
  ClassStreamFamily._()
    : super(
        retry: null,
        name: r'classStreamProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ClassStreamProvider call((String,) arg) =>
      ClassStreamProvider._(argument: arg, from: this);

  @override
  String toString() => r'classStreamProvider';
}

abstract class _$ClassStream extends $StreamNotifier<(String,)> {
  late final _$args = ref.$arg as (String,);
  (String,) get arg => _$args;

  Stream<(String,)> build((String,) arg);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<(String,)>, (String,)>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<(String,)>, (String,)>,
              AsyncValue<(String,)>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
