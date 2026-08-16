import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTypography {
  static TextStyle quranArabic({required double fontSize, Color? color}) {
    return GoogleFonts.amiri(
      fontSize: fontSize,
      fontWeight: FontWeight.bold,
      color: color,
      height: 1.8,
    );
  }

  static TextStyle hadithArabic({required double fontSize, Color? color}) {
    return GoogleFonts.amiri(
      fontSize: fontSize,
      fontWeight: FontWeight.w600,
      color: color,
      height: 1.7,
    );
  }

  static TextStyle urduText({required double fontSize, Color? color, FontWeight? fontWeight}) {
    return GoogleFonts.notoNastaliqUrdu(
      fontSize: fontSize,
      fontWeight: fontWeight ?? FontWeight.normal,
      color: color,
      height: 2.0, // Generous height prevents vertical clipping in Nastaliq
    );
  }

  static TextStyle pashtoText({required double fontSize, Color? color, FontWeight? fontWeight}) {
    return GoogleFonts.notoNaskhArabic(
      fontSize: fontSize,
      fontWeight: fontWeight ?? FontWeight.normal,
      color: color,
      height: 1.7,
    );
  }

  static TextStyle uiLabel({required double fontSize, Color? color, FontWeight? fontWeight}) {
    return GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: fontWeight ?? FontWeight.w500,
      color: color,
    );
  }
}
