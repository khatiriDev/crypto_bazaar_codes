import 'package:crypto_bazaar/Data/Model/crypto.dart';
import 'package:crypto_bazaar/Screens/Home/home_screen.dart';
import 'package:crypto_bazaar/Screens/Profile/profile_screen.dart';
import 'package:crypto_bazaar/Screens/Search/search_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart'; // اضافه شدن پکیج
import 'package:crypto_bazaar/Screens/Converter/converter_screen.dart';
import '../../Data/Constant/constant.dart';
import 'package:crypto_bazaar/Data/Service/crypto_service.dart';

class MainScreen extends StatefulWidget {
  MainScreen({super.key, this.cryptoList});
  final List<Crypto>? cryptoList;

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  @override
  void initState() {
    super.initState();
    CryptoService.cryptoList.value = widget.cryptoList ?? [];
  }

  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: selectedIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        setState(() {
          selectedIndex = 0;
        });
      },
      child: Scaffold(
        bottomNavigationBar: Container(
          color: dark
              ? Colors.grey.withOpacity(0.25)
              : Colors.grey.withOpacity(0.45),
          child: BottomNavigationBar(
            backgroundColor: dark ? blackColor : whiteColor,
            currentIndex: selectedIndex,
            onTap: (int index) {
              setState(() {
                selectedIndex = index;
              });
            },
            fixedColor: dark ? blackColor : whiteColor,
            showSelectedLabels: false,
            showUnselectedLabels: false,
            selectedIconTheme: const IconThemeData(color: greenColor),
            unselectedIconTheme: const IconThemeData(color: greyColor),
            elevation: 0.0,
            type: BottomNavigationBarType.fixed,
            items: [
              BottomNavigationBarItem(
                icon: Image.asset(
                  imagePath[0],
                  color: selectedIndex == 0 ? greenColor : greyColor,
                  height: selectedIndex == 0 ? 25.h : 23.h,
                ),
                label: 'home',
              ),
              BottomNavigationBarItem(
                icon: Image.asset(
                  imagePath[1],
                  color: selectedIndex == 1 ? greenColor : greyColor,
                  height: selectedIndex == 1 ? 25.h : 23.h,
                ),
                label: 'search',
              ),

              BottomNavigationBarItem(
                icon: Icon(
                  Icons.currency_exchange,
                  size: selectedIndex == 2 ? 25.h : 23.h,
                  color: selectedIndex == 2 ? greenColor : greyColor,
                ),
                label: 'converter',
              ),
              BottomNavigationBarItem(
                icon: Image.asset(
                  imagePath[2],
                  color: selectedIndex == 3 ? greenColor : greyColor,
                  height: selectedIndex == 3 ? 25.h : 23.h,
                ),
                label: 'profile',
              ),
            ],
          ),
        ),
        body: ValueListenableBuilder<List<Crypto>>(
          valueListenable: CryptoService.cryptoList,
          builder: (context, list, _) =>
              IndexedStack(index: selectedIndex, children: getLayout(list)),
        ),
      ),
    );
  }

  List<Widget> getLayout(List<Crypto> list) {
    return <Widget>[
      HomeScreen(cryptoList: list),
      SearchScreen(key: ValueKey(('search', list)), cryptoList: list),
      ConverterScreen(key: ValueKey(('converter', list)), cryptoList: list),
      ProfileScreen(key: ValueKey(('profile', list)), cryptoList: list),
    ];
  }
}
