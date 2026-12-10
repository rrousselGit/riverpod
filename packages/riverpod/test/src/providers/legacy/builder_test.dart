import 'package:riverpod/legacy.dart';
import 'package:riverpod/misc.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod/src/providers/legacy/builder.dart';
import 'package:test/test.dart';

void main() {
  group('forwards its parameters to the created provider', () {
    final dep = Provider((ref) => 0);
    final dependencies = [dep];
    Duration? retry(int retryCount, Object error) => null;

    // The created provider or family, by whether it should be auto-dispose.
    final cases = <String, (ProviderOrFamily, bool)>{
      // StateProvider
      'StateProvider.family': (
        StateProvider.family<int, int>(
          (ref, arg) => 0,
          name: 'name',
          dependencies: dependencies,
          retry: retry,
        ),
        false,
      ),
      'StateProvider.family(isAutoDispose: true)': (
        StateProvider.family<int, int>(
          (ref, arg) => 0,
          name: 'name',
          dependencies: dependencies,
          retry: retry,
          isAutoDispose: true,
        ),
        true,
      ),
      'StateProvider.autoDispose': (
        StateProvider.autoDispose<int>(
          (ref) => 0,
          name: 'name',
          dependencies: dependencies,
          retry: retry,
        ),
        true,
      ),
      'StateProvider.autoDispose.family': (
        StateProvider.autoDispose.family<int, int>(
          (ref, arg) => 0,
          name: 'name',
          dependencies: dependencies,
          retry: retry,
        ),
        true,
      ),
      // StateNotifierProvider
      'StateNotifierProvider.family': (
        StateNotifierProvider.family<StateController<int>, int, int>(
          (ref, arg) => StateController(0),
          name: 'name',
          dependencies: dependencies,
          retry: retry,
        ),
        false,
      ),
      'StateNotifierProvider.family(isAutoDispose: true)': (
        StateNotifierProvider.family<StateController<int>, int, int>(
          (ref, arg) => StateController(0),
          name: 'name',
          dependencies: dependencies,
          retry: retry,
          isAutoDispose: true,
        ),
        true,
      ),
      'StateNotifierProvider.autoDispose': (
        StateNotifierProvider.autoDispose<StateController<int>, int>(
          (ref) => StateController(0),
          name: 'name',
          dependencies: dependencies,
          retry: retry,
        ),
        true,
      ),
      'StateNotifierProvider.autoDispose.family': (
        StateNotifierProvider.autoDispose
            .family<StateController<int>, int, int>(
              (ref, arg) => StateController(0),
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
    expect(StateProvider.family.autoDispose, StateProvider.autoDispose.family);
    expect(
      StateNotifierProvider.family.autoDispose,
      StateNotifierProvider.autoDispose.family,
    );
  });

  test('StateNotifierProvider', () {
    // Tear-offs call the constructors at runtime, which const invocations
    // would not, for the sake of coverage.
    for (final constructor in <Object Function()>[
      StateNotifierProviderFamilyBuilder.new,
      AutoDisposeStateNotifierProviderBuilder.new,
      AutoDisposeStateNotifierProviderFamilyBuilder.new,
    ]) {
      constructor();
    }

    expect(
      StateNotifierProvider.family,
      const StateNotifierProviderFamilyBuilder(),
    );
    expect(
      StateNotifierProvider.autoDispose,
      const AutoDisposeStateNotifierProviderBuilder(),
    );
    expect(
      StateNotifierProvider.autoDispose.family,
      StateNotifierProvider.family.autoDispose,
    );
    expect(
      StateNotifierProvider<StateController<int>, int>(
        (ref) => StateController(42),
        name: 'foo',
      ),
      isA<StateNotifierProvider<StateController<int>, int>>().having(
        (s) => s.name,
        'name',
        'foo',
      ),
    );
  });

  test('StateProvider', () {
    // See the StateNotifierProvider test.
    for (final constructor in <Object Function()>[
      StateProviderFamilyBuilder.new,
    ]) {
      constructor();
    }

    expect(StateProvider.family, const StateProviderFamilyBuilder());
    expect(
      StateProvider((ref) => StateController(42), name: 'foo'),
      isA<StateProvider<StateController<int>>>().having(
        (s) => s.name,
        'name',
        'foo',
      ),
    );
  });
}
