import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:easy_localization/easy_localization.dart';

import 'package:smartcrop_care/screens/community_screen.dart';
import 'package:smartcrop_care/screens/care_home_screen.dart';
import 'package:smartcrop_care/screens/sitting_screen.dart';
import 'package:smartcrop_care/screens/weather_forcast.dart';

class BottomNavBar extends StatefulWidget {
  const BottomNavBar({super.key});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  int _index = 0;

  final screens = const [
    SmartCropHome(),
    WeatherScreen(),
    CommunityScreen(),
    FarmerSettingsScreen(),
  ];

  Future<bool> _onWillPop() async {
    if (_index != 0) {
      setState(() => _index = 0);
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,

      child: Scaffold(
        body: IndexedStack(index: _index, children: screens),

        // 🔥 IMPORTANT FIX HERE
        bottomNavigationBar: KeyedSubtree(
          key: ValueKey(context.locale), // 👈 THIS FIXES YOUR ISSUE

          child: CurvedNavigationBar(
            backgroundColor: Colors.transparent,
            color: Colors.white,
            height: 65,
            index: _index,

            onTap: (i) => setState(() => _index = i),

            items: [
              _buildItem(Icons.home, 'home'.tr(), 0),
              _buildItem(Icons.cloud, 'weather'.tr(), 1),
              _buildItem(Icons.groups, 'community'.tr(), 2),
              _buildItem(Icons.settings, 'settings'.tr(), 3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItem(IconData icon, String label, int index) {
    final isActive = _index == index;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: isActive ? Colors.green : Colors.grey, size: 26),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isActive ? Colors.green : Colors.grey,
          ),
        ),
      ],
    );
  }
}
