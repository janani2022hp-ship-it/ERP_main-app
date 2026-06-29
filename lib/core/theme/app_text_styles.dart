// core/theme/app_text_styles.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  static final heading = GoogleFonts.baloo2(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    color: AppColors.textDark,
  );

  static final subHeading = GoogleFonts.baloo2(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.textDark,
  );

  static final body = GoogleFonts.baloo2(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textGrey,
  );

  static final button = GoogleFonts.baloo2(
    fontSize: 15,
    fontWeight: FontWeight.w800,
    color: Colors.white,
  );
}