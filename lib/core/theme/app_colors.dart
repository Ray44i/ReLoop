import 'package:flutter/material.dart';

class AppColors {

  // NEW RELOOP PALETTE

  static const Color primary = Color(0xFF468432);
  static const Color primaryDark = Color(0xFF2F5C22);
  static const Color primaryDeep = Color(0xFF183F17);

  static const Color ecoLime = Color(0xFF9AD872);
  static const Color ecoLimeDark = Color(0xFF7FBE58);
  static const Color ecoLimeSoft = Color(0xFFEAF8DC);

  static const Color warmYellow = Color(0xFFFFEF91);
  static const Color warmYellowSoft = Color(0xFFFFF7C9);

  static const Color orange = Color(0xFFFFA02E);
  static const Color orangeDark = Color(0xFFE98212);
  static const Color orangeSoft = Color(0xFFFFE7C2);


  // COMPATIBILITY

  static const Color accent = orange;
  static const Color accentLight = orangeSoft;


  // SOFT BACKGROUNDS

  static const Color primarySoft = Color(0xFFE9F4E4);
  static const Color primaryMist = Color(0xFFF4FAF1);

  static const Color cream = Color(0xFFFFF6DF);
  static const Color creamSoft = Color(0xFFFFFAEC);
  static const Color creamDark = Color(0xFFE9D8AA);

  static const Color background = Color(0xFFFFFBF0);
  static const Color backgroundSoft = Color(0xFFF6FBEF);
  static const Color surface = Color(0xFFFCFFFC);
  static const Color card = Color(0xFFFCFFFC);


  //  BORDERS & SHADOWS

  static const Color border = Color(0xFFE4EFE6);
  static const Color borderSoft = Color(0xFFF0F3E8);

  static const Color shadow = Color(0x14000000);
  static const Color greenShadow = Color(0x22468432);
  static const Color orangeShadow = Color(0x26FFA02E);


  // TEXT

  static const Color textDark = Color(0xFF1B1F18);
  static const Color textMedium = Color(0xFF65705E);
  static const Color textLight = Color(0xFF9A9F91);


  //  STATUS

  static const Color success = primary;
  static const Color warning = orange;
  static const Color warningSoft = orangeSoft;
  static const Color error = Color(0xFFD32F2F);
  static const Color errorSoft = Color(0xFFFFE7E7);
  static const Color creamCard = Color(0xFFF7F4EA);
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color transparent = Colors.transparent;

  // GRADIENTS

  static const LinearGradient mainGradient = LinearGradient(
    colors: [
      primaryDeep,
      primaryDark,
      primary,
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient limeGradient = LinearGradient(
    colors: [
      ecoLime,
      warmYellow,
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient orangeGradient = LinearGradient(
    colors: [
      orange,
      Color(0xFFFFBD62),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient softGradient = LinearGradient(
    colors: [
      backgroundSoft,
      background,
      white,
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient creamGradient = LinearGradient(
    colors: [
      cream,
      creamSoft,
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}