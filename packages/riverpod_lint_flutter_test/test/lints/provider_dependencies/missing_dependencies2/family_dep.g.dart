// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'family_dep.dart';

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

@ProviderFor(familyDep)
final familyDepProvider = FamilyDepFamily._();

final class FamilyDepProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  FamilyDepProvider._({
    required FamilyDepFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'familyDepProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  static final $allTransitiveDependencies0 = depProvider;

  @override
  String debugGetCreateSourceHash() => _$familyDepHash();

  @override
  String toString() {
    return r'familyDepProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    final argument = this.argument as int;
    return familyDep(ref, argument);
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
    return other is FamilyDepProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$familyDepHash() => r'ed674a44492b3871b72b4fbc68180ea0839723e5';

final class FamilyDepFamily extends $Family
    with $FunctionalFamilyOverride<int, int> {
  FamilyDepFamily._()
    : super(
        retry: null,
        name: r'familyDepProvider',
        dependencies: <ProviderOrFamily>[depProvider],
        $allTransitiveDependencies: <ProviderOrFamily>[
          FamilyDepProvider.$allTransitiveDependencies0,
        ],
        isAutoDispose: true,
      );

  FamilyDepProvider call(int p) => FamilyDepProvider._(argument: p, from: this);

  @override
  String toString() => r'familyDepProvider';
}

@ProviderFor(familyDep2)
final familyDep2Provider = FamilyDep2Family._();

final class FamilyDep2Provider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  FamilyDep2Provider._({
    required FamilyDep2Family super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'familyDep2Provider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  static final $allTransitiveDependencies0 = familyDepProvider;
  static final $allTransitiveDependencies1 =
      FamilyDepProvider.$allTransitiveDependencies0;

  @override
  String debugGetCreateSourceHash() => _$familyDep2Hash();

  @override
  String toString() {
    return r'familyDep2Provider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    final argument = this.argument as int;
    return familyDep2(ref, argument);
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
    return other is FamilyDep2Provider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$familyDep2Hash() => r'ee9c96f7a1d65e1b66c29aa8d8c030146995504c';

final class FamilyDep2Family extends $Family
    with $FunctionalFamilyOverride<int, int> {
  FamilyDep2Family._()
    : super(
        retry: null,
        name: r'familyDep2Provider',
        dependencies: <ProviderOrFamily>[familyDepProvider],
        $allTransitiveDependencies: <ProviderOrFamily>[
          FamilyDep2Provider.$allTransitiveDependencies0,
          FamilyDep2Provider.$allTransitiveDependencies1,
        ],
        isAutoDispose: true,
      );

  FamilyDep2Provider call(int p) =>
      FamilyDep2Provider._(argument: p, from: this);

  @override
  String toString() => r'familyDep2Provider';
}
