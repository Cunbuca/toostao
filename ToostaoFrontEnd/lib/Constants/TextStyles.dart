import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../Constants/Colors.dart';


class AppTextStyles {
  static final title1 = GoogleFonts.poppins(
    fontSize: 30,
    fontWeight: FontWeight.bold,
    color: ColorWhite,
  );

    static final title2 = GoogleFonts.poppins(
    fontSize: 30,
    fontWeight: FontWeight.bold, //preto
  );


  static final subtitle1 = GoogleFonts.poppins(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: ColorWhite
  );

    static final subtitle2 = GoogleFonts.poppins(
    fontSize: 20,
    fontWeight: FontWeight.w600, //preto
  );

  static final texto1 = GoogleFonts.poppins(
    fontSize: 13,
    color: ColorWhite,
  );

    static final texto2 = GoogleFonts.poppins(
    fontSize: 13, //preto
  );
}