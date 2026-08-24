// App theme — colors, text styles, input decoration
// Last updated: 2025-07-10

import 'package:flutter/material.dart';

const kGreen = Color(0xff087653);
const kRed = Color(0xffc14d4d);
const kBg = Color(0xfff6f7f9);
const kCard = Color(0xffe2f2ec);
const kDark = Color(0xff162f28);
const kTextDim = Color(0xff6e7a76);
const kBorder = Color(0xffe4e8e6);
const kPrimary = Color(0xff125c4a);

ThemeData buildTheme() => ThemeData(
      scaffoldBackgroundColor: kBg,
      colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
      fontFamily: 'Arial',
      appBarTheme: const AppBarTheme(
        backgroundColor: kBg,
        elevation: 0,
        foregroundColor: Color(0xff16231f),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
