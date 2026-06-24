import 'package:crypto_bazaar/Data/Model/crypto.dart';
import 'package:crypto_bazaar/Screens/Home/crypto_info_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../Data/Constant/constant.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.cryptoList});
  final List<Crypto>? cryptoList;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Crypto>? cryptoList;
  final ScrollController _scrollController = ScrollController();
  bool isBottom = false;

  @override
  void initState() {
    cryptoList = widget.cryptoList ?? [];
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void scrollToBottom() {
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(seconds: 1),
      curve: Curves.easeInOut,
    );
    setState(() {
      isBottom = true;
    });
  }

  void scrollToTop() {
    _scrollController.animateTo(
      _scrollController.position.minScrollExtent,
      duration: const Duration(seconds: 1),
      curve: Curves.easeInOut,
    );
    setState(() {
      isBottom = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          backgroundColor: dark ? blackColor : whiteColor,
          elevation: 0.0,
          title: Text(
            'کریپتو بازار',
            style: TextStyle(
              color: greenColor,
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        backgroundColor: dark ? blackColor : whiteColor,
        floatingActionButton: FloatingActionButton(
          backgroundColor: greenColor,
          foregroundColor: dark ? blackColor : whiteColor,
          onPressed: () {
            if (isBottom) {
              scrollToTop();
            } else {
              scrollToBottom();
            }
          },
          child: Icon(
            !isBottom ? CupertinoIcons.down_arrow : CupertinoIcons.arrow_up,
            size: 26.sp,
          ),
        ),
        body: RefreshIndicator(
          backgroundColor: dark ? blackColor : whiteColor,
          color: greenColor,
          onRefresh: () async {
            List<Crypto> refreshData = await _getData();
            setState(() {
              cryptoList = refreshData;
            });
          },
          child: cryptoList == null || cryptoList!.isEmpty
              ? const Center(
                  child: CircularProgressIndicator(color: greenColor),
                )
              : Directionality(
                  textDirection: TextDirection.ltr,
                  child: ListView.builder(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    itemCount: cryptoList!.length,
                    itemBuilder: (BuildContext context, int index) {
                      return getItem(cryptoList![index], index);
                    },
                  ),
                ),
        ),
      ),
    );
  }

  Widget getItem(Crypto crypto, int index) {
    String formattedPrice = crypto.priceUsd < 1.0
        ? '\$${crypto.priceUsd.toStringAsFixed(6)}'
        : '\$${crypto.priceUsd.toStringAsFixed(2)}';

    String sign = crypto.changePercent24hr >= 0 ? '+' : '';
    String formattedChange =
        '$sign${crypto.changePercent24hr.toStringAsFixed(2)}%';

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 1.sw / 32, vertical: 4.h),
      child: ListTile(
        splashColor: borderColor(crypto).withOpacity(0.25),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  CryptoInfoScreen(cryptoList: cryptoList, index: index),
            ),
          );
        },
        shape: RoundedRectangleBorder(
          side: BorderSide(width: 0.5.w, color: borderColor(crypto)),
          borderRadius: BorderRadius.circular(14.r),
        ),
        leading: SizedBox(
          height: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                crypto.rank.toString(),
                style: TextStyle(
                  color: greyColor,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        title: Text(
          crypto.name,
          textAlign: TextAlign.start,
          style: TextStyle(
            fontSize: 15.sp,
            color: greenColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          crypto.symbol,
          style: TextStyle(color: greyColor, fontSize: 12.sp),
        ),
        trailing: SizedBox(
          width: 1.sw / 3.0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formattedPrice,
                    style: TextStyle(
                      color: dark ? whiteColor.withOpacity(0.9) : blackColor,
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    formattedChange,
                    style: TextStyle(
                      color: getChangePercent(crypto),
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.only(left: 1.sw / 45),
                child: getProfitAndLossIcon(crypto),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Color getChangePercent(Crypto crypto) {
  return crypto.changePercent24hr >= 0 ? greenColor : redColor;
}

Icon getProfitAndLossIcon(Crypto crypto) {
  return crypto.changePercent24hr >= 0
      ? Icon(Icons.trending_up, color: greenColor, size: 22.sp)
      : Icon(Icons.trending_down, color: redColor, size: 22.sp);
}

Future<List<Crypto>> _getData() async {
  var response = await Dio().get(
    'https://rest.coincap.io/v3/assets?apiKey=a4aed3c14f2a2aab10de23318231794e7580c2d2a57ae68b30db998b0157cbb6',
  );
  List<Crypto> cryptoList = response.data['data']
      .map<Crypto>((jsonMapObject) => Crypto.fromMapJson(jsonMapObject))
      .toList();
  return cryptoList;
}

Color borderColor(Crypto crypto) {
  Color color = greenColor;
  if (dark == true) {
    if (crypto.changePercent24hr < 0) {
      color = greyColor.withOpacity(0.5).withRed(225);
    } else {
      color = greyColor.withOpacity(0.5).withGreen(215);
    }
  } else {
    if (crypto.changePercent24hr < 0) {
      color = redColor;
    } else {
      color = greenColor;
    }
  }
  return color;
}
