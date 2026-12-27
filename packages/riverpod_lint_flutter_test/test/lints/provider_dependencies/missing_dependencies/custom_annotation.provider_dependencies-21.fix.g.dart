// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custom_annotation.provider_dependencies-21.fix.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(customAnnotation)
final customAnnotationProvider = CustomAnnotationProvider._();

final class CustomAnnotationProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  CustomAnnotationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'customAnnotationProvider',
        isAutoDispose: true,
        dependencies: <ProviderOrFamily>[depProvider],
        $allTransitiveDependencies: <ProviderOrFamily>[
          CustomAnnotationProvider.$allTransitiveDependencies0,
        ],
      );

  static final $allTransitiveDependencies0 = depProvider;

  @override
  String debugGetCreateSourceHash() => _$customAnnotationHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return customAnnotation(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$customAnnotationHash() => r'f147fd1255e6f1767d9318df7808ec9b6200fda4';
