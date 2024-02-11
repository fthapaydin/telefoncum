import 'package:flutter/material.dart';
import 'package:hexcolor/hexcolor.dart';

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
      backgroundColor: HexColor("#ffffff"),
      items: tabs
          .map((tab) => BottomNavigationBarItem(
                icon: tab.icon,
                label: tab.title,
              ))
          .toList(),
      currentIndex: activeTab,
      unselectedFontSize: 12.0,
      selectedFontSize: 13.0,
      iconSize: 24.0,
      unselectedItemColor: Colors.black,
      selectedItemColor: HexColor("#55a3e6"),
      onTap: (int index) => changeTab(index),
      type: BottomNavigationBarType.fixed, // Ensures labels are always visible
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