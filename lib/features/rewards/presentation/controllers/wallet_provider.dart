import 'package:flutter/material.dart';
import 'package:kiddo_shared/models/reward_models.dart';
import 'package:kiddo_shared/models/reward.dart';
import 'package:kiddo_child/features/rewards/data/repositories/reward_repository.dart';
import 'package:kiddo_shared/constants/economy_constants.dart';
import 'package:kiddo_shared/services/logger.dart';

class WalletProvider extends ChangeNotifier {
  Wallet? _wallet;
  List<RewardRule> _rules = [];
  List<RewardTransaction> _transactions = [];
  List<RewardConversionRequest> _conversionRequests = [];
  List<RewardCampaign> _campaigns = [];
  bool _loading = false;
  String? _error;

  Wallet? get wallet => _wallet;
  int get rewardPoints => _wallet?.rewardPoints ?? 0;
  int get redeemCoins => _wallet?.redeemCoins ?? 0;
  int get lifetimeRewardPoints => _wallet?.lifetimeRewardPoints ?? 0;
  int get lifetimeRedeemCoins => _wallet?.lifetimeRedeemCoins ?? 0;
  int get currentLevel => _wallet?.currentLevel ?? 1;
  int get experiencePoints => _wallet?.experiencePoints ?? 0;
  bool get isActive => _wallet?.isActive ?? false;
  bool get isFrozen => _wallet?.isFrozen ?? false;
  List<RewardRule> get rules => _rules;
  List<RewardTransaction> get transactions => _transactions;
  List<RewardConversionRequest> get conversionRequests => _conversionRequests;
  List<RewardCampaign> get campaigns => _campaigns;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> refreshAll({String? childId}) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        childId != null
            ? RewardRepository.fetchWalletForChild(childId)
            : RewardRepository.fetchWallet(),
        RewardRepository.fetchRules(),
        RewardRepository.fetchCampaigns(),
      ]);

      _wallet = results[0] as Wallet;
      _rules = results[1] as List<RewardRule>;
      _campaigns = results[2] as List<RewardCampaign>;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> fetchWallet({String? childId}) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _wallet = childId != null
          ? await RewardRepository.fetchWalletForChild(childId)
          : await RewardRepository.fetchWallet();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> fetchRules() async {
    try {
      _rules = await RewardRepository.fetchRules();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> fetchTransactions({
    String? childId,
    int limit = EconomyConstants.defaultPageLimit,
    String? type,
  }) async {
    try {
      _transactions = await RewardRepository.fetchTransactions(
        childId: childId,
        limit: limit,
        type: type,
      );
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> fetchConversionRequests({
    String? childId,
    String? status,
  }) async {
    try {
      _conversionRequests = await RewardRepository.fetchConversionRequests(
        childId: childId,
        status: status,
      );
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<RewardTransaction?> awardRewardPoints({
    required String childId,
    required int points,
    required String action,
    String? ruleId,
    String source = 'system',
    String? sourceId,
    String? description,
  }) async {
    try {
      final txn = await RewardRepository.awardRewardPoints(
        childId: childId,
        points: points,
        action: action,
        ruleId: ruleId,
        source: source,
        sourceId: sourceId,
        description: description,
      );
      await fetchWallet(childId: childId);
      return txn;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<RewardConversionRequest?> convertRewardPoints({
    required String childId,
    required int rewardPointsToUse,
  }) async {
    try {
      final req = await RewardRepository.convertRewardPoints(
        childId: childId,
        rewardPointsToUse: rewardPointsToUse,
      );
      await fetchWallet(childId: childId);
      return req;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<RewardTransaction?> spendRedeemCoins({
    required String childId,
    required int coins,
    String? referenceType,
    String? referenceId,
    String? description,
  }) async {
    try {
      final txn = await RewardRepository.spendRedeemCoins(
        childId: childId,
        coins: coins,
        referenceType: referenceType,
        referenceId: referenceId,
        description: description,
      );
      await fetchWallet(childId: childId);
      return txn;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<Map<String, dynamic>?> claimGameReward(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      return await RewardRepository.claimGameReward(endpoint, body);
    } catch (e) {
      Logger.error('Failed to claim game reward: $e');
      return null;
    }
  }

  // ── Reward CRUD ───────────────────────────────────────────────────────

  List<Reward> _rewards = [];
  List<Reward> get rewardsList => _rewards;

  Future<void> fetchRewards({String? childId}) async {
    try {
      _rewards = await RewardRepository.fetchRewards();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> createReward(Map<String, dynamic> body) async {
    try {
      await RewardRepository.createReward(body);
      await fetchRewards();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateReward(String rewardId, Map<String, dynamic> body) async {
    try {
      await RewardRepository.updateReward(rewardId, body);
      await fetchRewards();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteReward(String rewardId) async {
    try {
      await RewardRepository.deleteReward(rewardId);
      await fetchRewards();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> redeemReward(String rewardId) async {
    try {
      await RewardRepository.redeemReward(rewardId);
      await fetchRewards();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> claimScroll() async {
    try {
      await RewardRepository.claimScroll();
    } catch (e) {
      Logger.error('Failed to claim scroll: $e');
    }
  }

  // ── Power-ups ─────────────────────────────────────────────────────────

  Future<dynamic> fetchBrainBreakTip() async {
    try {
      return await RewardRepository.fetchBrainBreakTip();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<void> completeBrainBreak() async {
    try {
      await RewardRepository.completeBrainBreak();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<dynamic> completeFocusSession(Map<String, dynamic> body) async {
    try {
      return await RewardRepository.completeFocusSession(body);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<dynamic> fetchKnowledgeQuest() async {
    try {
      return await RewardRepository.fetchKnowledgeQuest();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<dynamic> answerKnowledgeQuest(Map<String, dynamic> body) async {
    try {
      return await RewardRepository.answerKnowledgeQuest(body);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> validateBalance({
    required String childId,
    required int coins,
  }) async {
    try {
      return await RewardRepository.validateBalance(
        childId: childId,
        coins: coins,
      );
    } catch (e) {
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void reset() {
    _wallet = null;
    _rules = [];
    _transactions = [];
    _conversionRequests = [];
    _campaigns = [];
    _loading = false;
    _error = null;
    notifyListeners();
  }
}
