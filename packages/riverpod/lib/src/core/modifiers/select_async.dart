part of '../../framework.dart';

/// An internal class for `ProviderBase.selectAsync`.
final class _AsyncSelector<InputT, OutputT>
    implements ProviderListenable<Future<OutputT>> {
  /// An internal class for `ProviderBase.select`.
  _AsyncSelector({
    required this.provider,
    required this.future,
    required this.selector,
  });

  /// The provider that was selected
  final ProviderListenable<AsyncValue<InputT>> provider;

  /// The future associated to the listened provider
  final ProviderListenable<Future<InputT>> future;

  /// The selector applied
  final OutputT Function(InputT) selector;

  $Result<OutputT> _select(InputT value) {
    if (kDebugMode) _debugCallbackStack++;

    try {
      return $Result.data(selector(value));
    } catch (err, stack) {
      return $Result.error(err, stack);
    } finally {
      if (kDebugMode) _debugCallbackStack--;
    }
  }

  @override
  ProviderSubscriptionImpl<Future<OutputT>> _addListener(
    Node node,
    void Function(Future<OutputT>? previous, Future<OutputT> next) listener, {
    required void Function(Object error, StackTrace stackTrace) onError,
    required void Function()? onDependencyMayHaveChanged,
    required bool weak,
  }) {
    late final ExternalProviderSubscription<Future<InputT>, Future<OutputT>>
    providerSub;

    $Result<OutputT>? lastSelectedValue;
    Completer<OutputT>? selectedCompleter;
    Future<OutputT>? selectedFuture;

    void emitData(OutputT data, {required bool notifyFirst}) {
      final previousFuture = selectedFuture;
      if (selectedCompleter != null) {
        final future = selectedFuture!;
        selectedCompleter!.complete(data);
        selectedCompleter = null;
        if (notifyFirst && !providerSub.closed) {
          providerSub._notifyData(null, future);
        }
      } else {
        if (providerSub.closed) return;

        selectedFuture = Future.value(data);
        providerSub._notifyData(previousFuture, selectedFuture!);
      }
    }

    void emitError(Object err, StackTrace stack, {required bool notifyFirst}) {
      final error = ProviderException(err, stack);
      final previousFuture = selectedFuture;
      if (selectedCompleter != null) {
        final future = selectedFuture!;
        selectedCompleter!.completeError(error, stack);
        selectedCompleter = null;
        if (providerSub.closed) {
          future.ignore();
        } else if (notifyFirst) {
          providerSub._notifyData(null, future);
        }
      } else {
        if (providerSub.closed) return;

        selectedFuture = Future.error(error, stack);
        providerSub._notifyData(previousFuture, selectedFuture!);
      }
    }

    Future<InputT> listenedFuture;
    void playValue(Future<InputT> newFuture, {bool notifyFirst = false}) {
      void onLoading() {
        if (selectedFuture == null) {
          // The first time a future is emitted

          selectedCompleter = Completer();
          selectedFuture = selectedCompleter!.future;
        }

        // We don't notify listeners when the future changes since
        // they want to filter rebuilds based on the result
      }

      onLoading();

      listenedFuture = newFuture;
      listenedFuture.then(
        (value) {
          // A new future has been emitted since, ignore
          if (listenedFuture != newFuture) return;

          final newSelectedValue = _select(value);
          switch (newSelectedValue) {
            case $ResultData():
              if (newSelectedValue != lastSelectedValue) {
                emitData(newSelectedValue.value, notifyFirst: notifyFirst);
              }
            case $ResultError():
              emitError(
                newSelectedValue.error,
                newSelectedValue.stackTrace,
                notifyFirst: notifyFirst,
              );
          }

          lastSelectedValue = newSelectedValue;
        },
        onError: (Object err, StackTrace stack) {
          // A new future has been emitted since, ignore
          if (listenedFuture != newFuture) return;
          emitError(err, stack, notifyFirst: notifyFirst);

          // Error in the provider, it should've already been propagated
          // so no need to pollute the stack
          selectedFuture!.ignore();
        },
      );
    }

    final sub = future._addListener(
      node,
      (prev, input) => playValue(input, notifyFirst: weak),
      weak: weak,
      onDependencyMayHaveChanged: onDependencyMayHaveChanged,
      onError: onError,
    );

    // Reading a weak subscription would initialize the provider, so only
    // strong listeners read the initial future here.
    final initial = weak ? null : sub.readSafe();
    if (initial != null) {
      playValue(switch (initial) {
        $ResultData<Future<InputT>>() && final d => d.value,

        $ResultError<Future<InputT>>() && final d => Future.error(
          d.error,
          d.stackTrace,
        )..ignore(),
      });
    }

    return providerSub =
        ExternalProviderSubscription<Future<InputT>, Future<OutputT>>.fromSub(
          innerSubscription: sub,
          listener: listener,
          onError: onError,
          read: () {
            // Flush
            final result = sub.readSafe();
            if (result case $ResultError(:final error, :final stackTrace)) {
              return $Result.error(error, stackTrace);
            }

            // An already initialized provider may not notify a weak listener
            // when read, so initialize the selected future lazily.
            if (selectedFuture == null) {
              playValue(result.value!);
            }

            return $ResultData(selectedFuture!);
          },
          onClose: () {
            // final completer = selectedCompleter;
            // if (completer != null && !completer.isCompleted) {
            //   final sub = switch (node) {
            //     ProviderElement() => node.listen(
            //       future,
            //       (prev, next) {},
            //       onError: onError,
            //     ),
            //     ProviderContainer() => node.listen(
            //       future,
            //       (prev, next) {},
            //       onError: onError,
            //     ),
            //   };

            //   // ignore: internal_lint/avoid_sub_read, We are handling errors
            //   sub
            //       .read()
            //       .then((v) => _select(v).valueOrProviderException)
            //       .then(
            //         (value) {
            //           // Avoid possible race condition
            //           if (!completer.isCompleted) completer.complete(value);
            //         },
            //         onError: (Object err, StackTrace stack) {
            //           // Avoid possible race condition
            //           if (!completer.isCompleted) {
            //             completer.completeError(err, stack);
            //           }
            //         },
            //       )
            //       .whenComplete(sub.close);
            // }
          },
        );
  }
}
