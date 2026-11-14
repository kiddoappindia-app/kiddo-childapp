import 'dart:async';

import 'package:flutter/material.dart';
import 'package:kiddo_shared/models/app_notification.dart';
import 'package:kiddo_shared/services/notification_inbox_service.dart';
import 'package:kiddo_shared/services/push_notification_service.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

class NotificationCenterScreen extends StatefulWidget {
  const NotificationCenterScreen({
    super.key,
    this.loader,
    this.markAllRead,
    this.markRead,
  });

  final Future<NotificationPage?> Function()? loader;
  final Future<int?> Function()? markAllRead;
  final Future<int?> Function(String id)? markRead;

  @override
  State<NotificationCenterScreen> createState() =>
      _NotificationCenterScreenState();
}

class _NotificationCenterScreenState extends State<NotificationCenterScreen> {
  final ScrollController _scroll = ScrollController();
  List<AppNotification> _items = [];
  String? _nextCursor;
  int _unreadCount = 0;
  bool _loading = true;
  bool _loadingMore = false;
  bool _markingAll = false;
  String? _error;
  final Set<String> _openingIds = <String>{};

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _load();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load({bool refresh = false}) async {
    if (!mounted) return;
    if (!refresh) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    final loader =
        widget.loader ?? () => NotificationInboxService.instance.fetch();
    final page = await loader();
    if (!mounted) return;

    setState(() {
      _loading = false;
      if (page == null) {
        _error = 'Could not load notifications';
      } else {
        _items = page.items;
        _nextCursor = page.nextCursor;
        _unreadCount = page.unreadCount;
        _error = null;
      }
    });
  }

  Future<void> _loadMore() async {
    final cursor = _nextCursor;
    if (cursor == null || _loadingMore) return;

    setState(() => _loadingMore = true);
    final page = await NotificationInboxService.instance.fetch(cursor: cursor);
    if (!mounted) return;

    setState(() {
      _loadingMore = false;
      if (page != null) {
        final existing = _items.map((item) => item.id).toSet();
        _items.addAll(page.items.where((item) => !existing.contains(item.id)));
        _nextCursor = page.nextCursor;
        _unreadCount = page.unreadCount;
      }
    });
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  bool get _hasUnread => _unreadCount > 0;

  Future<void> _markAllRead() async {
    if (_markingAll || !_hasUnread) return;

    final previous = List<AppNotification>.from(_items);
    final previousUnread = _unreadCount;
    final now = DateTime.now();
    setState(() {
      _markingAll = true;
      _unreadCount = 0;
      _items = _items
          .map((item) => item.isRead ? item : item.copyWith(readAt: now))
          .toList();
    });

    final markAll =
        widget.markAllRead ?? NotificationInboxService.instance.markAllRead;
    final result = await markAll();
    if (!mounted) return;

    setState(() {
      _markingAll = false;
      if (result == null) {
        _items = previous;
        _unreadCount = previousUnread;
      } else {
        _unreadCount = result;
      }
    });
  }

  void _navigate(String? route) {
    if (route == null || route == '/notifications') return;
    if (ModalRoute.of(context)?.settings.name == route) return;
    unawaited(Navigator.pushNamed(context, route));
  }

  Future<void> _open(AppNotification item) async {
    if (_openingIds.contains(item.id)) return;
    _openingIds.add(item.id);

    final route = PushNotificationService.routeForNotification(
      deepLink: item.deepLink,
      category: item.category,
    );

    try {
      if (item.isRead) {
        _navigate(route);
        return;
      }

      final index = _items.indexWhere((row) => row.id == item.id);
      final previous = index >= 0 ? _items[index] : item;
      final previousUnread = _unreadCount;
      if (index >= 0) {
        setState(() {
          _items[index] = item.copyWith(readAt: DateTime.now());
          if (_unreadCount > 0) _unreadCount--;
        });
      }

      final markRead =
          widget.markRead ?? NotificationInboxService.instance.markRead;
      final pending = markRead(item.id);
      _navigate(route);

      final result = await pending;
      if (!mounted) return;

      setState(() {
        if (result == null) {
          if (index >= 0) _items[index] = previous;
          _unreadCount = previousUnread;
        } else {
          _unreadCount = result;
        }
      });
    } finally {
      _openingIds.remove(item.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KidTokens.background,
      appBar: AppBar(
        backgroundColor: KidTokens.card,
        foregroundColor: KidTokens.midnight,
        surfaceTintColor: KidTokens.card,
        elevation: 0,
        title: const Text('Notifications'),
        actions: [
          IconButton(
            tooltip: 'Notification preferences',
            onPressed: () =>
                Navigator.pushNamed(context, '/notification-preferences'),
            icon: const Icon(Icons.tune_rounded),
          ),
          TextButton(
            onPressed: _hasUnread && !_markingAll ? _markAllRead : null,
            style: TextButton.styleFrom(foregroundColor: KidTokens.coral700),
            child: const Text('Mark all read'),
          ),
          const SizedBox(width: KidTokens.space1),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading && _items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null && _items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(KidTokens.space6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 48,
                color: KidTokens.inkMuted,
              ),
              const SizedBox(height: KidTokens.space3),
              const Text(
                'Could not load notifications',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: KidTokens.fontSizeBase,
                  fontWeight: FontWeight.w700,
                  color: KidTokens.midnight,
                ),
              ),
              const SizedBox(height: KidTokens.space3),
              TextButton(onPressed: _load, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    if (_items.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(KidTokens.space6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.notifications_none_rounded,
                size: 52,
                color: KidTokens.inkMuted,
              ),
              SizedBox(height: KidTokens.space3),
              Text(
                'No alerts yet',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: KidTokens.fontSizeLg,
                  fontWeight: FontWeight.w800,
                  color: KidTokens.midnight,
                ),
              ),
              SizedBox(height: KidTokens.space1),
              Text(
                'New quests, rewards and approvals will land here.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: KidTokens.fontSizeSm,
                  color: KidTokens.inkMuted,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _load(refresh: true),
      child: ListView.builder(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          horizontal: KidTokens.space4,
          vertical: KidTokens.space2,
        ),
        itemCount: _items.length + (_loadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= _items.length) {
            return const Padding(
              padding: EdgeInsets.all(KidTokens.space4),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return _NotificationRow(
            item: _items[index],
            onTap: () => _open(_items[index]),
          );
        },
      ),
    );
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({required this.item, required this.onTap});

  final AppNotification item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final unread = !item.isRead;

    return Padding(
      padding: const EdgeInsets.only(bottom: KidTokens.space2),
      child: Material(
        color: unread ? KidTokens.coral100 : KidTokens.card,
        borderRadius: BorderRadius.circular(KidTokens.radiusMd),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(KidTokens.radiusMd),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: KidTokens.border),
              borderRadius: BorderRadius.circular(KidTokens.radiusMd),
            ),
            padding: const EdgeInsets.all(KidTokens.space3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: unread ? KidTokens.coral : KidTokens.cloud,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _iconFor(item.category),
                    size: 20,
                    color: unread ? KidTokens.card : KidTokens.midnight,
                  ),
                ),
                const SizedBox(width: KidTokens.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: KidTokens.fontSizeBase,
                          fontWeight:
                              unread ? FontWeight.w800 : FontWeight.w600,
                          color: KidTokens.midnight,
                        ),
                      ),
                      if (item.body.isNotEmpty) ...[
                        const SizedBox(height: KidTokens.space1),
                        Text(
                          item.body,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: KidTokens.fontSizeSm,
                            color: KidTokens.inkMuted,
                          ),
                        ),
                      ],
                      const SizedBox(height: KidTokens.space1),
                      Text(
                        _relativeTime(item.createdAt),
                        style: const TextStyle(
                          fontSize: KidTokens.fontSizeXs,
                          color: KidTokens.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (unread) ...[
                  const SizedBox(width: KidTokens.space2),
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(top: 4),
                    decoration: const BoxDecoration(
                      color: KidTokens.coral,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  static IconData _iconFor(String category) {
    switch (category) {
      case 'task_completed':
      case 'task_approved':
      case 'task_rejected':
      case 'task_new':
      case 'task_reminder':
        return Icons.task_alt_rounded;
      case 'reward_approved':
      case 'reward_rejected':
      case 'reward_redeemed':
      case 'low_wallet':
        return Icons.redeem_rounded;
      case 'achievement_unlocked':
        return Icons.emoji_events_rounded;
      case 'daily_summary':
      case 'weekly_summary':
        return Icons.insights_rounded;
      case 'reminder':
        return Icons.alarm_rounded;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  static String _relativeTime(DateTime value) {
    final time = value.toLocal();
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m';
    if (diff.inDays < 1) return '${diff.inHours}h';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${time.day} ${months[time.month - 1]}';
  }
}
