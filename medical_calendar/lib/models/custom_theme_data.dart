import 'dart:math';

import 'package:flutter/material.dart';

class CustomThemeData {
  final Color themeColor;

  CustomThemeData({required this.themeColor});

  CustomThemeData.random() : themeColor = Colors.primaries[Random().nextInt(Colors.primaries.length)];
}
