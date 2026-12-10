import 'package:mockito/mockito.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod/src/internals.dart' show ContainerReadElement;
import 'package:test/test.dart';

import '../utils.dart';

void main() {
  group('ProviderElementProxy', () {
    test('implements ==/hashCode', () {
      final a = FutureProvider((ref) => 0);
      final b = FutureProvider((ref) => 0);

      expect(a.future, a.future);
      expect(a.future, isNot(b.future));

      expect(a.future.hashCode, a.future.hashCode);
      expect(a.future.hashCode, isNot(b.future.hashCode));
    });

    test('listening to the proxy initializes and listens to the provider', () {
      final container = ProviderContainer.test();
      var buildCount = 0;
      final provider = NotifierProvider<Counter, int>(() {
        buildCount++;
        return Counter();
      });

      final sub = container.listen(provider.notifier, (previous, next) {});

      expect(buildCount, 1);
      final element = container.readProviderElement(provider);
      expect(element.isActive, true);

      sub.close();

      expect(element.isActive, false);
    });

    test('notifies of changes to the proxied value, '
        'but not of changes to the state of the provider', () async {
      final container = ProviderContainer.test();
      final provider = FutureProvider((ref) async => 0);
      final listener = Listener<Future<int>>();

      final sub = container.listen(provider.future, listener.call);
      final future = sub.read();

      // The state goes from AsyncLoading to AsyncData, with the same future.
      await future;
      expect(container.read(provider), const AsyncData(0));

      verifyZeroInteractions(listener);

      container.invalidate(provider);
      await container.pump();

      final newFuture = sub.read();
      expect(newFuture, isNot(same(future)));
      verifyOnly(listener, listener(future, newFuture));
    });

    test('stops notifying once the subscription is closed', () async {
      final container = ProviderContainer.test();
      final provider = FutureProvider((ref) async => 0);
      final listener = Listener<Future<int>>();

      final sub = container.listen(provider.future, listener.call);
      // Keeps the provider alive and rebuilding.
      container.listen(provider, (previous, next) {});
      sub.close();

      container.invalidate(provider);
      await container.pump();

      verifyZeroInteractions(listener);
    });

    test('read rebuilds an outdated provider', () async {
      final container = ProviderContainer.test();
      var buildCount = 0;
      final provider = FutureProvider((ref) async => buildCount++);

      final sub = container.listen(provider.future, (previous, next) {});
      final future = sub.read();
      // A provider that is still loading would keep its future on rebuild.
      await future;

      container.invalidate(provider);

      expect(buildCount, 1);
      expect(sub.read(), isNot(same(future)));
      expect(buildCount, 2);
    });

    test('read throws if the proxied value is an error', () {
      final container = ProviderContainer.test();
      final provider = NotifierProvider<Counter, int>(
        () => throw StateError('error'),
      );

      final sub = container.listen(
        provider.notifier,
        (previous, next) {},
        onError: (error, stackTrace) {},
      );

      expect(sub.read, throwsProviderException(isStateError));
    });

    test('a weak listener does not initialize the provider', () {
      final container = ProviderContainer.test();
      var buildCount = 0;
      final provider = NotifierProvider<Counter, int>(() {
        buildCount++;
        return Counter();
      });

      container.listen(provider.notifier, (previous, next) {}, weak: true);

      expect(buildCount, 0);
    });
  });
}
