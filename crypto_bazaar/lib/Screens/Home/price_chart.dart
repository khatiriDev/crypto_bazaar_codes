import 'package:crypto_bazaar/Data/Service/crypto_service.dart';
import 'package:crypto_bazaar/number_format.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../Data/Constant/constant.dart';

enum ChartRange {
  day('۲۴ ساعت', 'm15', Duration(days: 1)),
  week('هفته', 'h2', Duration(days: 7)),
  month('ماه', 'h12', Duration(days: 30));

  const ChartRange(this.title, this.interval, this.duration);
  final String title;
  final String interval;
  final Duration duration;
}

class PriceChart extends StatefulWidget {
  const PriceChart({super.key, required this.id});
  final String id;

  @override
  State<PriceChart> createState() => _PriceChartState();
}

class _PriceChartState extends State<PriceChart> {
  ChartRange range = ChartRange.day;
  late Future<List<double>> history;

  @override
  void initState() {
    super.initState();
    load();
  }

  void load() {
    history = CryptoService.getHistory(
      widget.id,
      range.interval,
      range.duration,
    );
  }

  String price(double value) =>
      '\$${formatNumber(value, digits: value < 1 ? 6 : 2)}';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: ChartRange.values.map((item) {
            bool selected = item == range;
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: ChoiceChip(
                label: Text(item.title),
                selected: selected,
                showCheckmark: false,
                selectedColor: greenColor,
                labelStyle: TextStyle(
                  color: selected
                      ? (dark ? blackColor : whiteColor)
                      : greenColor,
                  fontSize: 12.sp,
                ),
                onSelected: (_) => setState(() {
                  range = item;
                  load();
                }),
              ),
            );
          }).toList(),
        ),
        SizedBox(height: 12.h),
        SizedBox(
          height: 200.h,
          child: FutureBuilder<List<double>>(
            future: history,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(
                  child: CircularProgressIndicator(color: greenColor),
                );
              }
              if (snapshot.hasError) {
                return Center(
                  child: TextButton.icon(
                    onPressed: () => setState(load),
                    icon: const Icon(Icons.refresh, color: greenColor),
                    label: const Text(
                      'خطا در دریافت نمودار، تلاش دوباره',
                      style: TextStyle(color: greenColor),
                    ),
                  ),
                );
              }
              return getChart(snapshot.data!);
            },
          ),
        ),
      ],
    );
  }

  Widget getChart(List<double> prices) {
    if (prices.length < 2) {
      return const Center(child: Text('داده‌ای برای نمایش وجود ندارد'));
    }
    Color color = prices.last >= prices.first ? greenColor : redColor;
    double min = prices.reduce((a, b) => a < b ? a : b);
    double max = prices.reduce((a, b) => a > b ? a : b);

    return Column(
      children: [
        Expanded(
          child: LineChart(
            LineChartData(
              titlesData: const FlTitlesData(show: false),
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  getTooltipColor: (_) => blackColor,
                  getTooltipItems: (spots) => spots
                      .map(
                        (s) => LineTooltipItem(
                          price(s.y),
                          TextStyle(color: whiteColor, fontSize: 12.sp),
                        ),
                      )
                      .toList(),
                ),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: [
                    for (int i = 0; i < prices.length; i++)
                      FlSpot(i.toDouble(), prices[i]),
                  ],
                  color: color,
                  barWidth: 2,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: color.withOpacity(0.12),
                  ),
                ),
              ],
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'کمترین: ${price(min)}',
              style: TextStyle(color: greyColor, fontSize: 11.sp),
            ),
            Text(
              'بیشترین: ${price(max)}',
              style: TextStyle(color: greyColor, fontSize: 11.sp),
            ),
          ],
        ),
      ],
    );
  }
}