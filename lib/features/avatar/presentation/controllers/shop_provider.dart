import 'package:flutter/material.dart';
import 'package:kiddo_shared/models/shop_item.dart';
import 'package:kiddo_shared/api/api_service.dart';
import 'package:kiddo_child/features/auth/presentation/controllers/auth_provider.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_shared/api/endpoints.dart';

class ShopProvider extends ChangeNotifier {
  List<ShopItem> _items = [];
  bool _loading = false;
  String? _error;

  List<ShopItem> get items => _items;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> fetchItems() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.get(Endpoints.shopItems);
      _items = (response as List)
          .map((item) => ShopItem.fromJson(item))
          .toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> purchaseItem(BuildContext context, String itemId) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      await ApiService.post(Endpoints.shopPurchase, body: {'itemId': itemId});
      // Update the user in AuthProvider
      await auth.refreshProfile();

      _items = _items.toList(); // Trigger UI refresh
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> equipItem(BuildContext context, String itemId) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      await ApiService.post(Endpoints.shopEquip, body: {'itemId': itemId});
      await auth.refreshProfile();
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
