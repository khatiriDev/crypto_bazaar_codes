import 'package:crypto_bazaar/Data/Constant/constant.dart';


import 'package:flutter/material.dart';

void snackBar(
    BuildContext context, String title, bool fontSize, IconData icon) {
  final snackBar = SnackBar(
    duration: const Duration(seconds: 2),
    content: Directionality(
      textDirection: TextDirection.rtl,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Text(
            title,
            style: TextStyle(
                fontFamily: 'mh',
                color: dark ? blackColor : whiteColor,
                fontSize: fontSize ? 12 : 13.3),
          ),
          const Spacer(),
          Icon(
            icon,
            color: dark ? blackColor : whiteColor,
            size: 27,
          ),
        ],
      ),
    ),
    backgroundColor: greenColor,
  );
  ScaffoldMessenger.of(context).showSnackBar(snackBar);
}
