
import 'package:flutter/cupertino.dart';

extension TextEditingControllerE on TextEditingController {
  void moveCourserToStart() {
    selection =
        TextSelection.collapsed(offset: text.length);
  }
}
