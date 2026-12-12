import 'package:flutter/material.dart';

/// Design tokens matching the existing Hallo Deutsch UI palette and typography.
abstract class AppColors {
  static const Color background = Color(0xfffef6db);
  static const Color appBar = Color.fromARGB(255, 70, 74, 70);
  static const Color card = Color(0xFFA7A78D);
  static const Color imageBackground = Color(0xffFFF6DC);
}

abstract class AppTextStyles {
  static const TextStyle appBarTitle = TextStyle(
    fontFamily: 'Pacifico',
    fontSize: 35,
    color: Colors.white,
  );
}
