import 'package:riverpod/misc.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod/src/builder.dart';
import 'package:test/test.dart';

class _Notifier extends Notifier<int> {
  @override
  int build() => 0;
}

class _AsyncNotifier extends AsyncNotifier<int> {
  @override
  Future<int> build() async => 0;
}

class _StreamNotifier extends StreamNotifier<int> {
  @override
  Stream<int> build() => Stream.value(0);
}

void main() {
  group('forwards its parameters to the created provider', () {
    final dep = Provider((ref) => 0);
    final dependencies = [dep];
    Duration? retry(int retryCount, Object error) => null;

    // The created provider or family, by whether it should be auto-dispose.
    final cases = <String, (ProviderOrFamily, bool)>{
      // Provider
      'Provider.family': (
        Provider.family<int, int>(
          (ref, arg) => 0,
          name: 'name',
          dependencies: dependencies,
          retry: retry,
        ),
        false,
      ),
      'Provider.family(isAutoDispose: true)': (
        Provider.family<int, int>(
          (ref, arg) => 0,
          name: 'name',
          dependencies: dependencies,
          retry: retry,
          isAutoDispose: true,
        ),
        true,
      ),
      'Provider.autoDispose': (
        Provider.autoDispose<int>(
          (ref) => 0,
          name: 'name',
          dependencies: dependencies,
          retry: retry,
        ),
        true,
      ),
      'Provider.autoDispose.family': (
        Provider.autoDispose.family<int, int>(
          (ref, arg) => 0,
          name: 'name',
          dependencies: dependencies,
          retry: retry,
        ),
        true,
      ),
      // FutureProvider
      'FutureProvider.family': (
        FutureProvider.family<int, int>(
          (ref, arg) => 0,
          name: 'name',
          dependencies: dependencies,
          retry: retry,
        ),
        false,
      ),
      'FutureProvider.family(isAutoDispose: true)': (
        FutureProvider.family<int, int>(
          (ref, arg) => 0,
          name: 'name',
          dependencies: dependencies,
          retry: retry,
          isAutoDispose: true,
        ),
        true,
      ),
      'FutureProvider.autoDispose': (
        FutureProvider.autoDispose<int>(
          (ref) => 0,
          name: 'name',
          dependencies: dependencies,
          retry: retry,
        ),
        true,
      ),
      'FutureProvider.autoDispose.family': (
        FutureProvider.autoDispose.family<int, int>(
          (ref, arg) => 0,
          name: 'name',
          dependencies: dependencies,
          retry: retry,
        ),
        true,
      ),
      // StreamProvider
      'StreamProvider.family': (
        StreamProvider.family<int, int>(
          (ref, arg) => Stream.value(0),
          name: 'name',
          dependencies: dependencies,
          retry: retry,
        ),
        false,
      ),
      'StreamProvider.family(isAutoDispose: true)': (
        StreamProvider.family<int, int>(
          (ref, arg) => Stream.value(0),
          name: 'name',
          dependencies: dependencies,
          retry: retry,
          isAutoDispose: true,
        ),
        true,
      ),
      'StreamProvider.autoDispose': (
        StreamProvider.autoDispose<int>(
          (ref) => Stream.value(0),
          name: 'name',
          dependencies: dependencies,
          retry: retry,
        ),
        true,
      ),
      'StreamProvider.autoDispose.family': (
        StreamProvider.autoDispose.family<int, int>(
          (ref, arg) => Stream.value(0),
          name: 'name',
          dependencies: dependencies,
          retry: retry,
        ),
        true,
      ),
      // NotifierProvider
      'NotifierProvider.family': (
        NotifierProvider.family<_Notifier, int, int>(
          (arg) => _Notifier(),
          name: 'name',
          dependencies: dependencies,
          retry: retry,
        ),
        false,
      ),
      'NotifierProvider.family(isAutoDispose: true)': (
        NotifierProvider.family<_Notifier, int, int>(
          (arg) => _Notifier(),
          name: 'name',
          dependencies: dependencies,
          retry: retry,
          isAutoDispose: true,
        ),
        true,
      ),
      'NotifierProvider.autoDispose': (
        NotifierProvider.autoDispose<_Notifier, int>(
          _Notifier.new,
          name: 'name',
          dependencies: dependencies,
          retry: retry,
        ),
        true,
      ),
      'NotifierProvider.autoDispose.family': (
        NotifierProvider.autoDispose.family<_Notifier, int, int>(
          (arg) => _Notifier(),
          name: 'name',
          dependencies: dependencies,
          retry: retry,
        ),
        true,
      ),
      // AsyncNotifierProvider
      'AsyncNotifierProvider.family': (
        AsyncNotifierProvider.family<_AsyncNotifier, int, int>(
          (arg) => _AsyncNotifier(),
          name: 'name',
          dependencies: dependencies,
          retry: retry,
        ),
        false,
      ),
      'AsyncNotifierProvider.family(isAutoDispose: true)': (
        AsyncNotifierProvider.family<_AsyncNotifier, int, int>(
          (arg) => _AsyncNotifier(),
          name: 'name',
          dependencies: dependencies,
          retry: retry,
          isAutoDispose: true,
        ),
        true,
      ),
      'AsyncNotifierProvider.autoDispose': (
        AsyncNotifierProvider.autoDispose<_AsyncNotifier, int>(
          _AsyncNotifier.new,
          name: 'name',
          dependencies: dependencies,
          retry: retry,
        ),
        true,
      ),
      'AsyncNotifierProvider.autoDispose.family': (
        AsyncNotifierProvider.autoDispose.family<_AsyncNotifier, int, int>(
          (arg) => _AsyncNotifier(),
          name: 'name',
          dependencies: dependencies,
          retry: retry,
        ),
        true,
      ),
      // StreamNotifierProvider
      'StreamNotifierProvider.family': (
        StreamNotifierProvider.family<_StreamNotifier, int, int>(
          (arg) => _StreamNotifier(),
          name: 'name',
          dependencies: dependencies,
          retry: retry,
        ),
        false,
      ),
      'StreamNotifierProvider.family(isAutoDispose: true)': (
        StreamNotifierProvider.family<_StreamNotifier, int, int>(
          (arg) => _StreamNotifier(),
          name: 'name',
          dependencies: dependencies,
          retry: retry,
          isAutoDispose: true,
        ),
        true,
      ),
      'StreamNotifierProvider.autoDispose': (
        StreamNotifierProvider.autoDispose<_StreamNotifier, int>(
          _StreamNotifier.new,
          name: 'name',
          dependencies: dependencies,
          retry: retry,
        ),
        true,
      ),
      'StreamNotifierProvider.autoDispose.family': (
        StreamNotifierProvider.autoDispose.family<_StreamNotifier, int, int>(
          (arg) => _StreamNotifier(),
          name: 'name',
          dependencies: dependencies,
          retry: retry,
        ),
        true,
      ),
    };

    for (final MapEntry(key: description, value: (provider, isAutoDispose))
        in cases.entries) {
      test(description, () {
        expect(provider.name, 'name');
        expect(provider.dependencies, dependencies);
        expect(provider.retry, retry);
        expect(provider.isAutoDispose, isAutoDispose);
      });
    }
  });

  test('.family.autoDispose is .autoDispose.family', () {
    expect(Provider.family.autoDispose, Provider.autoDispose.family);
    expect(
      FutureProvider.family.autoDispose,
      FutureProvider.autoDispose.family,
    );
    expect(
      StreamProvider.family.autoDispose,
      StreamProvider.autoDispose.family,
    );
    expect(
      NotifierProvider.family.autoDispose,
      NotifierProvider.autoDispose.family,
    );
    expect(
      AsyncNotifierProvider.family.autoDispose,
      AsyncNotifierProvider.autoDispose.family,
    );
    expect(
      StreamNotifierProvider.family.autoDispose,
      StreamNotifierProvider.autoDispose.family,
    );
  });

  test('FutureProvider', () {
    FutureProviderFamilyBuilder();
    AutoDisposeFutureProviderBuilder();
    AutoDisposeFutureProviderFamilyBuilder();

    expect(FutureProvider.family, const FutureProviderFamilyBuilder());
    expect(
      FutureProvider.autoDispose,
      const AutoDisposeFutureProviderBuilder(),
    );
    expect(
      FutureProvider.autoDispose.family,
      FutureProvider.family.autoDispose,
    );
    expect(
      FutureProvider((ref) async => 42, name: 'foo'),
      isA<FutureProvider<int>>().having((s) => s.name, 'name', 'foo'),
    );
  });

  test('StreamProvider', () {
    StreamProviderFamilyBuilder();
    AutoDisposeStreamProviderBuilder();
    AutoDisposeStreamProviderFamilyBuilder();

    expect(StreamProvider.family, const StreamProviderFamilyBuilder());
    expect(
      StreamProvider.autoDispose,
      const AutoDisposeStreamProviderBuilder(),
    );
    expect(
      StreamProvider.autoDispose.family,
      StreamProvider.family.autoDispose,
    );
    expect(
      StreamProvider((ref) => Stream.value(42), name: 'foo'),
      isA<StreamProvider<int>>().having((s) => s.name, 'name', 'foo'),
    );
  });

  test('Provider', () {
    ProviderFamilyBuilder();
    AutoDisposeProviderBuilder();
    AutoDisposeProviderFamilyBuilder();

    expect(Provider.family, const ProviderFamilyBuilder());
    expect(Provider.autoDispose, const AutoDisposeProviderBuilder());
    expect(Provider.autoDispose.family, Provider.family.autoDispose);
    expect(
      Provider((ref) => 42, name: 'foo'),
      isA<Provider<int>>().having((s) => s.name, 'name', 'foo'),
    );
  });
}
