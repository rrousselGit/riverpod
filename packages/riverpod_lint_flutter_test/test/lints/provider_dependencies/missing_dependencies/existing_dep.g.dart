// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'existing_dep.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(existingDep)
final existingDepProvider = ExistingDepProvider._();

final class ExistingDepProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  ExistingDepProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'existingDepProvider',
        isAutoDispose: true,
        dependencies: <ProviderOrFamily>[],
        $allTransitiveDependencies: <ProviderOrFamily>[],
      );

  @override
  String debugGetCreateSourceHash() => _$existingDepHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return existingDep(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$existingDepHash() => r'73e7e1a0d4c2ae07ed03fb248408c3d82fe85554';
