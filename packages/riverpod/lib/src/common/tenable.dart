import 'dart:async';

import 'package:meta/meta.dart';

@internal
extension OrX<ValueT> on FutureOr<ValueT> {
  FutureOr<NewT> then<NewT>(FutureOr<NewT> Function(ValueT value) cb) {
    final that = this;
    if (that is Future<ValueT>) {
      return that.then(cb);
    } else {
      try {
        return cb(that);
      } catch (err) {
        return Future.error(err);
      }
    }
  }
}
