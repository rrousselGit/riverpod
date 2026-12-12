// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plain_annotation.provider_dependencies-23.fix.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
////////////
// ignore: riverpod_lint/provider_dependencies

@ProviderFor(plainAnnotation)
final plainAnnotationProvider = PlainAnnotationProvider._();

////////////
// ignore: riverpod_lint/provider_dependencies

final class PlainAnnotationProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  ////////////
  // ignore: riverpod_lint/provider_dependencies
  PlainAnnotationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'plainAnnotationProvider',
        isAutoDispose: true,
        dependencies: <ProviderOrFamily>[depProvider],
        $allTransitiveDependencies: <ProviderOrFamily>[
          PlainAnnotationProvider.$allTransitiveDependencies0,
        ],
      );

  static final $allTransitiveDependencies0 = depProvider;

  @override
  String debugGetCreateSourceHash() => _$plainAnnotationHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return plainAnnotation(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$plainAnnotationHash() => r'64e9e9de32cf7f3de9ea3645b395e0931ade972c';
