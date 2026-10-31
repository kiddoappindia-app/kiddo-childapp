import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_shared/models/user.dart';
import 'package:kiddo_child/features/auth/presentation/controllers/auth_provider.dart';
import 'package:kiddo_child/features/school/presentation/controllers/school_provider.dart';
import 'package:kiddo_shared/theme/app_spacing.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:kiddo_shared/widgets/shadcn_card.dart';
import 'package:kiddo_shared/widgets/shadcn_loading.dart';
import 'package:kiddo_shared/widgets/shadcn_empty_state.dart';
import 'package:kiddo_shared/widgets/shadcn_app_bar.dart';

class FamilyLeaderboardScreen extends StatefulWidget {
  const FamilyLeaderboardScreen({super.key});

  @override
  State<FamilyLeaderboardScreen> createState() =>
      _FamilyLeaderboardScreenState();
}

class _FamilyLeaderboardScreenState extends State<FamilyLeaderboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<User> _familyItems = [];
  List<User> _schoolItems = [];
  List<User> _globalItems = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadAll();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() => _loading = true);
    try {
      final school = context.read<SchoolProvider>();
      final user = context.read<AuthProvider>().user;

      final familyRes = await school.fetchLeaderboardByType('family');

      List<User> schoolList = [];
      if (user?.school != null && user!.school!.isNotEmpty) {
        final schoolRes = await school.fetchLeaderboardByType(
          'school',
          school: user.school!,
        );
        schoolList = (schoolRes as List).map((e) => User.fromJson(e)).toList();
      }

      final globalRes = await school.fetchLeaderboardByType('global');

      setState(() {
        _familyItems = (familyRes as List)
            .map((e) => User.fromJson(e))
            .toList();
        _schoolItems = schoolList;
        _globalItems = (globalRes as List)
            .map((e) => User.fromJson(e))
            .toList();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load leaderboards: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      backgroundColor: KidTokens.background,
      appBar: const ShadcnAppBar(title: 'Leaderboards'),
      body: Column(
        children: [
          Container(
            color: KidTokens.card,
            child: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'Family'),
                Tab(text: 'School'),
                Tab(text: 'Global'),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const ShadcnLoading()
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _buildLeaderboardList(_familyItems, 'Your Family'),
                      _buildLeaderboardList(
                        _schoolItems,
                        user?.school != null && user!.school!.isNotEmpty
                            ? 'School: ${user.school}'
                            : 'No School Set',
                        emptyMsg: user?.school == null || user!.school!.isEmpty
                            ? 'Set your school in profile to see this leaderboard!'
                            : 'No players in this school yet.',
                      ),
                      _buildLeaderboardList(_globalItems, 'Top 100 Global'),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeaderboardList(
    List<User> items,
    String title, {
    String? emptyMsg,
  }) {
    if (items.isEmpty) {
      return ShadcnEmptyState(
        icon: Icons.emoji_events_outlined,
        title: emptyMsg ?? 'Nothing here yet!',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadAll,
      color: KidTokens.midnight,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.screenH),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final user = items[index];
          final rank = index + 1;
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: ShadcnCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: [
                  _buildRankBadge(rank),
                  const SizedBox(width: AppSpacing.md),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: rank == 1
                          ? KidTokens.marigold700
                          : rank == 2
                          ? KidTokens.border
                          : rank == 3
                          ? KidTokens.marigold
                          : KidTokens.surfaceSky,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Center(
                      child: Text(
                        user.firstName.isEmpty
                            ? '?'
                            : user.firstName[0].toUpperCase(),
                        style: TextStyle(
                          color: rank <= 3
                              ? KidTokens.midnight
                              : KidTokens.midnight,
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.firstName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: KidTokens.midnight,
                          ),
                        ),
                        if (user.school != null && user.school!.isNotEmpty)
                          Text(
                            user.school!,
                            style: const TextStyle(
                              fontSize: 11,
                              color: KidTokens.inkMuted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${user.points}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: KidTokens.midnight,
                        ),
                      ),
                      const Text(
                        'PTS',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: KidTokens.inkMuted,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRankBadge(int rank) {
    final isTop3 = rank <= 3;
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: isTop3
            ? (rank == 1
                  ? KidTokens.surfaceMarigold
                  : rank == 2
                  ? KidTokens.cloud200
                  : KidTokens.surfaceCoral)
            : KidTokens.card.withValues(alpha: 0),
        shape: BoxShape.circle,
        border: !isTop3 ? Border.all(color: KidTokens.border) : null,
      ),
      child: Center(
        child: Text(
          rank == 1
              ? '\u{1F3C6}'
              : rank == 2
              ? '\u{1F948}'
              : rank == 3
              ? '\u{1F949}'
              : '#$rank',
          style: TextStyle(
            fontSize: isTop3 ? 16 : 12,
            fontWeight: FontWeight.w700,
            color: isTop3 ? KidTokens.midnight : KidTokens.inkMuted,
          ),
        ),
      ),
    );
  }
}
