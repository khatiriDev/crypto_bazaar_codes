import 'package:crypto_bazaar/Data/Model/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class CryptoService {
  static const List<String> _apiKeys = [
    'a4aed3c14f2a2aab10de23318231794e7580c2d2a57ae68b30db998b0157cbb6',
    '76beb2a7c3c5e6a3d145dc32e1e5c641207976bc5acd3ea5b2aa74a158346f19',
  ];

  // کلیدی که آخرین بار جواب داده است
  static int _keyIndex = 0;

  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://rest.coincap.io/v3',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  // لیست مشترک قیمت‌ها بین همه صفحه‌ها
  static final ValueNotifier<List<Crypto>> cryptoList = ValueNotifier([]);

  // اگر سرور کلید فعلی را رد کرد، کلید بعدی امتحان می‌شود
  static Future<Response> _get(
    String path, [
    Map<String, dynamic> query = const {},
  ]) async {
    int index = _keyIndex;
    for (int attempt = 1; ; attempt++) {
      try {
        var response = await _dio.get(
          path,
          queryParameters: {...query, 'apiKey': _apiKeys[index]},
        );
        _keyIndex = index;
        return response;
      } on DioException catch (e) {
        // قطعی اینترنت (بدون پاسخ سرور) با تعویض کلید حل نمی‌شود
        if (e.response == null || attempt == _apiKeys.length) rethrow;
        index = (index + 1) % _apiKeys.length;
      }
    }
  }

  static Future<List<Crypto>> getAssets() async {
    var response = await _get('/assets');
    return response.data['data']
        .map<Crypto>((jsonMapObject) => Crypto.fromMapJson(jsonMapObject))
        .toList();
  }

  static Future<void> refresh() async {
    cryptoList.value = await getAssets();
  }

  static Future<List<double>> getHistory(
    String id,
    String interval,
    Duration range,
  ) async {
    final now = DateTime.now();
    var response = await _get('/assets/$id/history', {
      'interval': interval,
      'start': now.subtract(range).millisecondsSinceEpoch,
      'end': now.millisecondsSinceEpoch,
    });
    return response.data['data']
        .map<double>((item) => double.parse(item['priceUsd']))
        .toList();
  }
}