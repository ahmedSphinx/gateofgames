import 'package:flutter/material.dart';

class AppColors {
  /*   static const Color primary = Color.fromARGB(255, 73, 128, 255);
  static const Color secColor = Color.fromARGB(255, 81, 45, 168); */
  static const Color primary = Color(0xFF4980FF);
  static const Color secColor = Color(0xFF512DA8);
  static Color light = Color(0xFFFfffff);
  static const Color coins = Color.fromARGB(255, 255, 230, 0);
  static const Color star = Color(0xFFFFD700);
  static const Color backgroundRed = Color(0xFFFFE4F2);
  static const Color backgroundGrey = Color(0xFFAAAAAE);
  static const Color red = Colors.red;
  static const Color boldGrey = Color(0xFF7C7C7C);
  static const Color boldBlack = Color(0xFF181818);
  static const Color boldBlackMOre = Color(0xFF393a42);
  static const Color boldGreyBack = Color(0xFFDDDDE8);
  static const Color backgroundLight = Color(0xFFBABABA);
  static const Color orangeBold = Color(0xFFFF7D53);
  static const Color offWhite = Color(0xFFF2F3F8);
  static const Color wwhite = Color.fromARGB(255, 255, 255, 255);
  static const Color offWhite1 = Color(0xff2f2f2f99);
  static const Color offBlue = Color(0xFF0087FF);
  static const Color dark = Color(0xFF000000);
  static const Color lightGreen = Color(0xFF00F57B);
  static const Color green = Colors.green;
  static const Color shadow = Color(0xFFB4DBC7);

  static Color backgroundColor(ThemeMode mode) {
    return mode == ThemeMode.dark ? Color(0xFF063045) : Colors.white;
  }

  static Color backgroundColorINLight(ThemeMode mode) {
    return mode == ThemeMode.dark ? Colors.white : Color(0xFF031F2D);
  }

  static Color? backgroundColorGrey(ThemeMode mode) {
    return mode == ThemeMode.dark ? Color(0xFF063045) : Colors.white;
  }

  static Color? grey(ThemeMode mode) {
    return mode == ThemeMode.dark ? Colors.blueGrey[400] : Colors.blueGrey[100];
  }

  static Color getTextColor(Brightness brightness) {
    return brightness == Brightness.dark ? light : dark;
  }

  static Color getTextGeryColor(Brightness brightness) {
    return brightness == Brightness.dark ? boldGrey : boldBlackMOre;
  }

  static Color getTextGeryColor1(ThemeMode mode) {
    return mode == ThemeMode.dark ? Colors.grey.shade300 : Colors.grey;
  }
}
