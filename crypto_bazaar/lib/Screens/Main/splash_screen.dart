// ignore_for_file: use_build_context_synchronously

import 'package:crypto_bazaar/Data/Constant/constant.dart';
import 'package:crypto_bazaar/Data/Model/crypto.dart';
import 'package:crypto_bazaar/Screens/Main/main_screen.dart';
import 'package:dio/dio.dart';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    getData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: dark ? blackColor : whiteColor,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          SizedBox(
            width: 1.sw / 2,
            child: Image.asset('assets/images/logo.png'),
          ),
          SizedBox(height: 10.h),
          SizedBox(
            height: 1.sh / 6,
            child: Text(
              'کریپتو بازار',
              style: TextStyle(color: greenColor, fontSize: 20.sp),
            ),
          ),
          SpinKitThreeBounce(color: greenColor, size: 45.sp),
          SizedBox(height: 1.sh / 24),
          Text(
            empty,
            style: TextStyle(
              color: redColor,
              fontWeight: FontWeight.bold,
              fontSize: 14.sp,
            ),
          ),
          SizedBox(height: 1.sh / 32),
          Visibility(
            visible: visible(),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: greenColor,
                foregroundColor: blackColor,
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              onPressed: () {
                setState(() {
                  empty = '';
                  getData();
                });
              },
              child: Text('تلاش مجدد', style: TextStyle(fontSize: 14.sp)),
            ),
          ),
          SizedBox(height: 64.h),
        ],
      ),
    );
  }

  Future<void> getData() async {
    try {
      var response = await Dio().get(
        'https://rest.coincap.io/v3/assets?apiKey=a4aed3c14f2a2aab10de23318231794e7580c2d2a57ae68b30db998b0157cbb6',
      );
      List<Crypto> cryptoList = response.data['data']
          .map<Crypto>((jsonMapObject) => Crypto.fromMapJson(jsonMapObject))
          .toList();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => MainScreen(cryptoList: cryptoList),
        ),
      );
    } catch (e) {
      setState(() {
        debugPrint(e.toString());
        empty = 'خطا در برقراری ارتباط با سرور';
      });
    }
  }

  bool visible() {
    bool visible = true;
    if (empty.isEmpty) {
      visible = false;
    }
    return visible;
  }
}
