// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'multiple_deps.provider_dependencies-23.fix.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(multipleDeps)
final multipleDepsProvider = MultipleDepsProvider._();

final class MultipleDepsProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  MultipleDepsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'multipleDepsProvider',
        isAutoDispose: true,
        dependencies: <ProviderOrFamily>[depProvider, dep2Provider],
        $allTransitiveDependencies: <ProviderOrFamily>[
          MultipleDepsProvider.$allTransitiveDependencies0,
          MultipleDepsProvider.$allTransitiveDependencies1,
        ],
      );

  static final $allTransitiveDependencies0 = depProvider;
  static final $allTransitiveDependencies1 = dep2Provider;

  @override
  String debugGetCreateSourceHash() => _$multipleDepsHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return multipleDeps(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$multipleDepsHash() => r'e1303e648d71784d35399391ca2780bce671a61a';
