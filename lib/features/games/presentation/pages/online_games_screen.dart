import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:kiddo_child/core/constants/online_games.dart';
import 'package:kiddo_child/core/ui/quest_atlas_ui.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

class OnlineGamesScreen extends StatelessWidget {
  const OnlineGamesScreen({super.key});

  void _openGame(BuildContext context, OnlineGame game) {
    if (kIsWeb) {
      // webview_flutter has no Flutter-web implementation. Pushing the player
      // there left a blank grey screen with no way back, so explain instead.
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(game.title),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Browser games open inside the KidDo phone or tablet app. '
                  'On the web, try Chess, Memory, Math Blitz or Pattern Tap '
                  'to earn points.',
                ),
                const SizedBox(height: 12),
                SelectableText(
                  game.url,
                  style: Theme.of(dialogContext).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Got it'),
            ),
          ],
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => OnlineGamePlayerScreen(game: game)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Online Games')),
      body: ListView(
        padding: const EdgeInsets.all(KidTokens.space4),
        children: [
          QuestSurface(
            color: KidTokens.surfaceSky,
            borderColor: KidTokens.sky.withValues(alpha: 0.35),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const QuestBadge(
                  label: 'Web arcade',
                  icon: Icons.public_rounded,
                  color: KidTokens.sky700,
                  background: KidTokens.card,
                ),
                const SizedBox(height: KidTokens.space2),
                Text(
                  'Play without leaving KidDo',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: KidTokens.midnight,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  kIsWeb
                      ? 'Browser games open inside the KidDo phone or tablet app. In-app games here earn points.'
                      : 'These free games open inside the app so play stays simple and focused.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: KidTokens.inkMuted,
                    height: KidTokens.lineHeightNormal,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: KidTokens.space3),
          QuestSurface(
            color: KidTokens.surfaceMarigold,
            borderColor: KidTokens.marigold.withValues(alpha: 0.35),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: KidTokens.marigold700,
                  size: 20,
                ),
                const SizedBox(width: KidTokens.space2),
                Expanded(
                  child: Text(
                    'These games are provided by third-party websites. '
                    'Play them just for fun — KidDo points are awarded by the in-app games.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: KidTokens.marigold700,
                      height: KidTokens.lineHeightNormal,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: KidTokens.space5),
          QuestSectionTitle(
            title: 'Pick a browser game',
            subtitle: kIsWeb
                ? 'Opens in the KidDo mobile app. In-app games work on the web.'
                : 'Opens inside a safe KidDo frame.',
          ),
          const SizedBox(height: KidTokens.space3),
          for (final game in OnlineGamesCatalog.games)
            _GameListCard(game: game, onTap: () => _openGame(context, game)),
          const SizedBox(height: KidTokens.space4),
        ],
      ),
    );
  }
}

class _GameListCard extends StatelessWidget {
  final OnlineGame game;
  final VoidCallback onTap;

  const _GameListCard({required this.game, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = _iconColor(game.icon);
    return QuestSurface(
      margin: const EdgeInsets.only(bottom: KidTokens.space3),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: game.color,
              borderRadius: BorderRadius.circular(KidTokens.radiusLg),
            ),
            child: Icon(game.icon, color: color, size: 26),
          ),
          const SizedBox(width: KidTokens.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  game.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: KidTokens.midnight,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  game.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: KidTokens.inkMuted),
                ),
                const SizedBox(height: KidTokens.space1),
                Text(
                  'VIA ${game.provider.toUpperCase()}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w800,
                    letterSpacing: KidTokens.trackingWide,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: KidTokens.space2),
          const Icon(
            Icons.arrow_forward_rounded,
            color: KidTokens.inkMuted,
            size: 18,
          ),
        ],
      ),
    );
  }

  Color _iconColor(IconData icon) {
    if (icon == Icons.emoji_events_rounded) return KidTokens.sky700;
    if (icon == Icons.grid_view_rounded) return KidTokens.leaf700;
    if (icon == Icons.calculate_rounded) return KidTokens.marigold700;
    return KidTokens.coral700;
  }
}

class OnlineGamePlayerScreen extends StatefulWidget {
  final OnlineGame game;

  const OnlineGamePlayerScreen({super.key, required this.game});

  @override
  State<OnlineGamePlayerScreen> createState() => OnlineGamePlayerScreenState();
}

class OnlineGamePlayerScreenState extends State<OnlineGamePlayerScreen> {
  late final WebViewController _controller;
  late final String _allowedHost;
  int _progress = 0;
  bool _blockedNoticeShown = false;

  @override
  void initState() {
    super.initState();
    _allowedHost = Uri.parse(widget.game.url).host.toLowerCase();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            if (mounted) {
              setState(() => _progress = progress);
            }
          },
          onNavigationRequest: _allowNavigation,
        ),
      )
      ..loadRequest(Uri.parse(widget.game.url));
  }

  NavigationDecision _allowNavigation(NavigationRequest request) {
    final uri = Uri.tryParse(request.url);
    final host = uri?.host.toLowerCase() ?? '';
    final allowed =
        uri != null &&
        uri.scheme == 'https' &&
        (host == _allowedHost || host.endsWith('.$_allowedHost'));
    if (allowed) return NavigationDecision.navigate;

    if (mounted && !_blockedNoticeShown) {
      _blockedNoticeShown = true;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'That link leaves the approved game site, so it was blocked.',
          ),
        ),
      );
    }
    return NavigationDecision.prevent;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KidTokens.background,
      appBar: AppBar(
        title: Text(widget.game.title),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Reload game',
            onPressed: () => _controller.reload(),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_progress < 100) LinearProgressIndicator(value: _progress / 100),
          Expanded(
            child: ColoredBox(
              color: KidTokens.midnight900,
              child: WebViewWidget(controller: _controller),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(
              KidTokens.space4,
              KidTokens.space3,
              KidTokens.space4,
              KidTokens.space4,
            ),
            decoration: const BoxDecoration(
              color: KidTokens.card,
              border: Border(top: BorderSide(color: KidTokens.border)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: KidTokens.sky700,
                  size: 18,
                ),
                const SizedBox(width: KidTokens.space2),
                Expanded(
                  child: Text(
                    'Browser games do not award KidDo points. '
                    'Use the in-app games for rewards!',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: KidTokens.inkMuted),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
