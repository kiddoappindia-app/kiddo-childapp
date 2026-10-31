import 'package:kiddo_shared/models/reward_models.dart';
import 'package:kiddo_shared/models/reward.dart';
import 'package:kiddo_shared/api/api_service.dart';
import 'package:kiddo_shared/api/endpoints.dart';
import 'package:kiddo_shared/services/notification_service.dart';
import 'package:kiddo_shared/services/logger.dart';

class RewardService {
  RewardService._();

  // ---------------------------------------------------------------------------
  // Wallet
  // ---------------------------------------------------------------------------

  /// Fetch wallet for the current child
  static Future<Wallet> fetchWallet() async {
    final data = await ApiService.get(Endpoints.wallet);
    return Wallet.fromJson(data);
  }

  /// Fetch wallet by child ID (parent/teacher/admin)
  static Future<Wallet> fetchWalletForChild(String childId) async {
    final data = await ApiService.get(Endpoints.walletById(childId));
    return Wallet.fromJson(data);
  }

  /// Fetch the reward catalog (child dashboard)
  static Future<List<Reward>> fetchRewards() async {
    final data = await ApiService.get(Endpoints.rewards);
    return (data as List).map((j) => Reward.fromJson(j)).toList();
  }

  /// Redeem a reward by ID (child dashboard)
  static Future<dynamic> redeemReward(String rewardId) async {
    return ApiService.post(Endpoints.rewardRedeem(rewardId));
  }

  // ---------------------------------------------------------------------------
  // Reward Rules
  // ---------------------------------------------------------------------------

  /// Fetch all reward rules
  static Future<List<RewardRule>> fetchRules() async {
    final data = await ApiService.get(Endpoints.walletRules);
    return (data as List).map((j) => RewardRule.fromJson(j)).toList();
  }

  /// Fetch a specific rule by action name
  static Future<RewardRule?> fetchRuleByAction(String action) async {
    try {
      final data = await ApiService.get(Endpoints.walletRuleByAction(action));
      return RewardRule.fromJson(data);
    } catch (e) {
      Logger.error('Failed to fetch reward rule: $e');
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // Reward Events
  // ---------------------------------------------------------------------------

  /// Log a reward event (idempotent Ã¢â‚¬â€ backend deduplicates by sourceId + action)
  static Future<RewardEvent> logEvent({
    required String childId,
    required String action,
    required int points,
    String? ruleId,
    String source = 'system',
    String? sourceId,
    double multiplier = 1.0,
  }) async {
    final totalPoints = (points * multiplier).round();
    final data = await ApiService.post(
      Endpoints.walletEvents,
      body: {
        'childId': childId,
        'action': action,
        'points': points,
        'ruleId': ruleId,
        'source': source,
        'sourceId': sourceId,
        'multiplier': multiplier,
        'totalPoints': totalPoints,
      },
    );
    return RewardEvent.fromJson(data);
  }

  // ---------------------------------------------------------------------------
  // Award / Spend / Convert / Refund / Reverse
  // ---------------------------------------------------------------------------

  /// Award reward points to a child.
  /// This is the ONLY way RP should be added to any wallet.
  static Future<RewardTransaction> awardRewardPoints({
    required String childId,
    required int points,
    required String action,
    String? ruleId,
    String source = 'system',
    String? sourceId,
    String? description,
  }) async {
    final data = await ApiService.post(
      Endpoints.walletAward,
      body: {
        'childId': childId,
        'points': points,
        'action': action,
        'ruleId': ruleId,
        'source': source,
        'sourceId': sourceId,
        'description': description,
      },
    );
    final txn = RewardTransaction.fromJson(data);
    _notifyRewardEarned(childId, points, action);
    return txn;
  }

  /// Convert reward points to redeem coins.
  static Future<RewardConversionRequest> convertRewardPoints({
    required String childId,
    required int rewardPointsToUse,
  }) async {
    final data = await ApiService.post(
      Endpoints.walletConvert,
      body: {'childId': childId, 'rewardPoints': rewardPointsToUse},
    );
    return RewardConversionRequest.fromJson(data);
  }

  /// Spend redeem coins (e.g. shop purchase).
  /// Returns the resulting transaction.
  static Future<RewardTransaction> spendRedeemCoins({
    required String childId,
    required int coins,
    String? referenceType,
    String? referenceId,
    String? description,
  }) async {
    final data = await ApiService.post(
      Endpoints.walletSpend,
      body: {
        'childId': childId,
        'coins': coins,
        'referenceType': referenceType,
        'referenceId': referenceId,
        'description': description,
      },
    );
    return RewardTransaction.fromJson(data);
  }

  /// Refund redeem coins (e.g. reversed purchase).
  static Future<RewardTransaction> refundRedeemCoins({
    required String childId,
    required int coins,
    String? referenceType,
    String? referenceId,
    String? description,
  }) async {
    final data = await ApiService.post(
      Endpoints.walletRefund,
      body: {
        'childId': childId,
        'coins': coins,
        'referenceType': referenceType,
        'referenceId': referenceId,
        'description': description,
      },
    );
    return RewardTransaction.fromJson(data);
  }

  /// Reverse a previous transaction by its ID.
  static Future<RewardTransaction> reverseTransaction({
    required String transactionId,
    String? reason,
  }) async {
    final data = await ApiService.post(
      Endpoints.walletReverse,
      body: {'transactionId': transactionId, 'reason': reason},
    );
    return RewardTransaction.fromJson(data);
  }

  // ---------------------------------------------------------------------------
  // Gift flows (parent Ã¢â€ â€™ child, teacher Ã¢â€ â€™ child, admin Ã¢â€ â€™ child)
  // ---------------------------------------------------------------------------

  /// Gift reward points to a child (parent/teacher/admin only).
  static Future<GiftReward> giftRewardPoints({
    required String senderId,
    required String senderRole,
    required String receiverId,
    required int points,
    String? message,
  }) async {
    final data = await ApiService.post(
      Endpoints.walletGiftPoints,
      body: {
        'senderId': senderId,
        'senderRole': senderRole,
        'receiverId': receiverId,
        'points': points,
        'message': message,
      },
    );
    final gift = GiftReward.fromJson(data);
    _notifyGiftReceived(receiverId, points, 'RP', message);
    return gift;
  }

  /// Gift redeem coins to a child (parent/teacher/admin only).
  static Future<GiftReward> giftRedeemCoins({
    required String senderId,
    required String senderRole,
    required String receiverId,
    required int coins,
    String? message,
  }) async {
    final data = await ApiService.post(
      Endpoints.walletGiftCoins,
      body: {
        'senderId': senderId,
        'senderRole': senderRole,
        'receiverId': receiverId,
        'coins': coins,
        'message': message,
      },
    );
    final gift = GiftReward.fromJson(data);
    _notifyGiftReceived(receiverId, coins, 'RC', message);
    return gift;
  }

  // ---------------------------------------------------------------------------
  // Conversion Requests (parent/teacher approval flow)
  // ---------------------------------------------------------------------------

  /// Fetch pending conversion requests for a child.
  static Future<List<RewardConversionRequest>> fetchConversionRequests({
    String? childId,
    String? status,
  }) async {
    String endpoint = Endpoints.walletConversionRequests;
    final params = <String>[];
    if (childId != null) params.add('childId=$childId');
    if (status != null) params.add('status=$status');
    if (params.isNotEmpty) endpoint += '?${params.join('&')}';
    final data = await ApiService.get(endpoint);
    return (data as List)
        .map((j) => RewardConversionRequest.fromJson(j))
        .toList();
  }

  /// Approve a conversion request (parent/teacher/admin).
  ///
  /// The backend exposes dedicated action routes; the old
  /// `PATCH /wallet/conversion-requests/:id` endpoint does not exist.
  static Future<RewardConversionRequest> approveConversion({
    required String requestId,
    String? approvedBy,
  }) async {
    final data = await ApiService.post(
      Endpoints.walletConversionApprove(requestId),
    );
    final req = RewardConversionRequest.fromJson(data);
    if (req.isApproved) {
      _notifyConversionApproved(req.childId, req.redeemCoinsRequested);
    }
    return req;
  }

  /// Reject a conversion request (parent/teacher/admin).
  static Future<RewardConversionRequest> rejectConversion({
    required String requestId,
    String? approvedBy,
    required String reason,
  }) async {
    final data = await ApiService.post(
      Endpoints.walletConversionReject(requestId),
      body: {'reason': reason},
    );
    final req = RewardConversionRequest.fromJson(data);
    _notifyConversionRejected(req.childId, reason);
    return req;
  }

  // ---------------------------------------------------------------------------
  // Admin actions
  // ---------------------------------------------------------------------------

  /// Freeze/unfreeze a child's wallet (admin only).
  static Future<Wallet> setWalletStatus({
    required String childId,
    required String status,
  }) async {
    final data = await ApiService.post(
      Endpoints.walletStatus(childId),
      body: {'walletStatus': status},
    );
    return Wallet.fromJson(data);
  }

  /// Adjust wallet balance (admin only Ã¢â‚¬â€ for corrections).
  static Future<Wallet> adjustWallet({
    required String childId,
    int? rewardPointsDelta,
    int? redeemCoinsDelta,
    String? reason,
  }) async {
    final data = await ApiService.post(
      Endpoints.walletAdjust(childId),
      body: {
        'rewardPointsDelta': ?rewardPointsDelta,
        'redeemCoinsDelta': ?redeemCoinsDelta,
        'reason': reason ?? 'admin adjustment',
      },
    );
    return Wallet.fromJson(data);
  }

  // ---------------------------------------------------------------------------
  // Transaction history
  // ---------------------------------------------------------------------------

  /// Fetch transaction history for a child.
  static Future<List<RewardTransaction>> fetchTransactions({
    String? childId,
    int limit = 50,
    int offset = 0,
    String? type,
    String? currency,
  }) async {
    String endpoint = Endpoints.walletTransactions;
    final params = <String>['limit=$limit', 'offset=$offset'];
    if (childId != null) params.add('childId=$childId');
    if (type != null) params.add('type=$type');
    if (currency != null) params.add('currency=$currency');
    endpoint += '?${params.join('&')}';
    final data = await ApiService.get(endpoint);
    return (data as List).map((j) => RewardTransaction.fromJson(j)).toList();
  }

  /// Fetch active campaigns.
  static Future<List<RewardCampaign>> fetchCampaigns() async {
    final data = await ApiService.get(Endpoints.walletCampaigns);
    return (data as List).map((j) => RewardCampaign.fromJson(j)).toList();
  }

  /// Validate whether a child can spend a given amount of redeem coins.
  static Future<bool> validateBalance({
    required String childId,
    required int coins,
  }) async {
    final data = await ApiService.post(
      Endpoints.walletValidate,
      body: {'childId': childId, 'coins': coins},
    );
    return data['valid'] == true;
  }

  /// Calculate projected wallet state after a hypothetical transaction.
  static Future<Wallet> calculateWallet({
    required String childId,
    required int rewardPointsDelta,
    required int redeemCoinsDelta,
  }) async {
    final data = await ApiService.post(
      Endpoints.walletCalculate,
      body: {
        'childId': childId,
        'rewardPointsDelta': rewardPointsDelta,
        'redeemCoinsDelta': redeemCoinsDelta,
      },
    );
    return Wallet.fromJson(data);
  }

  // ---------------------------------------------------------------------------
  // Notifications
  // ---------------------------------------------------------------------------

  static void _notifyRewardEarned(String childId, int points, String action) {
    NotificationService.showLocalNotification(
      title: 'Rewards Earned!',
      body: 'You earned $points points for $action!',
    );
  }

  static void _notifyGiftReceived(
    String childId,
    int amount,
    String currency,
    String? message,
  ) {
    NotificationService.showLocalNotification(
      title: 'Gift Received!',
      body:
          'You received $amount $currency${message != null ? ': $message' : ''}!',
    );
  }

  static void _notifyConversionApproved(String childId, int coins) {
    NotificationService.showLocalNotification(
      title: 'Conversion Approved!',
      body: 'Your reward points have been converted to $coins redeem coins!',
    );
  }

  static void _notifyConversionRejected(String childId, String reason) {
    NotificationService.showLocalNotification(
      title: 'Conversion Rejected',
      body: 'Your conversion request was rejected: $reason',
    );
  }
}
