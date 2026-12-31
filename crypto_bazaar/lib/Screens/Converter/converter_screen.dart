import 'package:crypto_bazaar/Data/Model/crypto.dart';
import 'package:crypto_bazaar/number_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../Data/Constant/constant.dart';

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key, this.cryptoList});
  final List<Crypto>? cryptoList;

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  // دلار مثل یک ارز با قیمت ۱ در نظر گرفته می‌شود
  final Crypto usd = Crypto('usd', 'دلار آمریکا', 'USD', 0, 1, 0, 0, 0, 0);
  final amountController = TextEditingController(text: '1');
  List<Crypto> items = [];
  Crypto? from;
  Crypto? to;
  String result = '';

  @override
  void initState() {
    super.initState();
    items = [usd, ...?widget.cryptoList];
    from = items.length > 1 ? items[1] : usd;
    to = usd;
  }

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  void convert() {
    FocusManager.instance.primaryFocus?.unfocus();
    double? amount = parseNumber(amountController.text);
    setState(() {
      if (amount == null || to!.priceUsd == 0) {
        result = 'مقدار را وارد کنید';
        return;
      }
      double value = amount * from!.priceUsd / to!.priceUsd;
      int digits = value < 1 ? 8 : (to == usd ? 2 : 4);
      result = '${formatNumber(value, digits: digits)} ${to!.symbol}';
    });
  }

  void change(VoidCallback update) {
    setState(() {
      update();
      result = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: dark ? blackColor : whiteColor,
        appBar: AppBar(
          centerTitle: true,
          backgroundColor: dark ? blackColor : whiteColor,
          elevation: 0.0,
          title: Text(
            'تبدیل ارز',
            style: TextStyle(color: greenColor, fontSize: 20.sp),
          ),
        ),
        body: ListView(
          padding: EdgeInsets.symmetric(horizontal: 1.sw / 18, vertical: 12.h),
          children: [
            getCard(
              'از',
              from,
              (value) => change(() => from = value),
              TextField(
                controller: amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [ThousandsFormatter()],
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24.sp),
                onChanged: (_) => change(() {}),
                decoration: const InputDecoration(
                  hintText: '0',
                  border: InputBorder.none,
                ),
              ),
            ),
            SizedBox(height: 8.h),
            Center(
              child: IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: greenColor.withOpacity(0.15),
                ),
                onPressed: () => change(() {
                  final temp = from;
                  from = to;
                  to = temp;
                }),
                icon: Icon(Icons.swap_vert, color: greenColor, size: 28.sp),
              ),
            ),
            SizedBox(height: 8.h),
            getCard(
              'به',
              to,
              (value) => change(() => to = value),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    result.isEmpty ? '—' : result,
                    textDirection: TextDirection.ltr,
                    style: TextStyle(color: greenColor, fontSize: 24.sp),
                  ),
                ),
              ),
            ),
            SizedBox(height: 24.h),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: greenColor,
                foregroundColor: dark ? blackColor : whiteColor,
                minimumSize: Size.fromHeight(50.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
              ),
              onPressed: convert,
              child: Text('تبدیل', style: TextStyle(fontSize: 16.sp)),
            ),
          ],
        ),
      ),
    );
  }

  Widget getCard(
    String title,
    Crypto? value,
    ValueChanged<Crypto?> onChanged,
    Widget child,
  ) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: greenColor.withOpacity(0.4)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                title,
                style: TextStyle(color: greyColor, fontSize: 14.sp),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<Crypto>(
                    isExpanded: true,
                    menuMaxHeight: 300.h,
                    dropdownColor: dark ? blackColor : whiteColor,
                    value: value,
                    items: items
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text('${c.name} (${c.symbol})'),
                          ),
                        )
                        .toList(),
                    onChanged: onChanged,
                  ),
                ),
              ),
            ],
          ),
          child,
        ],
      ),
    );
  }
}
