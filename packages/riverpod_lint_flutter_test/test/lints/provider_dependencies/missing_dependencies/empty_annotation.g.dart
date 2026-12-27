// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'empty_annotation.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(emptyAnnotation)
final emptyAnnotationProvider = EmptyAnnotationProvider._();

final class EmptyAnnotationProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  EmptyAnnotationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'emptyAnnotationProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$emptyAnnotationHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return emptyAnnotation(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$emptyAnnotationHash() => r'f7faf0317ff1404eda7478020084faf94aa8c17a';
