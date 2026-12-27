// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_with_dart_doc.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Random doc to test that identifiers in docs don't trigger the lint.
/// [dep], [DepWidget], [depProvider]

@ProviderFor(providerWithDartDoc)
final providerWithDartDocProvider = ProviderWithDartDocProvider._();

/// Random doc to test that identifiers in docs don't trigger the lint.
/// [dep], [DepWidget], [depProvider]

final class ProviderWithDartDocProvider
    extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// Random doc to test that identifiers in docs don't trigger the lint.
  /// [dep], [DepWidget], [depProvider]
  ProviderWithDartDocProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'providerWithDartDocProvider',
        isAutoDispose: true,
        dependencies: <ProviderOrFamily>[],
        $allTransitiveDependencies: <ProviderOrFamily>[],
      );

  @override
  String debugGetCreateSourceHash() => _$providerWithDartDocHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return providerWithDartDoc(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$providerWithDartDocHash() =>
    r'aeb5735ad2dbe1d0b41a529828f9bb2c915071b6';
