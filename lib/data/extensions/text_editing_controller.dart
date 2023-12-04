import 'package:flutter/material.dart';

extension TextEditingControllerX on TextEditingController {
  void moveCourserToStart() {
    selection = TextSelection.collapsed(offset: text.length);
  }
}
