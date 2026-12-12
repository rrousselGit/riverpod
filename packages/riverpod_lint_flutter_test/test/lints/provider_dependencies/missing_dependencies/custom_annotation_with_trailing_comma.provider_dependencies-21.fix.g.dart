// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custom_annotation_with_trailing_comma.provider_dependencies-21.fix.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(customAnnotationWithTrailingComma)
final customAnnotationWithTrailingCommaProvider =
    CustomAnnotationWithTrailingCommaProvider._();

final class CustomAnnotationWithTrailingCommaProvider
    extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  CustomAnnotationWithTrailingCommaProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'customAnnotationWithTrailingCommaProvider',
        isAutoDispose: true,
        dependencies: <ProviderOrFamily>[depProvider],
        $allTransitiveDependencies: <ProviderOrFamily>[
          CustomAnnotationWithTrailingCommaProvider.$allTransitiveDependencies0,
        ],
      );

  static final $allTransitiveDependencies0 = depProvider;

  @override
  String debugGetCreateSourceHash() =>
      _$customAnnotationWithTrailingCommaHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return customAnnotationWithTrailingComma(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$customAnnotationWithTrailingCommaHash() =>
    r'02fe3fbd2b2e319ddf2d8b4b2197f2e0c7a0478f';
