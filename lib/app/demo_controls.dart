import 'package:flutter/foundation.dart';

/// Session-only demo configuration at the composition boundary, not domain state.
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
