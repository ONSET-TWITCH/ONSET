import 'dart:async';

import 'package:onset/widgets/festive/festive.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  Festive.clock = () => DateTime(2026, 6);
  await testMain();
}
