import 'package:crypto_bazaar/Data/Constant/snackbar.dart';
import 'package:crypto_bazaar/Data/Model/crypto.dart';
import 'package:crypto_bazaar/favorite.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../Data/Constant/constant.dart';

class CryptoInfoScreen extends StatefulWidget {
  const CryptoInfoScreen({super.key, this.cryptoList, this.index});
  final List<Crypto>? cryptoList;
  final int? index;

  @override
  State<CryptoInfoScreen> createState() => _CryptoInfoScreenState();
}

class _CryptoInfoScreenState extends State<CryptoInfoScreen> {
  List<Crypto>? cryptoList;
  int? index;
  final favoriteBox = Hive.box<Favorite>('favorite');

  @override
  void initState() {
    super.initState();
    cryptoList = widget.cryptoList;
    index = widget.index;
  }

  String formatPrice(double price) {
    if (price < 1.0) {
      return '\$${price.toStringAsFixed(6)}';
    } else {
      return '\$${price.toStringAsFixed(2)}';
    }
  }

  String formatLargeNumber(double number, {bool isCurrency = false}) {
    String prefix = isCurrency ? '\$' : '';
    if (number >= 1000000000) {
      return '$prefix${(number / 1000000000).toStringAsFixed(2)}B';
    } else if (number >= 1000000) {
      return '$prefix${(number / 1000000).toStringAsFixed(2)}M';
    } else {
      return '$prefix${number.toStringAsFixed(2)}';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (cryptoList == null || index == null) return const Scaffold();
    final currentCrypto = cryptoList![index!];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: Padding(
          padding: EdgeInsets.only(bottom: (1.sh / 3) - (1.sh / 4.1)),
          child: InkWell(
            onTap: () {
              if (favoriteBox.containsKey(index!)) {
                snackBar(
                  context,
                  "این کریپتو قبلا در لیست علاقه مندی شما قرار دارد",
                  true,
                  CupertinoIcons.checkmark_circle,
                );
              } else {
                favoriteBox.put(
                  index!,
                  Favorite(
                    name: currentCrypto.name,
                    symbol: currentCrypto.symbol,
                    changePercent24hr: currentCrypto.changePercent24hr,
                    added: true,
                    infoIndex: index!,
                  ),
                );
                snackBar(
                  context,
                  'با موفقیت به لیست علاقه مندی اضافه شد',
                  false,
                  CupertinoIcons.checkmark_circle,
                );
              }
            },
            child: Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: greenColor,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "افزودن ${currentCrypto.name} به علاقه مندی ها",
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: dark ? blackColor : whiteColor,
                      fontSize: 14.sp,
                    ),
                  ),
                  SizedBox(width: 2.w),
                  Icon(
                    CupertinoIcons.heart_fill,
                    color: dark ? blackColor : whiteColor,
                    size: 20.sp,
                  ),
                ],
              ),
            ),
          ),
        ),
        appBar: AppBar(
          centerTitle: true,
          backgroundColor: dark ? blackColor : whiteColor,
          elevation: 0.0,
          leading: IconButton(
            onPressed: () {
              Navigator.pop(context);
              FocusManager.instance.primaryFocus?.unfocus();
            },
            icon: Icon(
              CupertinoIcons.arrow_right,
              color: greenColor,
              size: 25.sp,
              shadows: [
                Shadow(color: greenColor.withOpacity(0.4), blurRadius: 16.r),
              ],
            ),
          ),
        ),
        backgroundColor: dark ? blackColor : whiteColor,
        body: Padding(
          // استفاده از 1.sw برای عرض کل صفحه
          padding: EdgeInsets.symmetric(horizontal: 1.sw / 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(8.r),
                        boxShadow: [
                          BoxShadow(
                            color: greenColor.withOpacity(0.05),
                            blurRadius: 0.1.r,
                          ),
                        ],
                      ),
                      child: Text(
                        currentCrypto.name,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: greenColor, fontSize: 24.sp),
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          currentCrypto.symbol,
                          style: TextStyle(fontSize: 16.sp, color: greyColor),
                        ),
                        SizedBox(width: 3.w),
                        getProfitAndLossIcon(currentCrypto),
                      ],
                    ),
                    SizedBox(height: 35.h),
                    getMainBody(
                      'قیمت به دلار آمریکا :',
                      formatPrice(currentCrypto.priceUsd),
                      true,
                      currentCrypto,
                    ),
                    getMainBody(
                      'تغییر درصد(24 ساعت):',
                      "${currentCrypto.changePercent24hr.toStringAsFixed(2)}%",
                      false,
                      currentCrypto,
                    ),
                    getMainBody(
                      "حجم(24 ساعت) :",
                      formatLargeNumber(
                        currentCrypto.volumeUsd24Hr,
                        isCurrency: true,
                      ),
                      true,
                      currentCrypto,
                    ),
                    getMainBody(
                      "ارزش بازار :",
                      formatLargeNumber(
                        currentCrypto.marketCapUsd,
                        isCurrency: true,
                      ),
                      true,
                      currentCrypto,
                    ),
                    getMainBody(
                      "مقدار عرضه :",
                      formatLargeNumber(
                        currentCrypto.supply,
                        isCurrency: false,
                      ),
                      true,
                      currentCrypto,
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 28.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'اطلاعات گرفته شده از',
                            style: TextStyle(
                              color: greyColor.withOpacity(0.7),
                              fontSize: 11.8.sp,
                            ),
                          ),
                          Text(
                            '  coincap.io',
                            style: TextStyle(
                              color: greyColor,
                              fontSize: 11.8.sp,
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
      ),
    );
  }

  Widget getMainBody(String question, String answer, bool rtl, Crypto crypto) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            question,
            style: TextStyle(color: greyColor, fontSize: 14.sp),
          ),
          rtl
              ? Text(
                  answer,
                  style: TextStyle(color: greenColor, fontSize: 14.sp),
                  textDirection: TextDirection.ltr,
                )
              : Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    answer,
                    style: TextStyle(
                      color: getChangePercent(crypto),
                      fontSize: 14.sp,
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  Color getChangePercent(Crypto crypto) {
    return crypto.changePercent24hr >= 0 ? greenColor : redColor;
  }

  Icon getProfitAndLossIcon(Crypto crypto) {
    return crypto.changePercent24hr >= 0
        ? Icon(Icons.trending_up, color: greenColor, size: 20.sp)
        : Icon(Icons.trending_down, color: redColor, size: 20.sp);
  }

  Future<List<Crypto>> getData() async {
    var response = await Dio().get(
      'https://rest.coincap.io/v3/assets?apiKey=a4aed3c14f2a2aab10de23318231794e7580c2d2a57ae68b30db998b0157cbb6',
    );
    List<Crypto> cryptoList = response.data['data']
        .map<Crypto>((jsonMapObject) => Crypto.fromMapJson(jsonMapObject))
        .toList();
    return cryptoList;
  }
}
