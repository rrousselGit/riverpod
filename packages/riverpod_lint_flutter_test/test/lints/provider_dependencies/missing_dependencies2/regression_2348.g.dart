// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'regression_2348.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(dep)
final depProvider = DepProvider._();

final class DepProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  DepProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'depProvider',
        isAutoDispose: true,
        dependencies: <ProviderOrFamily>[],
        $allTransitiveDependencies: <ProviderOrFamily>[],
      );

  @override
  String debugGetCreateSourceHash() => _$depHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return dep(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$depHash() => r'578a350a40cda46444ecd9fa3ea2fd7bd0994692';

@ProviderFor(generatedScoped)
final generatedScopedProvider = GeneratedScopedProvider._();

final class GeneratedScopedProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  GeneratedScopedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'generatedScopedProvider',
        isAutoDispose: true,
        dependencies: <ProviderOrFamily>[],
        $allTransitiveDependencies: <ProviderOrFamily>[],
      );

  @override
  String debugGetCreateSourceHash() => _$generatedScopedHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return generatedScoped(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$generatedScopedHash() => r'f8e5b6926ce13765c83dbb7f8c8458c9c5fe7d69';

@ProviderFor(generatedRoot)
final generatedRootProvider = GeneratedRootProvider._();

final class GeneratedRootProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  GeneratedRootProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'generatedRootProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$generatedRootHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return generatedRoot(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$generatedRootHash() => r'179253a56503f28bb616c602d8af9ad3b23d438f';

@ProviderFor(regression2348)
final regression2348Provider = Regression2348Provider._();

final class Regression2348Provider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  Regression2348Provider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'regression2348Provider',
        isAutoDispose: true,
        dependencies: <ProviderOrFamily>[generatedScopedProvider],
        $allTransitiveDependencies: <ProviderOrFamily>[
          Regression2348Provider.$allTransitiveDependencies0,
        ],
      );

  static final $allTransitiveDependencies0 = generatedScopedProvider;

  @override
  String debugGetCreateSourceHash() => _$regression2348Hash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return regression2348(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$regression2348Hash() => r'6ad005595ee202c8b0188562ed8c4a33d01260e2';
