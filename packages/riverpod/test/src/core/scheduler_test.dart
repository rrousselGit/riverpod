import 'package:mockito/mockito.dart';
import 'package:riverpod/src/internals.dart';
import 'package:test/test.dart';

import '../utils.dart';

/// A [Vsync] that runs nothing by itself: tests call the tasks.
final class _ManualVsync implements Vsync {
  Task? refreshTask;
  Task? disposeTask;
  int refreshCancelCount = 0;
  int disposeCancelCount = 0;

  @override
  void Function()? scheduleRefresh(Task task) {
    refreshTask = task;
    return () => refreshCancelCount++;
  }

  @override
  void Function()? scheduleDispose(Task task) {
    disposeTask = task;
    return () => disposeCancelCount++;
  }
}

void main() {
  group('Task', () {
    test('runs its callback once', () {
      var callCount = 0;
      final task = Task(() => callCount++);

      expect(task.completed, false);

      task();

      expect(task.completed, true);
      expect(callCount, 1);

      task();

      expect(callCount, 1);
    });
  });

  group('ProviderScheduler', () {
    test('pendingFuture completes once the pending task ran', () async {
      final container = ProviderContainer.test();
      var buildCount = 0;
      final provider = Provider((ref) => buildCount++);
      container.listen(provider, (_, _) {});

      expect(container.scheduler.pendingFuture, null);

      container.invalidate(provider);

      expect(buildCount, 1);
      await container.scheduler.pendingFuture;

      expect(buildCount, 2);
      expect(container.scheduler.pendingFuture, null);
    });

    test('does not refresh providers that are no longer listened to', () async {
      final container = ProviderContainer.test();
      var buildCount = 0;
      final provider = Provider((ref) => buildCount++);
      final sub = container.listen(provider, (_, _) {});

      container.invalidate(provider);
      sub.close();
      await container.pump();

      expect(buildCount, 1);
    });

    group('with vsyncs', () {
      test('schedules refreshes on every vsync, and runs them once', () {
        final container = ProviderContainer.test();
        final vsync = _ManualVsync();
        final vsync2 = _ManualVsync();
        container.scheduler.flutterVsyncs.addAll([vsync, vsync2]);
        var buildCount = 0;
        final provider = Provider((ref) => buildCount++);
        container.listen(provider, (_, _) {});

        container.invalidate(provider);

        expect(vsync.refreshTask, isNotNull);
        expect(vsync2.refreshTask, same(vsync.refreshTask));
        expect(vsync.disposeTask, null);
        expect(vsync2.disposeTask, null);
        expect(buildCount, 1);

        vsync.refreshTask!();

        expect(buildCount, 2);
        // Running the task cancels what was scheduled on all vsyncs.
        expect(vsync.refreshCancelCount, 1);
        expect(vsync2.refreshCancelCount, 1);

        vsync2.refreshTask!();

        expect(buildCount, 2);
      });

      test('schedules disposes with scheduleDispose', () {
        final container = ProviderContainer.test();
        final vsync = _ManualVsync();
        container.scheduler.flutterVsyncs.add(vsync);
        final onDispose = OnDisposeMock();
        final provider = Provider.autoDispose((ref) {
          ref.onDispose(onDispose.call);
          return 0;
        });

        container.read(provider);

        expect(vsync.refreshTask, null);
        expect(vsync.disposeTask, isNotNull);
        verifyZeroInteractions(onDispose);

        vsync.disposeTask!();

        verifyOnly(onDispose, onDispose());
        expect(container.exists(provider), false);
      });

      test('reschedules a pending dispose as a refresh '
          'when a provider needs to rebuild', () {
        final container = ProviderContainer.test();
        final vsync = _ManualVsync();
        container.scheduler.flutterVsyncs.add(vsync);
        final autoDispose = Provider.autoDispose((ref) => 0);
        var buildCount = 0;
        final provider = Provider((ref) => buildCount++);
        container.listen(provider, (_, _) {});

        container.read(autoDispose);
        final disposeTask = vsync.disposeTask;

        expect(disposeTask, isNotNull);
        expect(vsync.refreshTask, null);

        container.invalidate(provider);

        // The same task, now waiting for the refresh instead.
        expect(vsync.disposeCancelCount, 1);
        expect(vsync.refreshTask, same(disposeTask));

        // Scheduling more refreshes does not reschedule again.
        container.invalidate(provider);

        expect(vsync.disposeCancelCount, 1);
        expect(vsync.refreshCancelCount, 0);

        vsync.refreshTask!();

        expect(buildCount, 2);
        expect(container.exists(autoDispose), false);
      });

      test('keeps a pending refresh when a provider needs to be disposed', () {
        final container = ProviderContainer.test();
        final vsync = _ManualVsync();
        container.scheduler.flutterVsyncs.add(vsync);
        final autoDispose = Provider.autoDispose((ref) => 0);
        final provider = Provider((ref) => 0);
        container.listen(provider, (_, _) {});

        container.invalidate(provider);
        container.read(autoDispose);

        expect(vsync.refreshCancelCount, 0);
        expect(vsync.disposeTask, null);

        vsync.refreshTask!();

        expect(container.exists(autoDispose), false);
      });
    });

    group('dispose', () {
      test('completes pendingFuture and cancels the pending task', () async {
        final container = ProviderContainer();
        final vsync = _ManualVsync();
        container.scheduler.flutterVsyncs.add(vsync);
        var buildCount = 0;
        final provider = Provider((ref) => buildCount++);
        container.listen(provider, (_, _) {});

        container.invalidate(provider);
        final pendingFuture = container.scheduler.pendingFuture;

        container.dispose();

        await pendingFuture;
        expect(container.scheduler.pendingFuture, null);
        expect(vsync.refreshCancelCount, 1);

        // A vsync that cannot cancel may still run the task.
        vsync.refreshTask!();

        expect(buildCount, 1);
      });
    });

    test('clears the state of an unused provider that has weak listeners, '
        'without removing it', () async {
      final container = ProviderContainer.test();
      final onDispose = OnDisposeMock();
      var buildCount = 0;
      final provider = Provider.autoDispose((ref) {
        ref.onDispose(onDispose.call);
        return buildCount++;
      });
      final sub = container.listen(provider, (_, _) {}, weak: true);

      expect(container.read(provider), 0);
      await container.pump();

      verifyOnly(onDispose, onDispose());
      expect(container.read(provider), 1);
      sub.close();
    });

    test('does not dispose providers that have a keepAlive link', () async {
      final container = ProviderContainer.test();
      late KeepAliveLink link;
      final provider = Provider.autoDispose((ref) {
        link = ref.keepAlive();
        return 0;
      });

      container.read(provider);
      await container.pump();

      expect(container.exists(provider), true);

      link.close();
      await container.pump();

      expect(container.exists(provider), false);
    });

    test('does not dispose the new element of a provider when its previous '
        'element was scheduled twice (#4806)', () async {
      final container = ProviderContainer.test();
      final provider = Provider.autoDispose((ref) => 0);
      ProviderSubscription<int>? sub;
      final other = Provider.autoDispose((ref) {
        ref.onDispose(() => sub = container.listen(provider, (_, _) {}));
        return 0;
      });

      // Dispose queue: [provider, other, provider]
      container.read(provider);
      container.read(other);
      container.read(provider);
      await container.pump();

      expect(sub!.closed, false);
      expect(sub!.read(), 0);
    });
  });
}
