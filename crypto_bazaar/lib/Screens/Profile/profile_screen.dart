import 'package:crypto_bazaar/Data/Constant/constant.dart';
import 'package:crypto_bazaar/Data/Model/crypto.dart';
import 'package:crypto_bazaar/Screens/Main/main_screen.dart';
import 'package:crypto_bazaar/Screens/Profile/favorite_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart'; // اضافه شدن پکیج

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.cryptoList});
  final List<Crypto>? cryptoList;
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<Crypto>? cryptoList;
  @override
  void initState() {
    cryptoList = widget.cryptoList;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: dark ? blackColor : whiteColor,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: [
              SizedBox(height: 1.sh / 5),
              Column(
                children: [
                  SizedBox(
                    width: 1.sw / 2,
                    child: Image.asset('assets/images/logo.png'),
                  ),
                  SizedBox(height: 10.h),
                  SizedBox(
                    height: 1.sh / 5,
                    child: Text(
                      'کریپتو بازار',
                      style: TextStyle(color: greenColor, fontSize: 20.sp),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 1.sw / 30),
                child: Column(
                  children: [
                    ListTile(
                      splashColor: greenColor.withOpacity(dark ? 0.25 : 0.45),
                      onTap: () {
                        FocusManager.instance.primaryFocus?.unfocus();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>
                                FavoriteScreen(cryptoList: cryptoList),
                          ),
                        );
                      },
                      shape: RoundedRectangleBorder(
                        side: BorderSide(
                          width: 0.4.w,
                          color: dark
                              ? greenColor.withOpacity(0.3)
                              : greenColor,
                        ),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      title: Row(
                        children: [
                          Icon(
                            CupertinoIcons.square_favorites_alt,
                            color: greyColor,
                            size: 24.sp,
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            'علاقه مندی ها',
                            style: TextStyle(
                              color: greenColor,
                              fontSize: 16.sp,
                            ),
                          ),
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Icon(
                                  CupertinoIcons.forward,
                                  color: greyColor,
                                  size: 20.sp,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: (1.sh / 4) / 16),
                    ListTile(
                      splashColor: greenColor.withOpacity(dark ? 0.25 : 0.45),
                      onTap: () {
                        setState(() {
                          dark = !dark;

                          Navigator.pushReplacement(
                            context,
                            PageRouteBuilder(
                              pageBuilder: (_, __, ___) =>
                                  MainScreen(cryptoList: cryptoList),
                              transitionDuration: const Duration(
                                milliseconds: 700,
                              ),
                              transitionsBuilder: (_, a, __, c) =>
                                  FadeTransition(opacity: a, child: c),
                            ),
                          );
                          if (dark) {
                            SystemChrome.setSystemUIOverlayStyle(
                              SystemUiOverlayStyle(
                                systemNavigationBarIconBrightness:
                                    Brightness.light,
                                systemNavigationBarColor: blackColor,
                                statusBarIconBrightness: Brightness.light,
                                statusBarColor: blackColor,
                              ),
                            );
                          } else {
                            SystemChrome.setSystemUIOverlayStyle(
                              SystemUiOverlayStyle(
                                systemNavigationBarIconBrightness:
                                    Brightness.dark,
                                systemNavigationBarColor: whiteColor,
                                statusBarIconBrightness: Brightness.dark,
                                statusBarColor: whiteColor,
                              ),
                            );
                          }
                        });
                      },
                      shape: RoundedRectangleBorder(
                        side: BorderSide(
                          width: 0.4.w,
                          color: dark
                              ? greenColor.withOpacity(0.3)
                              : greenColor,
                        ),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      title: Row(
                        children: [
                          Icon(
                            CupertinoIcons.cloud_sun,
                            color: greyColor,
                            size: 24.sp,
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            'تم برنامه',
                            style: TextStyle(
                              color: greenColor,
                              fontSize: 16.sp,
                            ),
                          ),
                        ],
                      ),
                      trailing: SizedBox(
                        width: 1.sw / 3.1,
                        child: Row(
                          children: [
                            Icon(
                              dark
                                  ? CupertinoIcons.sun_min
                                  : CupertinoIcons.sun_min_fill,
                              color: dark ? whiteColor : greyColor,
                              size: dark ? 24.sp : 28.sp,
                            ),
                            SizedBox(width: 4.w),
                            SizedBox(
                              height: 1.sh / 8,
                              width: 1.sw / 7.2,
                              child: FittedBox(
                                child: CupertinoSwitch(
                                  thumbColor: whiteColor,
                                  trackColor: greenColor,
                                  activeColor: greenColor,
                                  value: dark,
                                  onChanged: (state) {
                                    setState(() {
                                      dark = state;
                                      Navigator.pushReplacement(
                                        context,
                                        PageRouteBuilder(
                                          pageBuilder: (_, __, ___) =>
                                              MainScreen(
                                                cryptoList: cryptoList,
                                              ),
                                          transitionDuration: const Duration(
                                            milliseconds: 700,
                                          ),
                                          transitionsBuilder: (_, a, __, c) =>
                                              FadeTransition(
                                                opacity: a,
                                                child: c,
                                              ),
                                        ),
                                      );
                                    });
                                  },
                                ),
                              ),
                            ),
                            SizedBox(width: 4.w),
                            Icon(
                              dark
                                  ? CupertinoIcons.moon_stars_fill
                                  : CupertinoIcons.moon_stars,
                              color: dark ? whiteColor : greyColor,
                              size: dark ? 28.sp : 24.sp,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 1.h),
                    ListTile(
                      title: Text(
                        'ورژن :   1.0.0',
                        style: TextStyle(fontSize: 11.sp, color: greyColor),
                      ),
                    ),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Padding(
                        padding: EdgeInsets.only(top: (1.sh / 4) / 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Developed by ',
                              style: TextStyle(
                                color: greyColor,
                                fontSize: 11.8.sp,
                              ),
                            ),
                            Text(
                              'Khatiri Dev',
                              style: TextStyle(
                                color: greyColor.withOpacity(0.7),
                                fontSize: 11.8.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
