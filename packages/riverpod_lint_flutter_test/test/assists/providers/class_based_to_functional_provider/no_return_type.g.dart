// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'no_return_type.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(NoReturnType)
final noReturnTypeProvider = NoReturnTypeProvider._();

final class NoReturnTypeProvider
    extends $NotifierProvider<NoReturnType, dynamic> {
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
  NoReturnType create() => NoReturnType();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(dynamic value) {
    return $overrideWithValue(value);
  }
}

String _$noReturnTypeHash() => r'ede1c44baa32e33c1c4695c5019f070012c5cbe1';

abstract class _$NoReturnType extends $Notifier<dynamic> {
  dynamic build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<dynamic, dynamic>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<dynamic, dynamic>,
              dynamic,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
