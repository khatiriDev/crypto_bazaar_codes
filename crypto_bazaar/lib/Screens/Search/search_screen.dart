import 'package:crypto_bazaar/Data/Constant/constant.dart';
import 'package:crypto_bazaar/Data/Constant/snackbar.dart';
import 'package:crypto_bazaar/Data/Model/crypto.dart';
import 'package:crypto_bazaar/Screens/Home/crypto_info_screen.dart';
import 'package:crypto_bazaar/Screens/Search/search_result.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.cryptoList});
  final List<Crypto>? cryptoList;
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  List<Crypto>? cryptoList;
  bool isSearchVisible = false;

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
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          elevation: 0.1,
          backgroundColor: dark ? blackColor : whiteColor,
          centerTitle: true,
          title: Padding(
            padding: EdgeInsets.symmetric(horizontal: 6.w),
            child: const Text(
              'جستجو در کریپتو بازار',
              style: TextStyle(color: greenColor),
            ),
          ),
        ),
        backgroundColor: dark ? blackColor : whiteColor,
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 16.w),
            child: Column(
              children: [
                const SizedBox(width: double.infinity),
                Image.asset('assets/images/research.png', height: 1.sh / 3),
                SizedBox(height: 4.h),
                getSearchContainer(),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 1.sw / 26,
                    vertical: 5.h,
                  ),
                  child: popularSearch(),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 1.sh / 20),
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
                        style: TextStyle(color: greyColor, fontSize: 11.8.sp),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 1.sw / 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Column popularSearch() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: double.infinity, height: 8.h),
        const Text('جستجو های پرطرفدار :', style: TextStyle(color: greyColor)),
        SizedBox(height: 10.h),
        ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
          itemCount: (cryptoList?.length ?? 0).clamp(0, 5),
          shrinkWrap: true,
          itemBuilder: (context, index) {
            return Directionality(
              textDirection: TextDirection.ltr,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 5.h),
                child: InkWell(
                  splashColor: greenColor.withOpacity(dark ? 0.25 : 0.45),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CryptoInfoScreen(
                          cryptoList: cryptoList,
                          index: index,
                        ),
                      ),
                    );
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(left: 4.w),
                        child: Text(
                          cryptoList![index].name,
                          style: TextStyle(
                            fontSize: 15.5.sp,
                            color: dark
                                ? whiteColor.withOpacity(0.89)
                                : blackColor.withOpacity(0.69),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(right: 1.sw / 28),
                        child: Icon(
                          Icons.open_in_new_rounded,
                          size: 25.sp,
                          color: dark ? greenColor : greenColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget getSearchContainer() {
    final controller = TextEditingController();

    void performSearch(String text) {
      String searchText = text.trim();
      if (searchText.isNotEmpty) {
        FocusManager.instance.primaryFocus?.unfocus();
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) =>
                SearchResult(text: searchText, cryptoList: cryptoList),
          ),
        );
      } else {
        snackBar(context, 'فیلد جستجو خالی است!!!', false, CupertinoIcons.info);
        FocusManager.instance.primaryFocus?.unfocus();
      }
    }

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        children: [
          Container(
            height: 1.sh / 14,
            width: 1.sw / 1.36,
            decoration: BoxDecoration(
              color: greenColor,
              borderRadius: BorderRadius.circular(30.r),
            ),
            child: Center(
              child: TextField(
                style: const TextStyle(color: whiteColor),
                controller: controller,
                maxLength: 15,
                keyboardType: TextInputType.name,
                cursorColor: whiteColor,
                onSubmitted: performSearch,
                decoration: InputDecoration(
                  counterText: '',
                  hintText: 'اسم  رمز ارز  معتبر  را  جستجو  کنید...',
                  hintStyle: TextStyle(
                    color: whiteColor.withOpacity(0.75),
                    fontSize: 14.sp,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 2.h,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 4.w),
          InkWell(
            onTap: () => performSearch(controller.text),
            child: Container(
              width: 1.sh / 14,
              height: 1.sh / 14,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(64.r),
                color: greenColor,
              ),
              child: Icon(
                CupertinoIcons.search,
                size: 26.sp,
                color: whiteColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
