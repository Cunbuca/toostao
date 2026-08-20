import 'package:flutter/material.dart';
import '../Constants/Colors.dart';
import '../Constants/TextStyles.dart';

import 'HomePage.dart';
import 'IncomeScreen.dart';
import 'ExpenseScreen.dart';
import 'ProfileScreen.dart';
import 'SettingsScreen.dart';

import '../Widgets/CustomAppBar.dart';
import '../Widgets/CustomBottomNavigation.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({
    super.key,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {

  final PageController _pageController = PageController(
    initialPage: 1,
  );

  int _currentIndex = 1;

  void _changePage(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: CustomAppBar(

        title: "Toostão",

        onProfilePressed: () {

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const ProfileScreen(),
            ),
          );
        },

        onSettingsPressed: () {

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const SettingsScreen(),
            ),
          );
        },

      ),

      body: PageView(

        controller: _pageController,

        onPageChanged: (index){

          setState(() {
            _currentIndex = index;
          });

        },

        children: const [

          IncomeScreen(),

          HomePage(),

          ExpenseScreen(),

        ],

      ),

      bottomNavigationBar: CustomBottomNavigation(

        selectedIndex: _currentIndex,

        onTap: (index){

          _changePage(index);

        },

      ),

    );
  }
}