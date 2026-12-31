import 'package:crypto_bazaar/Data/Model/crypto.dart';
import 'package:crypto_bazaar/Screens/Home/crypto_info_screen.dart';
import 'package:crypto_bazaar/Data/Service/crypto_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:crypto_bazaar/Screens/Home/portfolio_screen.dart';
import '../../Data/Constant/constant.dart';

enum SortType {
  rank('رتبه'),
  priceHigh('گران‌ترین'),
  priceLow('ارزان‌ترین'),
  gainers('بیشترین رشد'),
  losers('بیشترین ریزش');

  const SortType(this.title);
  final String title;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.cryptoList});
  final List<Crypto>? cryptoList;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  bool isBottom = false;
  SortType sortType = SortType.rank;
  List<Crypto>? get cryptoList => widget.cryptoList;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    if (cryptoList == null || cryptoList!.isEmpty) refresh();
  }

  Future<void> refresh() async {
    try {
      await CryptoService.refresh();
    } catch (e) {
      if (!mounted) return;
      setState(() => hasError = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('خطا در برقراری ارتباط با سرور'),
          action: SnackBarAction(label: 'تلاش دوباره', onPressed: retry),
        ),
      );
    }
  }

  void retry() {
    if (!mounted) return;
    setState(() => hasError = false);
    refresh();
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

  List<Crypto> getSortedList() {
    List<Crypto> list = List.of(cryptoList ?? []);

    switch (sortType) {
      case SortType.rank:
        list.sort((a, b) => a.rank.compareTo(b.rank));
      case SortType.priceHigh:
        list.sort((a, b) => b.priceUsd.compareTo(a.priceUsd));
      case SortType.priceLow:
        list.sort((a, b) => a.priceUsd.compareTo(b.priceUsd));
      case SortType.gainers:
        list = list.where((c) => c.changePercent24hr > 0).toList();
        list.sort((a, b) => b.changePercent24hr.compareTo(a.changePercent24hr));
      case SortType.losers:
        list = list.where((c) => c.changePercent24hr < 0).toList();
        list.sort((a, b) => a.changePercent24hr.compareTo(b.changePercent24hr));
    }
    return list;
  }

  void changeSort(SortType type) {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
    setState(() {
      sortType = type;
      isBottom = false;
    });
  }

  Widget getSortBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 1.sw / 32, vertical: 4.h),
      child: Row(
        children: SortType.values.map((type) {
          bool selected = type == sortType;
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: ChoiceChip(
              label: Text(type.title),
              selected: selected,
              showCheckmark: false,
              selectedColor: greenColor,
              backgroundColor: dark ? blackColor : whiteColor,
              side: const BorderSide(color: greenColor),
              labelStyle: TextStyle(
                color: selected ? (dark ? blackColor : whiteColor) : greenColor,
                fontSize: 12.sp,
              ),
              onSelected: (_) => changeSort(type),
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Crypto> items = getSortedList();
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
          actions: [
            IconButton(
              icon: Icon(
                CupertinoIcons.chart_pie_fill,
                color: greenColor,
                size: 24.sp,
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        PortfolioScreen(cryptoList: cryptoList ?? []),
                  ),
                );
              },
            ),
          ],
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
        body: Column(
          children: [
            getSortBar(),
            Expanded(
              child: RefreshIndicator(
                backgroundColor: dark ? blackColor : whiteColor,
                color: greenColor,
                onRefresh: refresh,
                child: cryptoList == null || cryptoList!.isEmpty
                    ? Center(
                        child: hasError
                            ? ElevatedButton(
                                onPressed: retry,
                                child: const Text('خطا در اتصال، تلاش دوباره'),
                              )
                            : const CircularProgressIndicator(
                                color: greenColor,
                              ),
                      )
                    : Directionality(
                        textDirection: TextDirection.ltr,
                        child: ListView.builder(
                          controller: _scrollController,
                          physics: const BouncingScrollPhysics(),
                          itemCount: items.length,
                          itemBuilder: (BuildContext context, int index) {
                            Crypto crypto = items[index];
                            return getItem(crypto, cryptoList!.indexOf(crypto));
                          },
                        ),
                      ),
              ),
            ),
          ],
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
