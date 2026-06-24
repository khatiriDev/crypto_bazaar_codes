import 'package:crypto_bazaar/Data/Constant/constant.dart';
import 'package:crypto_bazaar/Data/Model/crypto.dart';
import 'package:crypto_bazaar/Screens/Home/crypto_info_screen.dart';
import 'package:crypto_bazaar/Screens/Home/home_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SearchResult extends StatefulWidget {
  const SearchResult({super.key, required this.text, required this.cryptoList});
  final String? text;
  final List<Crypto>? cryptoList;

  @override
  State<SearchResult> createState() => _SearchResultState();
}

class _SearchResultState extends State<SearchResult> {
  String text = '';
  List<Crypto>? cryptoList;
  bool notFound = false;
  List<Crypto> crypto = [];

  @override
  void initState() {
    text = widget.text!;
    cryptoList = widget.cryptoList;
    search(text);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: () {
              FocusManager.instance.primaryFocus?.unfocus();
              Navigator.pop(context);
            },
            icon: Icon(
              CupertinoIcons.arrow_right,
              color: dark ? whiteColor : blackColor,
              size: 25.sp,
              shadows: [
                Shadow(
                  color: dark
                      ? whiteColor.withOpacity(0.4)
                      : blackColor.withOpacity(0.2),
                  blurRadius: 16.r,
                ),
              ],
            ),
          ),
          centerTitle: true,
          elevation: 0.0,
          backgroundColor: dark ? blackColor : whiteColor,
          title: notFound
              ? const Text('')
              : Text(
                  'نتیجه جستجو برای  " $text "',
                  style: TextStyle(
                    color: dark ? whiteColor : blackColor.withOpacity(0.9),
                    fontSize: 17.sp,
                  ),
                ),
        ),
        backgroundColor: dark ? blackColor : whiteColor,
        body: Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              Visibility(visible: notFound, child: notFoundPage()),
              Visibility(
                visible: !notFound,
                child: Expanded(
                  child: ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    itemCount: crypto.length,
                    itemBuilder: (context, index) {
                      return getItem(crypto[index]);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void search(String searched) {
    if (searched.isEmpty) {
      notFound = true;
    } else {
      notFound = false;
      var cryptoResult = cryptoList!.where((element) {
        return element.name.toLowerCase().contains(searched.toLowerCase());
      }).toList();

      setState(() {
        crypto = cryptoResult;
      });

      if (cryptoResult.isEmpty) {
        notFound = true;
      }
    }
  }

  Widget getItem(Crypto item) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 1.sw / 32, vertical: 3.h),
      child: ListTile(
        splashColor: borderColor(item).withOpacity(0.25),
        onTap: () {
          int realIndex = cryptoList!.indexOf(item);

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  CryptoInfoScreen(cryptoList: cryptoList, index: realIndex),
            ),
          );
        },
        shape: RoundedRectangleBorder(
          side: BorderSide(width: 0.4.w, color: borderColor(item)),
          borderRadius: BorderRadius.circular(12.r),
        ),
        leading: SizedBox(
          height: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                item.rank.toString(),
                style: TextStyle(color: greyColor, fontSize: 14.sp),
              ),
            ],
          ),
        ),
        title: Text(
          item.name,
          style: TextStyle(fontSize: 16.sp, color: greenColor),
        ),
        subtitle: Text(
          item.symbol,
          style: TextStyle(color: greyColor, fontSize: 12.sp),
        ),
        trailing: SizedBox(
          width: 1.sw / 3.4,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    item.priceUsd < 1.0
                        ? '\$${item.priceUsd.toStringAsFixed(6)}'
                        : '\$${item.priceUsd.toStringAsFixed(2)}',
                    style: TextStyle(color: greyColor, fontSize: 12.sp),
                  ),
                  Text(
                    "${item.changePercent24hr.toStringAsFixed(2)}%",
                    style: TextStyle(
                      color: getChangePercent(item),
                      fontSize: 11.sp,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.only(left: 8.w),
                child: getProfitAndLossIcon(item),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget notFoundPage() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        children: [
          Image.asset('assets/images/notFound.png', fit: BoxFit.fitWidth),
          SizedBox(height: 8.h),
          Text(
            '...متاسفیم',
            style: TextStyle(
              color: dark ? whiteColor : blackColor,
              fontSize: 19.5.sp,
            ),
          ),
          Text(
            '!!! با توجه به جستجوی شما چیزی یافت نشد',
            style: TextStyle(
              color: dark ? whiteColor : blackColor,
              fontSize: 15.5.sp,
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: 1.sh / 12),
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: greenColor,
                foregroundColor: dark ? whiteColor : blackColor,
                minimumSize: Size(1.sw / 2.4, 1.sw / 8.5),
              ),
              child: const Text('جستجوی مجدد'),
            ),
          ),
        ],
      ),
    );
  }
}
