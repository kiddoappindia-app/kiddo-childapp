import 'package:flutter/material.dart';
import 'package:kiddo_shared/api/api_client.dart';
import 'package:kiddo_shared/api/api_service.dart';
import 'package:kiddo_shared/api/endpoints.dart';
import 'package:kiddo_shared/models/seasonal_event.dart';
import 'package:kiddo_shared/theme/app_spacing.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:kiddo_shared/widgets/shadcn_card.dart';
import 'package:kiddo_shared/widgets/shadcn_button.dart';
import 'package:kiddo_shared/widgets/shadcn_loading.dart';
import 'package:kiddo_shared/services/logger.dart';

class EventParticipationScreen extends StatefulWidget {
  const EventParticipationScreen({super.key});

  @override
  State<EventParticipationScreen> createState() =>
      _EventParticipationScreenState();
}

class _EventParticipationScreenState extends State<EventParticipationScreen> {
  final ApiClient _api = ApiClient();
  List<SeasonalEvent> _events = [];
  List<EventParticipation> _myParticipations = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final eventsResp = await _api.get(Endpoints.eventsActive);
      final participationsResp = await _api.get(
        Endpoints.eventsMyParticipations,
      );
      if (!mounted) return;
      final eventsData = ApiService.unwrap(eventsResp);
      final participationData = ApiService.unwrap(participationsResp);
      setState(() {
        _events = (eventsData is List ? eventsData : const [])
            .whereType<Map>()
            .map((e) => SeasonalEvent.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        _myParticipations =
            (participationData is List ? participationData : const [])
                .whereType<Map>()
                .map(
                  (e) =>
                      EventParticipation.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList();
        _loading = false;
      });
    } catch (e) {
      Logger.error('Failed to load events: $e');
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
      appBar: AppBar(title: const Text('Events')),
      body: _loading
          ? const ShadcnLoading(message: 'Loading events...')
          : _error != null
          ? Center(child: Text('Error: $_error'))
          : RefreshIndicator(
              onRefresh: _loadEvents,
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  if (_events.isNotEmpty) ...[
                    const Text(
                      'Active Events',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ..._events.map((e) => _buildEventCard(e)),
                  ],
                  if (_myParticipations.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    const Text(
                      'My Progress',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ..._myParticipations.map((p) => _buildParticipationCard(p)),
                  ],
                  if (_events.isEmpty && _myParticipations.isEmpty)
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Ã°Å¸Å½â€°',
                            style: TextStyle(fontSize: 64),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'No events right now',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Check back soon!',
                            style: TextStyle(color: KidTokens.inkMuted),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildEventCard(SeasonalEvent event) {
    return ShadcnCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(event.typeEmoji, style: const TextStyle(fontSize: 36)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        event.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: KidTokens.inkMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (event.specialDays.isNotEmpty) ...[
              const Text(
                'Special Days',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 4,
                children: event.specialDays
                    .take(5)
                    .map(
                      (d) => Chip(
                        label: Text(
                          '${d.name} ${d.reward}',
                          style: const TextStyle(fontSize: 10),
                        ),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: 12),
            ShadcnButton(
              text: 'Participate',
              variant: ShadcnButtonVariant.primary,
              onPressed: () => _participate(event.key),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildParticipationCard(EventParticipation participation) {
    return ShadcnCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Event Participation',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: participation.claimedAllRewards
                        ? KidTokens.leaf700
                        : KidTokens.midnight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    participation.claimedAllRewards
                        ? 'Complete'
                        : '${participation.totalCheckIns} check-ins',
                    style: const TextStyle(
                      color: KidTokens.white,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: participation.progressPercent.clamp(0.0, 1.0),
              backgroundColor: KidTokens.cloud200,
            ),
            const SizedBox(height: 4),
            Text(
              '${(participation.progress * 100).toInt()}% complete',
              style: const TextStyle(fontSize: 11),
            ),
            const SizedBox(height: 8),
            if (participation.rewards.isNotEmpty) ...[
              const Text(
                'Rewards',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: participation.rewards
                    .map(
                      (r) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: r.claimed
                              ? KidTokens.leaf700.withValues(alpha: 0.1)
                              : KidTokens.cloud200,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: r.claimed
                                ? KidTokens.leaf700
                                : KidTokens.border,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (r.claimed)
                              const Icon(
                                Icons.check,
                                size: 12,
                                color: KidTokens.leaf700,
                              ),
                            Text(
                              r.name,
                              style: TextStyle(
                                fontSize: 10,
                                color: r.claimed ? KidTokens.leaf700 : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _participate(String eventKey) async {
    try {
      await _api.post(
        Endpoints.eventsParticipate,
        data: {'eventKey': eventKey},
      );
      if (!mounted) return;
      await _loadEvents();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Joined event!')));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Could not join this event: $e',
              style: const TextStyle(color: KidTokens.white),
            ),
            backgroundColor: KidTokens.coral,
          ),
        );
      }
    }
  }
}
