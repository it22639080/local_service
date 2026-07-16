import 'package:flutter/foundation.dart';

class SessionState {
  SessionState._();

  static final ValueNotifier<bool> isExpired = ValueNotifier<bool>(false);

  static void markActive() {
    if (isExpired.value) {
      isExpired.value = false;
    }
  }

  static void markExpired() {
    if (!isExpired.value) {
      isExpired.value = true;
    }
  }
}
