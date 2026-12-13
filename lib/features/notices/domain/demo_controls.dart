import 'package:flutter/foundation.dart';

/// Deterministic controls injected at the composition root; never random errors.
class DemoControls extends ChangeNotifier {
  bool failNextLoad = false;
  bool failNextSave = false;
  bool empty = false;
  bool offline = false;
  void change(VoidCallback update) {
    update();
    notifyListeners();
  }
}
