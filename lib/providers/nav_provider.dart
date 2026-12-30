import 'package:flutter/foundation.dart';

/// Which bottom-navigation tab is showing.
class NavProvider extends ChangeNotifier {
  static const int home = 0;
  static const int categories = 1;
  static const int express = 2;
  static const int orders = 3;
  static const int account = 4;

  int _index = home;
  String? _categoryId;

  int get index => _index;

  /// Category requested for the Categories tab.
  String? get categoryId => _categoryId;

  void go(int index) {
    _index = index;
    notifyListeners();
  }

  void openCategory(String categoryId) {
    _categoryId = categoryId;
    _index = categories;
    notifyListeners();
  }
}
