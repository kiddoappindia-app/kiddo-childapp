import 'package:flutter/material.dart';
import 'package:kiddo_shared/models/store_v2.dart';
import 'package:kiddo_shared/services/store_engine_service.dart';
import 'package:kiddo_shared/services/logger.dart';

class ChildStoreProvider extends ChangeNotifier {
  final StoreEngineService _service = StoreEngineService();

  List<StoreItem> _items = [];
  List<StoreRedemption> _myRedemptions = [];
  bool _loading = false;
  String? _error;

  List<StoreItem> get items => _items;
  List<StoreRedemption> get myRedemptions => _myRedemptions;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> loadItems() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _items = await _service.getItems(status: 'active');
    } catch (e) {
      Logger.error('Failed to load store items: $e');
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> loadMyRedemptions(String childId) async {
    try {
      _myRedemptions = await _service.getRedemptions(childId: childId);
      notifyListeners();
    } catch (e) {
      Logger.error('Failed to load redemptions: $e');
    }
  }

  Future<void> redeemItem(String itemId, String childId) async {
    try {
      final redemption = await _service.redeem(itemId, childId: childId);
      _myRedemptions.insert(0, redemption);
      notifyListeners();
    } catch (e) {
      Logger.error('Failed to redeem item: $e');
      rethrow;
    }
  }

  /// Clears shop and redemption state for a different logged-in child.
  void reset() {
    _items = [];
    _myRedemptions = [];
    _loading = false;
    _error = null;
    notifyListeners();
  }
}
