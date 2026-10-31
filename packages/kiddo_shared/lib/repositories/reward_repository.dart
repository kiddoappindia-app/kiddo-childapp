import 'package:kiddo_shared/models/reward_models.dart';
import 'package:kiddo_shared/models/reward.dart';
import 'package:kiddo_shared/services/reward_service.dart';
import 'package:kiddo_shared/api/api_service.dart';
import 'package:kiddo_shared/api/endpoints.dart';

class RewardRepository {
  RewardRepository._();

  // ── Wallet ────────────────────────────────────────────────────────────

  static Future<Wallet> fetchWallet() => RewardService.fetchWallet();

  static Future<Wallet> fetchWalletForChild(String childId) =>
      RewardService.fetchWalletForChild(childId);

  static Future<List<Reward>> fetchRewards() => RewardService.fetchRewards();

  static Future<dynamic> redeemReward(String rewardId) =>
      RewardService.redeemReward(rewardId);

  // ── Rules & Campaigns ─────────────────────────────────────────────────

  static Future<List<RewardRule>> fetchRules() => RewardService.fetchRules();

  static Future<List<RewardCampaign>> fetchCampaigns() =>
      RewardService.fetchCampaigns();

  // ── Transactions ──────────────────────────────────────────────────────

  static Future<List<RewardTransaction>> fetchTransactions({
    String? childId,
    int limit = 50,
    String? type,
  }) =>
      RewardService.fetchTransactions(childId: childId, limit: limit, type: type);

  static Future<List<RewardConversionRequest>> fetchConversionRequests({
    String? childId,
    String? status,
  }) =>
      RewardService.fetchConversionRequests(childId: childId, status: status);

  // ── Award / Spend / Convert ───────────────────────────────────────────

  static Future<RewardTransaction> awardRewardPoints({
    required String childId,
    required int points,
    required String action,
    String? ruleId,
    String source = 'system',
    String? sourceId,
    String? description,
  }) =>
      RewardService.awardRewardPoints(
        childId: childId,
        points: points,
        action: action,
        ruleId: ruleId,
        source: source,
        sourceId: sourceId,
        description: description,
      );

  static Future<RewardConversionRequest> convertRewardPoints({
    required String childId,
    required int rewardPointsToUse,
  }) =>
      RewardService.convertRewardPoints(
        childId: childId,
        rewardPointsToUse: rewardPointsToUse,
      );

  static Future<RewardTransaction> spendRedeemCoins({
    required String childId,
    required int coins,
    String? referenceType,
    String? referenceId,
    String? description,
  }) =>
      RewardService.spendRedeemCoins(
        childId: childId,
        coins: coins,
        referenceType: referenceType,
        referenceId: referenceId,
        description: description,
      );

  static Future<bool> validateBalance({
    required String childId,
    required int coins,
  }) =>
      RewardService.validateBalance(childId: childId, coins: coins);

  // ── Reward CRUD ───────────────────────────────────────────────────────

  static Future<void> createReward(Map<String, dynamic> body) =>
      ApiService.post(Endpoints.rewards, body: body);

  static Future<void> updateReward(String rewardId, Map<String, dynamic> body) =>
      ApiService.patch(Endpoints.rewardById(rewardId), body: body);

  static Future<void> deleteReward(String rewardId) =>
      ApiService.delete(Endpoints.rewardById(rewardId));

  // ── Game Rewards ──────────────────────────────────────────────────────

  static Future<Map<String, dynamic>?> claimGameReward(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      return await ApiService.post(endpoint, body: body);
    } catch (_) {
      return null;
    }
  }

  // ── Power-ups ─────────────────────────────────────────────────────────

  static Future<dynamic> fetchBrainBreakTip() =>
      ApiService.get(Endpoints.powerupsBrainBreakTip);

  static Future<void> completeBrainBreak() =>
      ApiService.post(Endpoints.powerupsBrainBreakComplete);

  static Future<dynamic> completeFocusSession(Map<String, dynamic> body) =>
      ApiService.post(Endpoints.powerupsFocusComplete(), body: body);

  static Future<dynamic> fetchKnowledgeQuest() =>
      ApiService.get(Endpoints.powerupsKnowledgeQuest);

  static Future<dynamic> answerKnowledgeQuest(Map<String, dynamic> body) =>
      ApiService.post(Endpoints.powerupsKnowledgeQuestAnswer, body: body);

  // ── Scroll ────────────────────────────────────────────────────────────

  static Future<void> claimScroll() =>
      ApiService.post(Endpoints.usersMeClaimScroll);
}
