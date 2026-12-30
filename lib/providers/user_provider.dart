import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../data/sample_address.dart';
import '../models/user_profile.dart';
import '../utils/constants.dart';
import '../utils/storage.dart';

/// Profile, reward coins, delivery pincode and appearance.
class UserProvider extends ChangeNotifier {
  UserProvider(this._storage) {
    load();
  }

  static const String _profileKey = 'profile';
  static const String _coinsKey = 'coins';
  static const String _coinLogKey = 'coin_log';
  static const String _settingsKey = 'settings';

  final Storage _storage;
  UserProfile _profile = const UserProfile();
  int _coins = AppConstants.welcomeCoins;
  List<CoinTransaction> _log = <CoinTransaction>[];
  String _pincode = kSampleAddress.pincode;
  ThemeMode _themeMode = ThemeMode.system;

  void load() {
    final Map<String, dynamic>? profile = _storage.readMap(_profileKey);
    _profile = profile == null
        ? const UserProfile()
        : UserProfile.fromJson(profile);
    final Map<String, dynamic>? coins = _storage.readMap(_coinsKey);
    if (coins == null) {
      _coins = AppConstants.welcomeCoins;
      _log = <CoinTransaction>[
        CoinTransaction(
          date: DateTime.now(),
          amount: AppConstants.welcomeCoins,
          note: 'Welcome bonus',
        ),
      ];
    } else {
      _coins = coins['balance'] as int? ?? 0;
      _log = _storage.readItems(_coinLogKey, CoinTransaction.fromJson);
    }
    final Map<String, dynamic>? settings = _storage.readMap(_settingsKey);
    _pincode = settings?['pincode'] as String? ?? kSampleAddress.pincode;
    _themeMode = ThemeMode.values.firstWhere(
      (ThemeMode m) => m.name == settings?['theme'],
      orElse: () => ThemeMode.system,
    );
    notifyListeners();
  }

  UserProfile get profile => _profile;
  int get coins => _coins;
  List<CoinTransaction> get coinLog => List<CoinTransaction>.unmodifiable(_log);
  String get pincode => _pincode;
  ThemeMode get themeMode => _themeMode;

  void updateProfile(UserProfile profile) {
    _profile = profile;
    _storage.write(_profileKey, profile.toJson());
    notifyListeners();
  }

  void earnCoins(int amount, String note) => _addCoins(amount.abs(), note);

  void redeemCoins(int amount, String note) =>
      _addCoins(-min(amount.abs(), _coins), note);

  void _addCoins(int amount, String note) {
    if (amount == 0) return;
    _coins += amount;
    _log.insert(
      0,
      CoinTransaction(date: DateTime.now(), amount: amount, note: note),
    );
    _storage.write(_coinsKey, <String, dynamic>{'balance': _coins});
    _storage.write(
      _coinLogKey,
      _log.map((CoinTransaction t) => t.toJson()).toList(),
    );
    notifyListeners();
  }

  void setPincode(String pincode) {
    _pincode = pincode;
    _saveSettings();
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    _saveSettings();
  }

  void _saveSettings() {
    _storage.write(_settingsKey, <String, dynamic>{
      'pincode': _pincode,
      'theme': _themeMode.name,
    });
    notifyListeners();
  }
}
