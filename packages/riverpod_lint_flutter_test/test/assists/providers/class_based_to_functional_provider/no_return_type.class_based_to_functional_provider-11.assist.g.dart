// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'no_return_type.class_based_to_functional_provider-11.assist.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(noReturnType)
final noReturnTypeProvider = NoReturnTypeProvider._();

final class NoReturnTypeProvider
    extends $FunctionalProvider<dynamic, dynamic, dynamic>
    with $Provider<dynamic> {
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
  $ProviderElement<dynamic> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  dynamic create(Ref ref) {
    return noReturnType(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(dynamic value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<dynamic>(value),
    );
  }
}

String _$noReturnTypeHash() => r'1a2c06e7fd31d4dec628bb369492a0e44361f794';
