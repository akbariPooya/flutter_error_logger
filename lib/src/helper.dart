import 'package:flutter/cupertino.dart';

void packageLog(String text, [String? className]) {
  debugPrint("package:error_logger/${className ?? ''} $text");
}
