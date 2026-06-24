import 'package:flutter/material.dart';

//Color
const greenColor = Color(0xff21CE99);
const greyColor = Color(0xFFA0A2A4);
const blackColor = Color(0xFF171A1E);
const redColor = Color(0xFFCF6679);
const whiteColor = Color(0xFFFFFFFF);

//ImagePath
List<String> imagePath = [
  'assets/images/home.png',
  'assets/images/search.png',
  'assets/images/profile.png',
];
// Theme
bool dark = true;

ThemeData lightTheme = ThemeData(
  brightness: Brightness.light,
  fontFamily: 'mh',
);
ThemeData darkTheme = ThemeData(
  brightness: Brightness.dark,
  fontFamily: 'mh',
);
// NetworkError
String empty = '';
String networkError = 'خطا در برقراری ارتباط با سرور';
// PageView
bool showPageView = true;

// Favorite
bool addedToFavorite = false;
