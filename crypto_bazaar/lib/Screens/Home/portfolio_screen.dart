import 'package:crypto_bazaar/Data/Model/crypto.dart';
import 'package:crypto_bazaar/number_format.dart';
import 'package:crypto_bazaar/portfolio.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../Data/Constant/constant.dart';

const List<Color> chartColors = [
  greenColor,
  Color(0xFF5B8DEF),
  Color(0xFFF2B84B),
  redColor,
  Color(0xFFA77BF3),
  Color(0xFF4DD0E1),
  greyColor,
];

class PortfolioScreen extends StatelessWidget {
  const PortfolioScreen({super.key, required this.cryptoList});
  final List<Crypto> cryptoList;

  // اگر ارز در لیست نبود، قیمت خرید نمایش داده می‌شود
  double currentPrice(Portfolio item) {
    for (var crypto in cryptoList) {
      if (crypto.id == item.id) return crypto.priceUsd;
    }
    return item.buyPrice;
  }

  void openSheet(BuildContext context, {Portfolio? item}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: dark ? blackColor : whiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (context) => AddAssetSheet(cryptoList: cryptoList, item: item),
    );
  }

  void confirmDelete(BuildContext context, Portfolio item) {
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: dark ? blackColor : whiteColor,
          title: Text('حذف ${item.name}؟'),
          content: const Text('این دارایی از پورتفولیو حذف می‌شود.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('لغو', style: TextStyle(color: greyColor)),
            ),
            TextButton(
              onPressed: () {
                item.delete();
                Navigator.pop(context);
              },
              child: const Text('حذف', style: TextStyle(color: redColor)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<Portfolio>('portfolio');

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: dark ? blackColor : whiteColor,
        appBar: AppBar(
          centerTitle: true,
          backgroundColor: dark ? blackColor : whiteColor,
          title: Text(
            'پورتفولیو',
            style: TextStyle(color: greenColor, fontSize: 20.sp),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: greenColor,
          foregroundColor: dark ? blackColor : whiteColor,
          onPressed: () {
            openSheet(context);
          },
          child: Icon(CupertinoIcons.add, size: 26.sp),
        ),
        body: ValueListenableBuilder(
          valueListenable: box.listenable(),
          builder: (context, Box<Portfolio> box, _) {
            final items = box.values.toList();
            items.sort(
              (a, b) => (b.amount * currentPrice(b)).compareTo(
                a.amount * currentPrice(a),
              ),
            );
            if (items.isEmpty) {
              return Center(
                child: Text(
                  'با دکمه + اولین دارایی خود را اضافه کنید',
                  style: TextStyle(color: greyColor, fontSize: 14.sp),
                ),
              );
            }

            double totalValue = 0;
            double totalCost = 0;
            for (var item in items) {
              totalValue += item.amount * currentPrice(item);
              totalCost += item.amount * item.buyPrice;
            }

            return ListView(
              padding: EdgeInsets.fromLTRB(
                16.w,
                8.h,
                16.w,
                MediaQuery.of(context).padding.bottom + 80.h,
              ),
              children: [
                Text(
                  'ارزش کل دارایی',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: greyColor, fontSize: 13.sp),
                ),
                Text(
                  '\$${formatNumber(totalValue)}',
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(color: greenColor, fontSize: 24.sp),
                ),
                getProfit(totalValue - totalCost, totalCost),
                SizedBox(
                  height: 200.h,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 40.r,
                      sections: [
                        for (int i = 0; i < items.length; i++)
                          PieChartSectionData(
                            value: items[i].amount * currentPrice(items[i]),
                            color: chartColors[i % chartColors.length],
                            radius: 50.r,
                            showTitle: false,
                          ),
                      ],
                    ),
                  ),
                ),
                for (int i = 0; i < items.length; i++)
                  getItem(context, items[i], i, totalValue),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget getProfit(double profit, double cost) {
    double percent = profit / cost * 100;
    String sign = profit >= 0 ? '+' : '-';
    return Text(
      '$sign\$${formatNumber(profit.abs())} (${percent.toStringAsFixed(2)}%)',
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      style: TextStyle(
        color: profit >= 0 ? greenColor : redColor,
        fontSize: 13.sp,
      ),
    );
  }

  Widget getItem(
    BuildContext context,
    Portfolio item,
    int index,
    double totalValue,
  ) {
    double price = currentPrice(item);
    double value = item.amount * price;
    double cost = item.amount * item.buyPrice;
    double share = value / totalValue * 100;

    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: greyColor.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 6.r,
                backgroundColor: chartColors[index % chartColors.length],
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  '${item.name} (${share.toStringAsFixed(1)}%)',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: greenColor, fontSize: 14.sp),
                ),
              ),
              Text(
                '\$${formatNumber(value)}',
                textDirection: TextDirection.ltr,
                style: TextStyle(fontSize: 14.sp),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          getRow('مقدار', '${formatAmount(item.amount)} ${item.symbol}'),
          getRow('قیمت خرید', '\$${formatPrice(item.buyPrice)}'),
          getRow('قیمت فعلی', '\$${formatPrice(price)}'),
          Row(
            children: [
              getProfit(value - cost, cost),
              const Spacer(),
              IconButton(
                tooltip: 'ویرایش',
                onPressed: () => openSheet(context, item: item),
                icon: Icon(Icons.edit_outlined, color: greenColor, size: 20.sp),
              ),
              IconButton(
                tooltip: 'حذف',
                onPressed: () => confirmDelete(context, item),
                icon: Icon(Icons.delete_outline, color: redColor, size: 20.sp),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String formatPrice(double price) {
    return price < 1 ? formatAmount(price) : formatNumber(price);
  }

  Widget getRow(String title, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(color: greyColor, fontSize: 12.sp),
          ),
          Text(
            value,
            textDirection: TextDirection.ltr,
            style: TextStyle(fontSize: 12.sp),
          ),
        ],
      ),
    );
  }
}

class AddAssetSheet extends StatefulWidget {
  const AddAssetSheet({super.key, required this.cryptoList, this.item});
  final List<Crypto> cryptoList;
  final Portfolio? item;

  @override
  State<AddAssetSheet> createState() => _AddAssetSheetState();
}

class _AddAssetSheetState extends State<AddAssetSheet> {
  final amountController = TextEditingController();
  final priceController = TextEditingController();
  Crypto? selected;
  String? error;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    if (item != null) {
      amountController.text = formatAmount(item.amount);
      priceController.text = formatAmount(item.buyPrice);
    }
  }

  @override
  void dispose() {
    amountController.dispose();
    priceController.dispose();
    super.dispose();
  }

  // ویرایش: جایگزینی مقدارها / خرید دوباره: میانگین قیمت خرید
  void save() {
    final box = Hive.box<Portfolio>('portfolio');
    final item = widget.item;
    String? id = item?.id ?? selected?.id;
    double? amount = parseNumber(amountController.text);
    double? price = parseNumber(priceController.text);
    if (id == null ||
        amount == null ||
        price == null ||
        amount <= 0 ||
        price <= 0) {
      setState(() => error = 'ارز، مقدار و قیمت را درست وارد کنید');
      return;
    }

    final old = box.get(id);
    if (item == null && old != null) {
      double total = old.amount + amount;
      price = (old.amount * old.buyPrice + amount * price) / total;
      amount = total;
    }
    box.put(
      id,
      Portfolio(
        id: id,
        name: item?.name ?? selected!.name,
        symbol: item?.symbol ?? selected!.symbol,
        amount: amount,
        buyPrice: price,
      ),
    );
    Navigator.pop(context);
  }

  InputDecoration fieldStyle(String label) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14.r),
      borderSide: BorderSide(color: color),
    );
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: greyColor, fontSize: 13.sp),
      enabledBorder: border(greyColor.withOpacity(0.4)),
      focusedBorder: border(greenColor),
    );
  }

  Widget getField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [ThousandsFormatter()],
      textDirection: TextDirection.ltr,
      onChanged: (_) => setState(() {}),
      decoration: fieldStyle(label),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    double total =
        (parseNumber(amountController.text) ?? 0) *
        (parseNumber(priceController.text) ?? 0);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        // فاصله از کیبورد و دکمه‌های نویگیشن گوشی
        padding: EdgeInsets.fromLTRB(
          20.w,
          12.h,
          20.w,
          media.viewInsets.bottom + media.padding.bottom + 16.h,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: greyColor.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              widget.item == null
                  ? 'افزودن دارایی'
                  : 'ویرایش ${widget.item!.name}',
              textAlign: TextAlign.center,
              style: TextStyle(color: greenColor, fontSize: 18.sp),
            ),
            SizedBox(height: 20.h),
            if (widget.item == null)
              DropdownButtonFormField<Crypto>(
                isExpanded: true,
                menuMaxHeight: 300.h,
                dropdownColor: dark ? blackColor : whiteColor,
                decoration: fieldStyle('انتخاب ارز'),
                items: widget.cryptoList
                    .map(
                      (c) => DropdownMenuItem(
                        value: c,
                        child: Text('${c.name} (${c.symbol})'),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() => selected = value);
                  double price = value!.priceUsd;
                  priceController.text = price < 1
                      ? formatAmount(price)
                      : formatNumber(price);
                },
              ),
            SizedBox(height: 14.h),
            getField(amountController, 'مقدار'),
            SizedBox(height: 14.h),
            getField(priceController, 'قیمت خرید (دلار)'),
            SizedBox(height: 14.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'مجموع خرید',
                  style: TextStyle(color: greyColor, fontSize: 13.sp),
                ),
                Text(
                  '\$${formatNumber(total)}',
                  textDirection: TextDirection.ltr,
                  style: TextStyle(color: greenColor, fontSize: 16.sp),
                ),
              ],
            ),
            if (error != null)
              Padding(
                padding: EdgeInsets.only(top: 10.h),
                child: Text(
                  error!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: redColor, fontSize: 12.sp),
                ),
              ),
            SizedBox(height: 18.h),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: greenColor,
                foregroundColor: dark ? blackColor : whiteColor,
                minimumSize: Size.fromHeight(48.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
              ),
              onPressed: save,
              child: Text('ذخیره', style: TextStyle(fontSize: 15.sp)),
            ),
          ],
        ),
      ),
    );
  }
}
