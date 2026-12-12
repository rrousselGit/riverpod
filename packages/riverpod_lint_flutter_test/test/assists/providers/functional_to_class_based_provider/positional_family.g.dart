// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'positional_family.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(positionalFamily)
final positionalFamilyProvider = PositionalFamilyFamily._();

final class PositionalFamilyProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  PositionalFamilyProvider._({
    required PositionalFamilyFamily super.from,
    required (int, String) super.argument,
  }) : super(
         retry: null,
         name: r'positionalFamilyProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$positionalFamilyHash();

  @override
  String toString() {
    return r'positionalFamilyProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    final argument = this.argument as (int, String);
    return positionalFamily(ref, argument.$1, argument.$2);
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
    return other is PositionalFamilyProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$positionalFamilyHash() => r'40d2ded09fbc0b96393871b9561a94404ea9bed5';

final class PositionalFamilyFamily extends $Family
    with $FunctionalFamilyOverride<int, (int, String)> {
  PositionalFamilyFamily._()
    : super(
        retry: null,
        name: r'positionalFamilyProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PositionalFamilyProvider call(int a, [String b = '42']) =>
      PositionalFamilyProvider._(argument: (a, b), from: this);

  @override
  String toString() => r'positionalFamilyProvider';
}
