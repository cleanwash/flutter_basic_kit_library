// Demonstrates importing flutter_basic_kit_library.
//
// Adding this package as a dependency pulls in the bundled starter-kit
// packages (go_router, provider, get_it, dio, retrofit, freezed_annotation,
// json_annotation, google_fonts, curved_navigation_bar,
// flutter_native_splash) so a new project can `flutter pub get` once instead
// of adding each dependency by hand.
import 'package:flutter_basic_kit_library/flutter_basic_kit_library.dart';

void main() {
  const calculator = Calculator();
  final result = calculator.addOne(1);
  assert(result == 2);
}
