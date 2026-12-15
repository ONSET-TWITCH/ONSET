import 'package:flutter/painting.dart';

bool noMaskBlur(Symbol method, List<dynamic> arguments) {
  for (final argument in arguments) {
    if (argument is Paint && argument.maskFilter != null) {
      throw 'Canvas.$method drew with a mask blur, redone on every frame '
          'of the video under it.';
    }
  }
  return true;
}
