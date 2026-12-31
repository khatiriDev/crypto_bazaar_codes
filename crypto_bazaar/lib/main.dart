import 'package:crypto_bazaar/Screens/Main/onboarding_screen.dart';
import 'package:crypto_bazaar/favorite.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:crypto_bazaar/portfolio.dart';
import 'Data/Constant/constant.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      systemNavigationBarIconBrightness: Brightness.light,
      systemNavigationBarColor: blackColor,
      statusBarIconBrightness: Brightness.light,
      statusBarColor: blackColor,
    ),
  );
  await Hive.initFlutter();
  Hive.registerAdapter(FavoriteAdapter());
  await Hive.openBox<Favorite>('favorite');
  Hive.registerAdapter(PortfolioAdapter());
  await Hive.openBox<Portfolio>('portfolio');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      minTextAdapt: true,
      designSize: Size(360, 690),
      child: MaterialApp(
        title: 'CryptoBazzar',
        theme: dark ? darkTheme : lightTheme,
        debugShowCheckedModeBanner: false,
        home: MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(1.1)),
          child: OnboardingSplash(),
        ),
      ),
    );
  }
}
