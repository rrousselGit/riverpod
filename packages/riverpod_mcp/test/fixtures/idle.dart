// An application that uses Riverpod, but has not created anything yet.
import 'dart:io';

import 'package:riverpod/riverpod.dart';

final provider = Provider((ref) => 0);

void main() {
  print('ready');

  // Keep the application running until the test kills it, or until the
  // test dies without killing it, which closes the stdin of the application.
  stdin.listen(null, onDone: () => exit(0));
}
