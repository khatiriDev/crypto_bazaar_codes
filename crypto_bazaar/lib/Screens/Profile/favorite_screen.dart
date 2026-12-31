import 'package:crypto_bazaar/Data/Constant/snackbar.dart';
import 'package:crypto_bazaar/Data/Model/crypto.dart';
import 'package:crypto_bazaar/Screens/Home/crypto_info_screen.dart';
import 'package:crypto_bazaar/favorite.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../Data/Constant/constant.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key, this.cryptoList});
  final List<Crypto>? cryptoList;

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  var favoriteBox = Hive.box<Favorite>('favorite');
  List<Crypto>? cryptoList;

  @override
  void initState() {
    cryptoList = widget.cryptoList;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: dark ? blackColor : whiteColor,
        appBar: AppBar(
          title: Text(
            'علاقه‌مندی‌ها',
            style: TextStyle(color: greenColor, fontSize: 18.sp),
          ),
          leading: IconButton(
            onPressed: () {
              FocusManager.instance.primaryFocus?.unfocus();
              Navigator.pop(context);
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
          elevation: 0.0,
          backgroundColor: dark ? blackColor : whiteColor,
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: ValueListenableBuilder<Box<Favorite>>(
            valueListenable: favoriteBox.listenable(),
            builder: (context, listenBox, child) {
              var box = listenBox.values.toList();

              return Directionality(
                textDirection: TextDirection.ltr,
                child: box.isNotEmpty
                    ? Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: 4.h,
                          horizontal: 1.sw / 18,
                        ),
                        child: Column(
                          children: [
                            Align(
                              alignment: Alignment.topRight,
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  minimumSize: Size(
                                    (1.sw / 2) / 4,
                                    (1.sw / 2) / 5,
                                  ),
                                  foregroundColor: greyColor,
                                  side: BorderSide(
                                    color: greyColor.withOpacity(0.8),
                                    width: 0.4.w,
                                  ),
                                ),
                                onPressed: () {
                                  showAlertDialog(context);
                                },
                                child: Directionality(
                                  textDirection: TextDirection.rtl,
                                  child: Text(
                                    'حذف همه (${box.length})',
                                    style: TextStyle(fontSize: 13.sp),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: (1.sw / 2) / 20),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    mainAxisSpacing: 8.h,
                                    crossAxisSpacing: 8.w,
                                  ),
                              itemCount: box.length,
                              itemBuilder: (BuildContext context, int index) {
                                return getItem(index, box);
                              },
                            ),
                          ],
                        ),
                      )
                    : emptyList(),
              );
            },
          ),
        ),
      ),
    );
  }

  Padding emptyList() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 1.sw / 18),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: (1.sw / 2) / 4),
          Image.asset('assets/images/wish.png'),
          Text(
            'لیست علاقه‌مندی شما خالی است',
            style: TextStyle(
              color: dark ? whiteColor : blackColor,
              fontSize: 17.sp,
            ),
          ),
          SizedBox(height: (1.sw / 2) / 16),
          Text(
            "می‌توانید در صفحه مربوط به اطلاعات کریپتو با زدن دکمه افزودن به علاقه‌مندی، آن را به این بخش اضافه کنید",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: dark
                  ? whiteColor.withOpacity(0.9)
                  : blackColor.withOpacity(0.85),
              fontSize: 11.5.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget getItem(int index, List<Favorite> box) {
    String sign = box[index].changePercent24hr >= 0 ? '+' : '';
    String formattedChange =
        '$sign${box[index].changePercent24hr.toStringAsFixed(2)}%';

    return InkWell(
      onLongPress: () {
        box[index].delete();
      },
      onTap: () {
        int pageIndex =
            cryptoList?.indexWhere(
              (c) => c.name == box[index].name && c.symbol == box[index].symbol,
            ) ??
            -1;
        if (pageIndex == -1) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                CryptoInfoScreen(index: pageIndex, cryptoList: cryptoList),
          ),
        );
      },
      splashColor: greenColor.withOpacity(dark ? 0.25 : 0.45),
      highlightColor: greenColor.withOpacity(0.05),
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        height: 320.h,
        width: 1.sw / 4,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            width: 1.w,
            color: dark
                ? greenColor.withOpacity(0.35)
                : greenColor.withOpacity(0.9),
          ),
        ),
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: IconButton(
                onPressed: () {
                  box[index].delete();
                },
                icon: Icon(
                  Icons.favorite_rounded,
                  size: 20.sp,
                  color: greenColor,
                ),
              ),
            ),
            Text(
              box[index].name,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: dark
                    ? whiteColor
                    : blackColor.withOpacity(0.90).withGreen(40),
                fontSize: 17.sp,
              ),
            ),
            Text(
              box[index].symbol,
              style: TextStyle(color: greyColor, fontSize: 10.sp),
            ),
            getIcon(box, index),
            Text(
              formattedChange,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.bold,
                color: getChangePercent24hrColor(box, index),
              ),
            ),
          ],
        ),
      ),
    );
  }

  showAlertDialog(BuildContext context) {
    Widget continueButton = TextButton(
      child: const Text("حذف همه", style: TextStyle(color: greenColor)),
      onPressed: () {
        favoriteBox.clear();
        Navigator.pop(context);
        snackBar(
          context,
          'تمامی آیتم‌های لیست علاقه‌مندی حذف شد',
          true,
          CupertinoIcons.trash,
        );
      },
    );
    Widget cancelButton = TextButton(
      child: const Text("لغو", style: TextStyle(color: greyColor)),
      onPressed: () {
        Navigator.pop(context);
      },
    );

    AlertDialog alert = AlertDialog(
      backgroundColor: dark
          ? blackColor.withOpacity(0.85)
          : whiteColor.withOpacity(0.85),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      title: Directionality(
        textDirection: TextDirection.rtl,
        child: Text(
          "حذف همه؟",
          style: TextStyle(color: dark ? whiteColor : blackColor),
        ),
      ),
      content: Directionality(
        textDirection: TextDirection.rtl,
        child: Text(
          "با این کار تمامی آیتم‌های لیست علاقه‌مندی حذف می‌شوند...",
          style: TextStyle(
            color: dark ? greyColor : blackColor.withOpacity(0.67),
            fontSize: 14.sp,
          ),
        ),
      ),
      actions: [cancelButton, continueButton],
    );

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return alert;
      },
    );
  }
}

Icon getIcon(List<Favorite> box, int index) {
  return box[index].changePercent24hr >= 0
      ? Icon(Icons.trending_up, color: greenColor, size: 27.sp)
      : Icon(Icons.trending_down, color: redColor, size: 27.sp);
}

Color getChangePercent24hrColor(List<Favorite> box, int index) {
  return box[index].changePercent24hr >= 0 ? greenColor : redColor;
}
