import 'package:flutter/material.dart';

class HomeProvider extends ChangeNotifier {
  int selectedIndex = 0;
  List<String> items = [
    'Explore',
    'Favorites',
    'Profile',
    'Explore',
    'Favorites',
    'Profile',
    'Explore',
    'Favorites',
    'Profile',
  ];

  void updateIndex(int index) {
    selectedIndex = index;
    notifyListeners();
  }
}
