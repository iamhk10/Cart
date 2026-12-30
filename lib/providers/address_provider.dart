import 'package:flutter/foundation.dart';

import '../data/sample_address.dart';
import '../models/address.dart';
import '../utils/storage.dart';

class AddressProvider extends ChangeNotifier {
  AddressProvider(this._storage) {
    load();
  }

  static const String _listKey = 'addresses';
  static const String _selectedKey = 'selected_address';

  final Storage _storage;
  List<Address> _addresses = <Address>[];
  String? _selectedId;

  void load() {
    // The sample address is seeded only on first run, so deleting it sticks.
    _addresses = _storage.has(_listKey)
        ? _storage.readItems(_listKey, Address.fromJson)
        : <Address>[kSampleAddress];
    _selectedId = _storage.readMap(_selectedKey)?['id'] as String?;
    notifyListeners();
  }

  List<Address> get addresses => List<Address>.unmodifiable(_addresses);

  Address? get selected {
    if (_addresses.isEmpty) return null;
    return _addresses.firstWhere(
      (Address a) => a.id == _selectedId,
      orElse: () => _addresses.first,
    );
  }

  String newId() => 'addr-${DateTime.now().microsecondsSinceEpoch}';

  /// Adds a new address or replaces the one with the same id, and selects it.
  void save(Address address) {
    final int index = _addresses.indexWhere((Address a) => a.id == address.id);
    if (index >= 0) {
      _addresses[index] = address;
    } else {
      _addresses.add(address);
    }
    _selectedId = address.id;
    _commit();
  }

  void select(String id) {
    _selectedId = id;
    _commit();
  }

  void delete(String id) {
    _addresses.removeWhere((Address a) => a.id == id);
    if (_selectedId == id) _selectedId = null;
    _commit();
  }

  void _commit() {
    _storage.write(_listKey, _addresses.map((Address a) => a.toJson()).toList());
    _storage.write(_selectedKey, <String, dynamic>{'id': _selectedId});
    notifyListeners();
  }
}
