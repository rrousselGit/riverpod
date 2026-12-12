import 'package:meta/meta.dart';

import '../framework.dart' show ProviderElement;
import '../internals.dart' show OnError;
import 'internal_lints.dart';
import 'pragma.dart';
import 'result.dart';

/// Listener for [_ValueListenable]
class _Listener<ValueT> {
  _Listener._(this.onValue, this.onError, this.onDependencyMayHaveChanged);

  final void Function(ValueT? previous, ValueT next) onValue;
  final void Function(Object error, StackTrace stackTrace)? onError;
  final void Function()? onDependencyMayHaveChanged;
}

/// A listenable object used by [ProviderElement] as a mean to subscribe
/// to subsets of the state exposed by a provider.
@internal
@optionalTypeArgs
@publicInCodegen
final class $Observable<ValueT> extends _ValueListenable<ValueT> {
  /// The state associated with this notifier.
  ///
  /// Modifying this property will notify listeners.
  $Result<ValueT>? get result => _result;
  $Result<ValueT>? _result;
  set result($Result<ValueT>? value) {
    final previous = _result;
    _result = value;

    switch (value) {
      case null:
        break;
      case $ResultData<ValueT>():
        _notifyValue(previous?.value, value.value);
      case $ResultError<ValueT>():
        _notifyError(value.error, value.stackTrace);
    }
  }

  $Result<ValueT> get requireResult {
    final result = _result;
    if (result == null) {
      return $ResultError(
        StateError('Trying to read an uninitialized value.'),
        StackTrace.current,
      );
    }
    return result;
  }

  void setResultAndMaybeNotify(
    $Result<ValueT> newResult, {
    required bool shouldNotify,
  }) {
    if (shouldNotify || hasSkippedNotification) {
      result = newResult;
    } else {
      _result = newResult;
    }
  }
}

final class _ValueListenable<ValueT> {
  bool get hasSkippedNotification =>
      _skippedNotification?.data != null || _skippedNotification?.error != null;

  // Replaced instead of modified when a listener is added or removed, so that
  // a notification goes through the listeners as they were when it started.
  var _listeners = <_Listener<ValueT>>{};
  var _disposed = false;

  /// The accumulated skipped notification while it was locked by [lockNotification].
  ({
    ({ValueT? prev, ValueT next})? data,
    ({Object error, StackTrace stack})? error,
  })?
  _skippedNotification;

  static bool debugAssertNotDisposed(_ValueListenable<Object?> notifier) {
    assert(
      !notifier._disposed,
      'A ${notifier.runtimeType} was used after being disposed.\n'
      'Once you have called dispose() on a ${notifier.runtimeType}, it '
      'can no longer be used.',
    );
    return true;
  }

  void lockNotification() {
    assert(_skippedNotification == null, '');
    _skippedNotification = (data: null, error: null);
  }

  void unlockNotification() {
    final notification = _skippedNotification;
    if (notification != null) {
      _skippedNotification = null;

      if (notification.data case final data?) {
        _notifyValue(data.prev, data.next);
      } else if (notification.error case final error?) {
        _notifyError(error.error, error.stack);
      }
    }
  }

  /// Register a closure to be called when the object changes.
  ///
  /// If the given closure is already registered, an additional instance is
  /// added: each call returns a function that removes its own instance.
  ///
  /// A listener added during a notification is not notified by it.
  ///
  /// This method must not be called after [dispose] has been called.
  void Function() addListener(
    void Function(ValueT?, ValueT) onChange, {
    required OnError? onError,
    required void Function()? onDependencyMayHaveChanged,
  }) {
    assert(_ValueListenable.debugAssertNotDisposed(this), '');

    final listener = _Listener._(onChange, onError, onDependencyMayHaveChanged);
    _listeners = {..._listeners, listener};

    return () => _removeListener(listener);
  }

  /// Remove a listener added by [addListener].
  ///
  /// A listener removed during a notification is not notified by it anymore.
  ///
  /// This method can be called after [dispose], and more than once.
  void _removeListener(_Listener<ValueT> listener) {
    _listeners = {..._listeners}..remove(listener);
  }

  /// Discards any resources used by the object. After this is called, the
  /// object is not in a usable state and should be discarded (calls to
  /// [addListener] will throw after the object is disposed).
  ///
  /// This method should only be called by the object's owner.
  ///
  /// This method does not notify listeners, and clears the listener list once
  /// it is called. Consumers of this class must decide on whether to notify
  /// listeners or not immediately before disposal.
  @mustCallSuper
  void dispose() {
    assert(!_disposed, '');
    _disposed = true;
    _listeners = const {};
    lockNotification();
  }

  /// Call all the registered listeners.
  ///
  /// Call this method whenever the object changes, to notify any clients the
  /// object may have changed. Listeners that are added during this iteration
  /// will not be visited. Listeners that are removed during this iteration will
  /// not be visited after they are removed.
  ///
  /// Listeners should not throw.
  ///
  /// This method must not be called after [dispose] has been called.
  @protected
  @notifyDebuggerOnException
  void _notifyListeners(void Function(_Listener<ValueT> listener) notify) {
    assert(_ValueListenable.debugAssertNotDisposed(this), '');

    final listeners = _listeners;
    for (final listener in listeners) {
      // Skips the listeners that the previous ones removed.
      if (!_listeners.contains(listener)) continue;

      try {
        notify(listener);
      } catch (exception, stack) {
        throw StateError(
          'An exception was thrown inside a _ChangeNotifier listener:'
          '\n$exception\n$stack',
        );
      }
    }
  }

  void _notifyValue(ValueT? prev, ValueT next) {
    if (_skippedNotification != null) {
      _skippedNotification = (
        error: null,
        data: (prev: _skippedNotification?.data?.prev ?? prev, next: next),
      );
      return;
    }

    _notifyListeners((listener) => listener.onValue(prev, next));
  }

  void _notifyError(Object err, StackTrace stack) {
    if (_skippedNotification != null) {
      _skippedNotification = (error: (error: err, stack: stack), data: null);
      return;
    }

    _notifyListeners((listener) => listener.onError?.call(err, stack));
  }

  void notifyDependencyMayHaveChanged() {
    _notifyListeners((listener) => listener.onDependencyMayHaveChanged?.call());
  }
}
