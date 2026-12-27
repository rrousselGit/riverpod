// An application that does not use Riverpod.
import 'dart:io';

void main() {
  print('ready');

  // Keep the application running until the test kills it, or until the
  // test dies without killing it, which closes the stdin of the application.
  stdin.listen(null, onDone: () => exit(0));
}
