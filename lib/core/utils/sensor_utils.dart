import 'dart:math';

import 'package:sensors_plus/sensors_plus.dart';

extension AccelMagnitude on UserAccelerometerEvent {
  double get magnitude => sqrt(x * x + y * y + z * z);
}
