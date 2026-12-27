// An application with a value that takes a while to read.
import 'dart:io';

import 'package:riverpod/riverpod.dart';

class Slow {
  int get value {
    final stopwatch = Stopwatch()..start();
    while (stopwatch.elapsedMilliseconds < 500) {}
    return 42;
  }
}

final slowProvider = Provider<Slow>(name: 'slowProvider', (ref) => Slow());

void main() {
  final container = ProviderContainer();
  container.listen(slowProvider, (_, _) {});

  print('ready');

  // Keep the application running until the test kills it, or until the
  // test dies without killing it, which closes the stdin of the application.
  stdin.listen(null, onDone: () => exit(0));
}
