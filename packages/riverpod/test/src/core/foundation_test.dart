import 'package:meta/meta.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod/src/internals.dart'
    show computeAllTransitiveDependencies, describeIdentity, shortHash;
import 'package:test/test.dart';

@immutable
class _Hash {
  const _Hash(this.hashCode);

  @override
  final int hashCode;

  @override
  bool operator ==(Object other) =>
      other is _Hash && other.hashCode == hashCode;
}

void main() {
  group('computeAllTransitiveDependencies', () {
    test('returns null if there are no dependencies', () {
      expect(computeAllTransitiveDependencies(null), null);
    });

    test('returns an empty set for an empty list', () {
      expect(computeAllTransitiveDependencies([]), isEmpty);
    });

    test('includes the dependencies of dependencies', () {
      final a = Provider((ref) => 0);
      final b = Provider((ref) => 0, dependencies: [a]);
      final c = Provider((ref) => 0, dependencies: [b]);
      final unrelated = Provider((ref) => 0, dependencies: const []);

      expect(computeAllTransitiveDependencies([c, unrelated]), {
        c,
        b,
        a,
        unrelated,
      });
    });

    test('includes a family and its dependencies', () {
      final a = Provider((ref) => 0);
      final family = Provider.family<int, int>(
        (ref, arg) => 0,
        dependencies: [a],
      );

      expect(computeAllTransitiveDependencies([family]), {family, a});
    });

    test(
      'includes the family of a provider, and the dependencies of that family',
      () {
        final a = Provider((ref) => 0);
        final family = Provider.family<int, int>(
          (ref, arg) => 0,
          dependencies: [a],
        );
        final familyWithoutDependencies = Provider.family<int, int>(
          (ref, arg) => 0,
        );

        expect(
          computeAllTransitiveDependencies([
            family(0),
            familyWithoutDependencies(0),
          ]),
          {
            family(0),
            family,
            a,
            familyWithoutDependencies(0),
            familyWithoutDependencies,
          },
        );
      },
    );

    test('supports dependencies listed multiple times', () {
      final a = Provider((ref) => 0);
      final b = Provider((ref) => 0, dependencies: [a]);
      final c = Provider((ref) => 0, dependencies: [a, b]);

      expect(computeAllTransitiveDependencies([c, b, a, c]), {c, b, a});
    });

    test('returns a set that cannot be modified', () {
      final a = Provider((ref) => 0);

      expect(
        () => computeAllTransitiveDependencies([])!.add(a),
        throwsUnsupportedError,
      );
    });
  });

  group('shortHash', () {
    test('is the hash code as 5 hexadecimal digits', () {
      expect(shortHash(_Hash(0xabcde)), 'abcde');
    });

    test('pads small hash codes with zeros', () {
      expect(shortHash(_Hash(0x1)), '00001');
    });

    test('only keeps the 20 least-significant bits', () {
      expect(shortHash(_Hash(0x12345678)), '45678');
    });
  });

  group('describeIdentity', () {
    test('is the runtime type followed by the short hash', () {
      expect(describeIdentity(_Hash(0x1)), '_Hash#00001');
    });

    test('supports null', () {
      expect(describeIdentity(null), 'Null#${shortHash(null)}');
    });
  });

  group('ProviderOrFamily', () {
    group('isAutoDispose', () {
      test('Defaults isAutoDispose to false', () {
        for (final builder in matrix) {
          expect(
            builder().isAutoDispose,
            isFalse,
            reason: '${builder().runtimeType}',
          );
        }
      });

      test('Can set isAutoDispose', () {
        for (final builder in matrix) {
          expect(
            builder(isAutoDispose: true).isAutoDispose,
            isTrue,
            reason: '${builder().runtimeType}',
          );
        }
      });
    });
  });
}

class Builder<FunctionT extends Function, ArgT> {
  Builder(this.ctor);

  final ArgT Function(FunctionT create, {bool isAutoDispose}) ctor;

  Factory<ArgT> build(FunctionT fn) {
    return ({Object isAutoDispose = const Object()}) {
      switch (isAutoDispose) {
        case const Object():
          return ctor(fn);
        case bool():
          return ctor(fn, isAutoDispose: isAutoDispose);
        default:
          throw ArgumentError('isAutoDispose must be a boolean');
      }
    };
  }
}

typedef Factory<CreatedT> = CreatedT Function({bool isAutoDispose});

final matrix = [
  // Functional
  Builder(Provider<Object?>.new).build((ref) => throw UnimplementedError()),
  Builder(
    Provider.family.call<Object?, Object?>,
  ).build((ref, arg) => throw UnimplementedError()),
  Builder(
    FutureProvider<Object?>.new,
  ).build((ref) => throw UnimplementedError()),
  Builder(
    FutureProvider.family.call<Object?, Object?>,
  ).build((ref, arg) => throw UnimplementedError()),
  Builder(
    StreamProvider<Object?>.new,
  ).build((ref) => throw UnimplementedError()),
  Builder(
    StreamProvider.family.call<Object?, Object?>,
  ).build((ref, arg) => throw UnimplementedError()),
  // Notifier
  Builder(
    NotifierProvider<Notifier<Object?>, Object?>.new,
  ).build(() => throw UnimplementedError()),
  Builder(
    NotifierProvider.family.call<Notifier<Object?>, Object?, Object?>,
  ).build((arg) => throw UnimplementedError()),
  Builder(
    AsyncNotifierProvider<AsyncNotifier<Object?>, Object?>.new,
  ).build(() => throw UnimplementedError()),
  Builder(
    AsyncNotifierProvider.family.call<AsyncNotifier<Object?>, Object?, Object?>,
  ).build((arg) => throw UnimplementedError()),
  Builder(
    StreamNotifierProvider<StreamNotifier<Object?>, Object?>.new,
  ).build(() => throw UnimplementedError()),
  Builder(
    StreamNotifierProvider
        .family
        .call<StreamNotifier<Object?>, Object?, Object?>,
  ).build((arg) => throw UnimplementedError()),
];
