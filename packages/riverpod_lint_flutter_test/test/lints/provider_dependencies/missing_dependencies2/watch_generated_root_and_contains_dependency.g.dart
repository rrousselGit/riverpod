// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'watch_generated_root_and_contains_dependency.dart';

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

@ProviderFor(watchGeneratedRootAndContainsDependency)
final watchGeneratedRootAndContainsDependencyProvider =
    WatchGeneratedRootAndContainsDependencyProvider._();

final class WatchGeneratedRootAndContainsDependencyProvider
    extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  WatchGeneratedRootAndContainsDependencyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'watchGeneratedRootAndContainsDependencyProvider',
        isAutoDispose: true,
        dependencies: <ProviderOrFamily>[generatedRootProvider],
        $allTransitiveDependencies: <ProviderOrFamily>[
          WatchGeneratedRootAndContainsDependencyProvider
              .$allTransitiveDependencies0,
        ],
      );

  static final $allTransitiveDependencies0 = generatedRootProvider;

  @override
  String debugGetCreateSourceHash() =>
      _$watchGeneratedRootAndContainsDependencyHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return watchGeneratedRootAndContainsDependency(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$watchGeneratedRootAndContainsDependencyHash() =>
    r'780392b647f1606186ee0f70c81dd5b03f506284';
