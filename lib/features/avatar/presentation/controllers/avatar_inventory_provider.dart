import 'package:flutter/foundation.dart';
import 'package:kiddo_child/features/avatar/data/repositories/avatar_repository.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_inventory.dart';

class AvatarInventoryProvider extends ChangeNotifier {
  List<AvatarItem> _inventoryItems = [];
  AvatarInventory? _fullInventory;
  bool _loading = false;
  String? _error;

  List<AvatarItem> get inventoryItems => _inventoryItems;
  AvatarInventory? get fullInventory => _fullInventory;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> fetchInventory() async {
    _loading = true;
    notifyListeners();
    try {
      _inventoryItems = await AvatarRepository.fetchInventory(
        forceRefresh: true,
      );
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> fetchFullInventory() async {
    _loading = true;
    notifyListeners();
    try {
      _fullInventory = await AvatarRepository.fetchFullInventory(
        forceRefresh: true,
      );
      _error = null;
    } catch (e) {
      _error = e.toString();
      await fetchInventory();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> equipToServer(String assetId) async {
    _loading = true;
    notifyListeners();
    try {
      await AvatarRepository.equipItem(assetId);
      await fetchInventory();
      _error = null;
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void reset() {
    _inventoryItems = [];
    _fullInventory = null;
    _loading = false;
    _error = null;
    notifyListeners();
  }
}
