import 'package:flutter/material.dart';
import 'package:kiddo_child/core/ui/quest_atlas_ui.dart';
import 'package:kiddo_shared/api/api_client.dart';
import 'package:kiddo_shared/api/api_service.dart';
import 'package:kiddo_shared/api/endpoints.dart';
import 'package:kiddo_shared/models/daily_journey.dart';
import 'package:kiddo_shared/theme/app_spacing.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:kiddo_shared/widgets/shadcn_card.dart';
import 'package:kiddo_shared/widgets/shadcn_button.dart';
import 'package:kiddo_shared/widgets/shadcn_loading.dart';
import 'package:kiddo_shared/services/logger.dart';

class DailyJourneyScreen extends StatefulWidget {
  const DailyJourneyScreen({super.key});

  @override
  State<DailyJourneyScreen> createState() => _DailyJourneyScreenState();
}

class _DailyJourneyScreenState extends State<DailyJourneyScreen> {
  final ApiClient _api = ApiClient();
  DailyJourney? _journey;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadJourney();
  }

  Future<void> _loadJourney() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final resp = await _api.get(Endpoints.dailyJourneyToday);
      final data = ApiService.unwrap(resp);
      if (!mounted) return;
      setState(() {
        _journey = data is Map<String, dynamic>
            ? DailyJourney.fromJson(data)
            : DailyJourney.fromJson(Map<String, dynamic>.from(data as Map));
        _loading = false;
      });
    } catch (e) {
      Logger.error('Failed to load journey: $e');
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daily Journey')),
      body: _loading
          ? const ShadcnLoading(message: 'Loading your journey...')
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      size: 48,
                      color: KidTokens.inkMuted,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Could not load your journey.\n$_error',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ShadcnButton(text: 'Try again', onPressed: _loadJourney),
                  ],
                ),
              ),
            )
          : _journey == null
          ? const Center(child: Text('No journey available'))
          : RefreshIndicator(
              onRefresh: _loadJourney,
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  _buildDailyGiftCard(),
                  const SizedBox(height: AppSpacing.md),
                  _buildQuoteCard(),
                  const SizedBox(height: AppSpacing.md),
                  _buildMissionsSection(),
                  const SizedBox(height: AppSpacing.md),
                  if (_journey!.challenge != null) _buildChallengeCard(),
                  if (_journey!.surprises.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    _buildSurprisesSection(),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  _buildProgressCard(),
                ],
              ),
            ),
    );
  }

  Widget _buildDailyGiftCard() {
    final gift = _journey!.dailyGift;
    final claimed = gift.claimed;
    return ShadcnCard(
      padding: EdgeInsets.zero,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(KidTokens.radiusXl),
          gradient: const LinearGradient(
            colors: [KidTokens.surfaceMarigold, KidTokens.marigold],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: KidTokens.card,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.card_giftcard_rounded,
                size: 34,
                color: KidTokens.marigold700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              gift.giftName,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: KidTokens.midnight,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${gift.coins} coins',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: KidTokens.marigold700,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            claimed
                ? const QuestBadge(
                    label: 'Claimed',
                    icon: Icons.check_circle_rounded,
                    color: KidTokens.leaf700,
                    background: KidTokens.surfaceLeaf,
                  )
                : SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _claimGift,
                      style: FilledButton.styleFrom(
                        backgroundColor: KidTokens.midnight,
                        foregroundColor: KidTokens.white,
                      ),
                      child: const Text('Claim gift'),
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuoteCard() {
    return ShadcnCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lightbulb_rounded, color: KidTokens.marigold700),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '"${_journey!.quote.text}"',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontStyle: FontStyle.italic,
              color: KidTokens.midnight,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '— ${_journey!.quote.author}',
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: KidTokens.inkMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildMissionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const QuestSectionTitle(
          title: 'Missions',
          subtitle: 'Small steps on today’s journey.',
        ),
        const SizedBox(height: AppSpacing.sm),
        ..._journey!.missions.map((m) => _buildMissionCard(m)),
      ],
    );
  }

  Widget _buildMissionCard(DailyMission mission) {
    return ShadcnCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: mission.completed
              ? KidTokens.surfaceLeaf
              : KidTokens.cloud200,
          child: mission.completed
              ? const Icon(Icons.check_rounded, color: KidTokens.leaf700)
              : Text(mission.icon, style: const TextStyle(fontSize: 18)),
        ),
        title: Text(
          mission.title,
          style: TextStyle(
            color: KidTokens.midnight,
            fontWeight: FontWeight.w700,
            decoration: mission.completed ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(
          mission.description,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: KidTokens.inkMuted),
        ),
        trailing: mission.claimed
            ? const Icon(Icons.check_circle_rounded, color: KidTokens.leaf700)
            : mission.completed
            ? IconButton(
                icon: const Icon(
                  Icons.card_giftcard_rounded,
                  color: KidTokens.marigold700,
                ),
                onPressed: () => _claimMission(mission.id),
              )
            : Text(
                '${mission.rewardPoints} pts',
                style: const TextStyle(
                  color: KidTokens.marigold700,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }

  Widget _buildChallengeCard() {
    final challenge = _journey!.challenge!;
    return ShadcnCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.bolt_rounded,
                color: KidTokens.marigold700,
                size: 24,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  challenge.title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: KidTokens.midnight,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (challenge.claimed)
                const Icon(Icons.check_circle_rounded, color: KidTokens.leaf700)
              else
                Text(
                  '${challenge.reward} pts',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: KidTokens.marigold700,
                    fontWeight: FontWeight.w800,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            challenge.description,
            style: const TextStyle(color: KidTokens.inkMuted, fontSize: 12),
          ),
          const SizedBox(height: 8),
          QuestProgressBar(
            value: challenge.progressPercent.clamp(0.0, 1.0),
            color: KidTokens.marigold,
          ),
          const SizedBox(height: 4),
          Text(
            '${(challenge.progress * 100).toInt()}% complete',
            style: const TextStyle(fontSize: 10, color: KidTokens.inkMuted),
          ),
          if (challenge.completed && !challenge.claimed)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _claimChallenge,
                  child: const Text('Claim reward'),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSurprisesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const QuestSectionTitle(
          title: 'Surprises',
          subtitle: 'Tap a wrapped gift to reveal it.',
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _journey!.surprises.map((s) {
            final revealed = s.revealed;
            return GestureDetector(
              onTap: revealed ? null : () => _claimSurprise(s.id),
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: revealed
                      ? KidTokens.surfaceLeaf
                      : KidTokens.surfaceMarigold,
                  borderRadius: BorderRadius.circular(KidTokens.radiusMd),
                  border: Border.all(
                    color: revealed ? KidTokens.leaf : KidTokens.marigold,
                    width: revealed ? 1 : 2,
                  ),
                ),
                child: Center(
                  child: revealed
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(s.emoji, style: const TextStyle(fontSize: 24)),
                            Text(
                              s.coinReward.toString(),
                              style: const TextStyle(
                                fontSize: 10,
                                color: KidTokens.midnight,
                              ),
                            ),
                          ],
                        )
                      : const Icon(
                          Icons.help_outline_rounded,
                          size: 32,
                          color: KidTokens.marigold700,
                        ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildProgressCard() {
    return ShadcnCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const QuestSectionTitle(
            title: "Today's progress",
            subtitle: 'A quick look at your day.',
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _progressItem(
                'Missions',
                '${_journey!.completedMissions}/${_journey!.missions.length}',
              ),
              _progressItem('Streak', '${_journey!.loginStreak} days'),
              _progressItem('Gift tier', _journey!.dailyGift.giftTier),
            ],
          ),
        ],
      ),
    );
  }

  Widget _progressItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: KidTokens.midnight,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: KidTokens.inkMuted),
        ),
      ],
    );
  }

  Future<void> _claimGift() async {
    try {
      await _api.post(Endpoints.dailyJourneyClaimGift);
      if (!mounted) return;
      await _loadJourney();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Gift claimed!')));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not claim this reward: $e')),
        );
      }
    }
  }

  Future<void> _claimMission(String missionId) async {
    try {
      await _api.post(
        Endpoints.dailyJourneyClaimMission,
        data: {'missionId': missionId},
      );
      if (!mounted) return;
      await _loadJourney();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Mission reward claimed!')));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not claim this reward: $e')),
        );
      }
    }
  }

  Future<void> _claimChallenge() async {
    try {
      await _api.post(Endpoints.dailyJourneyClaimChallenge);
      if (!mounted) return;
      await _loadJourney();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Challenge reward claimed!')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not claim this reward: $e')),
        );
      }
    }
  }

  Future<void> _claimSurprise(String surpriseId) async {
    try {
      // Reveal first so the next refresh shows the reward, then claim it.
      await _api.post(
        Endpoints.dailyJourneyShowSurprise,
        data: {'surpriseId': surpriseId},
      );
      await _api.post(
        Endpoints.dailyJourneyClaimSurprise,
        data: {'surpriseId': surpriseId},
      );
      if (!mounted) return;
      await _loadJourney();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Surprise revealed!')));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not claim this reward: $e')),
        );
      }
    }
  }
}
