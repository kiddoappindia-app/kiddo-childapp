import 'package:flutter/foundation.dart';
import 'package:kiddo_child/features/auth/presentation/controllers/auth_provider.dart';
import 'package:kiddo_child/features/avatar/data/repositories/avatar_repository.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';

class AvatarShopProvider extends ChangeNotifier {
  final AuthProvider _auth;

  List<AvatarItem> _storeItems = [];
  bool _loading = false;
  String? _error;

  AvatarShopProvider(this._auth);

  List<AvatarItem> get storeItems => _storeItems;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> fetchStore() async {
    _loading = true;
    notifyListeners();
    try {
      _storeItems = await AvatarRepository.fetchStore(forceRefresh: true);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> buyItem(String assetId) async {
    _loading = true;
    notifyListeners();
    try {
      await AvatarRepository.buyItem(assetId);
      await _auth.refreshProfile();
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
    _storeItems = [];
    _loading = false;
    _error = null;
    notifyListeners();
  }
}
