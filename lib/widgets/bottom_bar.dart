import 'package:flutter/material.dart';
import 'package:telefoncum/constants/config.dart';

class CustomBottomBar extends StatelessWidget {
  const CustomBottomBar({
    Key? key,
    required this.activeTab,
    required this.changeTab,
    required this.tabs,
  }) : super(key: key);

  final int activeTab;
  final List<TabItem> tabs;
  final Function(int) changeTab;

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      //backgroundColor: HexColor("212121"),
      items: tabs
          .map((tab) => BottomNavigationBarItem(
                icon: tab.icon,
                label: tab.title,
              ))
          .toList(),
      currentIndex: activeTab,
      //unselectedFontSize: 12.0,
      //selectedFontSize: 13.0,
      //unselectedItemColor: Colors.white54,
      selectedItemColor: ConfigConstant.primaryColor,
      onTap: (int index) => changeTab(index),
     // type: BottomNavigationBarType.fixed, // Ensures labels are always visible
    );
  }
}

class TabItem {
  final String title;
  final Widget content;
  final Widget icon;

  TabItem({
    required this.title,
    required this.content,
    required this.icon,
  });
}