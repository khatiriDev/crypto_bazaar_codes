// ignore_for_file: use_build_context_synchronously, library_private_types_in_public_api

import 'dart:async';

import 'package:crypto_bazaar/Data/Constant/constant.dart';
import 'package:crypto_bazaar/Data/Model/crypto.dart';
import 'package:crypto_bazaar/Data/Model/pageView.dart';
import 'package:crypto_bazaar/Screens/Main/splash_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

class OnboardingSplash extends StatefulWidget {
  const OnboardingSplash({super.key});

  @override
  _OnboardingSplashState createState() => _OnboardingSplashState();
}

class _OnboardingSplashState extends State<OnboardingSplash> {
  var splashDelay = 2000;

  @override
  void initState() {
    super.initState();
    checkFirstSeen();
  }

  Future checkFirstSeen() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool introSeen = (prefs.getBool('intro_seen') ?? false);

    Navigator.pop(context);
    if (introSeen) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const SplashScreen()),
      );
    } else {
      await prefs.setBool('intro_seen', true);
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => OnboardingScreen()),
      );
    }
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
          SpinKitThreeBounce(color: greenColor, size: 24.sp),
          SizedBox(height: 128.h),
        ],
      ),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late PageController _controller;
  List<Crypto>? cryptoList;
  @override
  void initState() {
    changeTheme();
    _controller = PageController();
    super.initState();
  }

  void changeTheme() {
    setState(() {
      SystemChrome.setSystemUIOverlayStyle(
        SystemUiOverlayStyle(
          systemNavigationBarIconBrightness: Brightness.light,
          systemNavigationBarColor: greenColor,
          statusBarIconBrightness: Brightness.light,
          statusBarColor: greenColor,
        ),
      );
    });
  }

  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    final items = pageViewItems;

    return Scaffold(
      backgroundColor: greenColor,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: PageView.builder(
                physics: const BouncingScrollPhysics(),
                controller: _controller,
                onPageChanged: (value) => setState(() => _currentPage = value),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: EdgeInsets.only(
                      left: 35.w,
                      right: 35.w,
                      bottom: 30.h,
                      top: 10.h,
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 16.h,
                          ),
                          child: Image.asset(items[index].imagePath),
                        ),
                        Text(
                          items[index].title,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: blackColor, fontSize: 26.sp),
                        ),
                        SizedBox(height: 24.h),
                        Text(
                          items[index].subTitle,
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: blackColor.withOpacity(0.85),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Expanded(
              flex: 1,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      items.length,
                      (int index) => _buildDots(index: index),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  _currentPage + 1 == items.length
                      ? Padding(
                          padding: EdgeInsets.only(
                            top: 15.h,
                            bottom: 30.h,
                            left: 30.w,
                            right: 30.w,
                          ),
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SplashScreen(),
                                ),
                              );
                              setState(() {
                                SystemChrome.setSystemUIOverlayStyle(
                                  SystemUiOverlayStyle(
                                    systemNavigationBarIconBrightness:
                                        Brightness.light,
                                    systemNavigationBarColor: blackColor,
                                    statusBarIconBrightness: Brightness.light,
                                    statusBarColor: blackColor,
                                  ),
                                );
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: blackColor,
                              foregroundColor: greenColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(50.r),
                              ),
                              padding: EdgeInsets.symmetric(
                                horizontal: 1.sh / 7.2,
                                vertical: 17.h,
                              ),
                            ),
                            child: Text(
                              "برو بریم",
                              style: TextStyle(fontSize: 18.sp),
                            ),
                          ),
                        )
                      : Padding(
                          padding: EdgeInsets.all(30.w),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              TextButton(
                                onPressed: () {
                                  _controller.jumpToPage(2);
                                },
                                child: Text(
                                  "رد شدن",
                                  style: TextStyle(
                                    color: blackColor,
                                    fontSize: 16.sp,
                                  ),
                                ),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  _controller.nextPage(
                                    duration: const Duration(milliseconds: 200),
                                    curve: Curves.easeIn,
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: blackColor,
                                  foregroundColor: greenColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(50.r),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 20.w,
                                    vertical: 8.h,
                                  ),
                                ),
                                child: Text(
                                  "بعدی",
                                  style: TextStyle(fontSize: 16.5.sp),
                                ),
                              ),
                            ],
                          ),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  AnimatedContainer _buildDots({int? index}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(50.r)),
        color: const Color(0xFF000000),
      ),
      margin: EdgeInsets.only(right: 5.w),
      height: 10.h,
      curve: Curves.easeIn,
      width: _currentPage == index ? 20.w : 10.w,
    );
  }
}
