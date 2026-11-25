import 'dart:async';
import 'dart:math';

import 'package:chess/chess.dart' as chess;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:simple_chess_board/simple_chess_board.dart';

import 'package:kiddo_child/core/ui/quest_atlas_ui.dart';
import 'package:kiddo_shared/widgets/kiddo_background.dart';
import 'package:kiddo_shared/widgets/kiddo_glass_card.dart';
import 'package:kiddo_shared/services/logger.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/avatar_moment.dart';
import 'package:kiddo_child/features/rewards/presentation/controllers/wallet_provider.dart';
import 'package:kiddo_child/features/auth/presentation/controllers/auth_provider.dart';
import 'package:kiddo_child/features/gamification/presentation/controllers/gamification_provider.dart';
import 'package:kiddo_shared/animations/reward_explosion.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

enum GameMode { pvp, pvc }

class ChessScreen extends StatefulWidget {
  const ChessScreen({super.key});

  @override
  State<ChessScreen> createState() => _ChessScreenState();
}

class _ChessScreenState extends State<ChessScreen> {
  chess.Chess _game = chess.Chess();
  GameMode _mode = GameMode.pvc;
  BoardArrow? _lastMove;
  bool _isGameOver = false;
  bool _claiming = false;
  bool _showConfetti = false;
  bool _engineThinking = false;
  int _elo = 1000;
  String _gameStatus = "White's Turn";

  final List<Map<String, dynamic>> _matchHistory = [
    {
      'date': 'Today',
      'opponent': 'AI Level 1',
      'result': 'win',
      'moves': 18,
      'eloChange': '+15',
    },
    {
      'date': 'Yesterday',
      'opponent': 'AI Level 2',
      'result': 'loss',
      'moves': 24,
      'eloChange': '-5',
    },
  ];

  final List<Map<String, dynamic>> _achievements = [
    {
      'id': 'rookie',
      'title': 'FIRST STEP',
      'desc': 'Complete your first chess match.',
      'unlocked': true,
      'xp': 50,
    },
    {
      'id': 'checkmate',
      'title': 'CHECKMATE KING',
      'desc': 'Defeat the computer with checkmate.',
      'unlocked': false,
      'xp': 100,
    },
    {
      'id': 'tactician',
      'title': 'QUICK MIND',
      'desc': 'Finish a full match in under 20 moves.',
      'unlocked': false,
      'xp': 150,
    },
    {
      'id': 'grandmaster',
      'title': 'GRANDMASTER ELO',
      'desc': 'Reach 1050 Elo.',
      'unlocked': false,
      'xp': 200,
    },
  ];

  int get _movesCount => (_game.history.length / 2).floor();

  void _handleMove({required ShortMove move}) {
    if (_isGameOver || _engineThinking) return;

    final didMove = _moveOnGame(move.from, move.to, promotion: move.promotion);
    if (!didMove) return;

    _afterMove(move.from, move.to);
  }

  bool _moveOnGame(String from, String to, {PieceType? promotion}) {
    final movePayload = <String, String>{
      'from': from,
      'to': to,
      if (promotion != null) 'promotion': _promotionCode(promotion),
    };

    return _game.move(movePayload);
  }

  void _afterMove(String from, String to) {
    setState(() {
      _lastMove = BoardArrow(
        from: from,
        to: to,
        color: KidTokens.sky.withValues(alpha: 0.55),
      );
      _updateGameStatus();
    });

    if (_isGameOver) return;

    if (_mode == GameMode.pvc && _game.turn == chess.Color.BLACK) {
      Timer(const Duration(milliseconds: 650), _makeAIMove);
    }
  }

  void _makeAIMove() {
    if (_isGameOver || !mounted || _game.turn != chess.Color.BLACK) return;

    final moves = _game.generate_moves();
    if (moves.isEmpty) return;

    setState(() => _engineThinking = true);

    final random = Random();
    var bestMove = moves[random.nextInt(moves.length)];
    var bestValue = -1;

    for (final move in moves) {
      final captured = move.captured;
      if (captured == null) continue;

      final value = _pieceValue(captured);
      if (value > bestValue) {
        bestValue = value;
        bestMove = move;
      }
    }

    final from = bestMove.fromAlgebraic;
    final to = bestMove.toAlgebraic;
    _game.move({'from': from, 'to': to, 'promotion': 'q'});

    if (!mounted) return;
    setState(() {
      _engineThinking = false;
      _lastMove = BoardArrow(
        from: from,
        to: to,
        color: KidTokens.sky.withValues(alpha: 0.55),
      );
      _updateGameStatus();
    });
  }

  int _pieceValue(chess.PieceType type) {
    switch (type) {
      case chess.PieceType.PAWN:
        return 10;
      case chess.PieceType.KNIGHT:
      case chess.PieceType.BISHOP:
        return 30;
      case chess.PieceType.ROOK:
        return 50;
      case chess.PieceType.QUEEN:
        return 90;
      case chess.PieceType.KING:
        return 900;
      default:
        return 0;
    }
  }

  String _promotionCode(PieceType type) {
    switch (type) {
      case PieceType.queen:
        return 'q';
      case PieceType.rook:
        return 'r';
      case PieceType.bishop:
        return 'b';
      case PieceType.knight:
        return 'n';
      default:
        return 'q';
    }
  }

  Future<PieceType?> _selectPromotionPiece() {
    return showDialog<PieceType>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose promotion'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _promotionTile('Queen', PieceType.queen),
            _promotionTile('Rook', PieceType.rook),
            _promotionTile('Bishop', PieceType.bishop),
            _promotionTile('Knight', PieceType.knight),
          ],
        ),
      ),
    );
  }

  Widget _promotionTile(String label, PieceType pieceType) {
    return ListTile(
      title: Text(label),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => Navigator.of(context).pop(pieceType),
    );
  }

  void _updateGameStatus() {
    if (_game.in_checkmate) {
      _isGameOver = true;
      final whiteToMove = _game.turn == chess.Color.WHITE;
      _gameStatus = whiteToMove
          ? 'Checkmate! Black wins.'
          : 'Checkmate! White wins.';
      _handleGameOver(result: whiteToMove ? 'loss' : 'win');
      return;
    }

    if (_game.in_draw) {
      _isGameOver = true;
      _gameStatus = 'Draw match.';
      _handleGameOver(result: 'draw');
      return;
    }

    _gameStatus = _game.turn == chess.Color.WHITE
        ? "White's Turn"
        : "Black's Turn";
  }

  Future<void> _handleGameOver({required String result}) async {
    setState(() {
      _achievements.firstWhere((item) => item['id'] == 'rookie')['unlocked'] =
          true;
      if (result == 'win') {
        _achievements.firstWhere(
          (item) => item['id'] == 'checkmate',
        )['unlocked'] = true;
        if (_movesCount < 20) {
          _achievements.firstWhere(
            (item) => item['id'] == 'tactician',
          )['unlocked'] = true;
        }
      }
    });

    if (result == 'win') {
      setState(() {
        _elo += 20;
        _showConfetti = true;
        if (_elo > 1050) {
          _achievements.firstWhere(
            (item) => item['id'] == 'grandmaster',
          )['unlocked'] = true;
        }
      });
      Timer(const Duration(milliseconds: 3500), () {
        if (mounted) setState(() => _showConfetti = false);
      });
    } else if (result == 'draw') {
      setState(() => _elo += 5);
    } else {
      setState(() => _elo = max(1000, _elo - 5));
    }

    _matchHistory.insert(0, {
      'date': 'Just now',
      'opponent': _mode == GameMode.pvc ? 'AI Level 1' : 'Player 2',
      'result': result,
      'moves': _movesCount,
      'eloChange': result == 'win'
          ? '+20'
          : result == 'draw'
          ? '+5'
          : '-5',
    });

    if (result == 'loss') {
      _showVictoryDialog(0, result: result);
      return;
    }

    await _claimReward(result: result);
  }

  Future<void> _claimReward({required String result}) async {
    final auth = context.read<AuthProvider>();
    final wallet = context.read<WalletProvider>();
    setState(() => _claiming = true);

    try {
      final response = await wallet.claimGameReward('/games/chess/reward', {
        'moves': _movesCount,
        'result': result,
      });
      await auth.refreshProfile();
      if (!mounted) return;
      final rawPoints = response?['pointsAwarded'];
      final awarded = rawPoints is num ? rawPoints.toInt() : 0;
      final rawLevel = response?['level'];
      final level = rawLevel is num ? rawLevel.toInt() : null;
      // Completing a match advances the profile level; refresh the dashboard
      // card so the new level is visible on the way back.
      context.read<GamificationProvider>().fetchProgress();
      _showVictoryDialog(awarded, result: result, level: level);
    } catch (error) {
      Logger.error('Failed to claim chess reward: $error');
      // Never show points the server did not confirm.
      if (mounted) _showVictoryDialog(0, result: result);
    } finally {
      if (mounted) setState(() => _claiming = false);
    }
  }

  void _showVictoryDialog(int points, {required String result, int? level}) {
    final kind = result == 'win'
        ? AvatarMomentKind.win
        : result == 'draw'
        ? AvatarMomentKind.draw
        : AvatarMomentKind.loss;
    final title = result == 'win'
        ? 'CHECKMATE!'
        : result == 'draw'
        ? 'DRAW MATCH!'
        : 'NICE TRY!';
    final message = result == 'win'
        ? 'Smart strategy. You controlled the board.'
        : result == 'draw'
        ? 'Close battle. Both sides held the line.'
        : 'Play again to sharpen your pattern recognition.';

    unawaited(
      showAvatarMoment(
        context,
        kind: kind,
        title: title,
        message: message,
        points: points,
        level: level,
        primaryLabel: 'Home',
        onPrimary: () => Navigator.popUntil(context, (route) => route.isFirst),
        secondaryLabel: 'Play again',
        onSecondary: _resetGame,
      ),
    );
  }

  void _resetGame() {
    setState(() {
      _game = chess.Chess();
      _lastMove = null;
      _isGameOver = false;
      _engineThinking = false;
      _showConfetti = false;
      _gameStatus = "White's Turn";
    });
  }

  void _openHistorySheet() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(KidTokens.radius2xl),
        ),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(KidTokens.space5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.history_rounded, color: KidTokens.sky700),
                const SizedBox(width: KidTokens.space2),
                Text(
                  'Match history',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: KidTokens.midnight,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: KidTokens.space3),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _matchHistory.length,
                itemBuilder: (context, index) {
                  final log = _matchHistory[index];
                  final result = log['result'] as String;
                  final color = result == 'win'
                      ? KidTokens.leaf700
                      : result == 'draw'
                      ? KidTokens.marigold700
                      : KidTokens.coral700;
                  final surface = result == 'win'
                      ? KidTokens.surfaceLeaf
                      : result == 'draw'
                      ? KidTokens.surfaceMarigold
                      : KidTokens.surfaceCoral;
                  return Container(
                    margin: const EdgeInsets.only(bottom: KidTokens.space2),
                    padding: const EdgeInsets.all(KidTokens.space3),
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: BorderRadius.circular(KidTokens.radiusLg),
                      border: Border.all(color: color.withValues(alpha: 0.35)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.grid_on_rounded, color: color),
                        const SizedBox(width: KidTokens.space3),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${log['opponent']} - ${result.toUpperCase()}',
                                style: Theme.of(context).textTheme.labelLarge
                                    ?.copyWith(
                                      color: KidTokens.midnight,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                              Text(
                                '${log['date']} · ${log['moves']} moves',
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(color: KidTokens.inkMuted),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          log['eloChange'].toString(),
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: color,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userPoints = context.watch<AuthProvider>().user?.points ?? 0;

    return Scaffold(
      backgroundColor: KidTokens.background,
      appBar: AppBar(
        title: const Text('Chess'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded),
            tooltip: 'Match history',
            onPressed: _openHistorySheet,
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'New game',
            onPressed: _resetGame,
          ),
        ],
      ),
      body: KidDoBackground(
        child: SafeArea(
          child: Stack(
            children: [
              ListView(
                padding: const EdgeInsets.fromLTRB(
                  KidTokens.space4,
                  KidTokens.space3,
                  KidTokens.space4,
                  KidTokens.space8,
                ),
                children: [
                  KidDoGlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: KidTokens.surfaceMarigold,
                                borderRadius: BorderRadius.circular(
                                  KidTokens.radiusLg,
                                ),
                              ),
                              child: const Icon(
                                Icons.grid_on_rounded,
                                color: KidTokens.marigold700,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: KidTokens.space3),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _mode == GameMode.pvc
                                        ? 'VS COMPUTER'
                                        : 'VS PLAYER',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: KidTokens.marigold700,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: KidTokens.trackingWide,
                                        ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _engineThinking
                                        ? 'Computer is thinking…'
                                        : _gameStatus,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          color: KidTokens.midnight,
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: KidTokens.space3),
                        SegmentedButton<GameMode>(
                          segments: const [
                            ButtonSegment(
                              value: GameMode.pvc,
                              label: Text('PvC'),
                            ),
                            ButtonSegment(
                              value: GameMode.pvp,
                              label: Text('PvP'),
                            ),
                          ],
                          selected: {_mode},
                          onSelectionChanged: (selection) {
                            setState(() => _mode = selection.first);
                            _resetGame();
                          },
                          style: SegmentedButton.styleFrom(
                            backgroundColor: KidTokens.background,
                            selectedBackgroundColor: KidTokens.surfaceSky,
                            selectedForegroundColor: KidTokens.midnight,
                            foregroundColor: KidTokens.inkMuted,
                            side: const BorderSide(color: KidTokens.border),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: KidTokens.space3),
                  KidDoGlassCard(
                    padding: const EdgeInsets.all(KidTokens.space2),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(KidTokens.radiusLg),
                      child: SimpleChessBoard(
                        engineThinking: _engineThinking,
                        fen: _game.fen,
                        onMove: _handleMove,
                        blackSideAtBottom: false,
                        whitePlayerType: PlayerType.human,
                        blackPlayerType: _mode == GameMode.pvp
                            ? PlayerType.human
                            : PlayerType.computer,
                        lastMoveToHighlight: _lastMove,
                        onPromote: _selectPromotionPiece,
                        onPromotionCommited:
                            ({required moveDone, required pieceType}) {
                              moveDone.promotion = pieceType;
                              _handleMove(move: moveDone);
                            },
                        onTap: ({required cellCoordinate}) {},
                        cellHighlights: const {},
                        showPossibleMoves: true,
                        chessBoardColors: ChessBoardColors()
                          ..lightSquaresColor = KidTokens.marigold100
                          ..darkSquaresColor = KidTokens.sky700
                          ..coordinatesZoneColor = KidTokens.background
                          ..coordinatesColor = KidTokens.midnight
                          ..lastMoveArrowColor = KidTokens.marigold700,
                      ),
                    ),
                  ),
                  const SizedBox(height: KidTokens.space3),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Moves',
                          '$_movesCount',
                          Icons.route_rounded,
                        ),
                      ),
                      const SizedBox(width: KidTokens.space2),
                      Expanded(
                        child: _buildStatCard(
                          'Elo',
                          '$_elo',
                          Icons.workspace_premium_rounded,
                        ),
                      ),
                      const SizedBox(width: KidTokens.space2),
                      Expanded(
                        child: _buildStatCard(
                          'Points',
                          '$userPoints',
                          Icons.star_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: KidTokens.space3),
                  KidDoGlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const QuestSectionTitle(
                          title: 'Chess achievements',
                          subtitle: 'Marks earned at the board.',
                        ),
                        const SizedBox(height: KidTokens.space3),
                        ..._achievements.map(_buildAchievement),
                      ],
                    ),
                  ),
                ],
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: RewardExplosion(active: _showConfetti, particles: 36),
                ),
              ),
              if (_claiming)
                Positioned.fill(
                  child: Container(
                    color: KidTokens.midnight.withValues(alpha: 0.25),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon) {
    return KidDoGlassCard(
      padding: const EdgeInsets.symmetric(
        horizontal: KidTokens.space2,
        vertical: KidTokens.space4,
      ),
      child: Column(
        children: [
          Icon(icon, color: KidTokens.sky700, size: 20),
          const SizedBox(height: KidTokens.space1),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: KidTokens.midnight,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: KidTokens.inkMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievement(Map<String, dynamic> achievement) {
    final unlocked = achievement['unlocked'] == true;
    final color = unlocked ? KidTokens.marigold700 : KidTokens.inkMuted;
    final surface = unlocked ? KidTokens.surfaceMarigold : KidTokens.background;
    return Container(
      margin: const EdgeInsets.only(bottom: KidTokens.space2),
      padding: const EdgeInsets.all(KidTokens.space3),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(KidTokens.radiusMd),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(
            unlocked ? Icons.verified_rounded : Icons.lock_rounded,
            color: color,
          ),
          const SizedBox(width: KidTokens.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  achievement['title'].toString(),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: KidTokens.midnight,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  achievement['desc'].toString(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: KidTokens.inkMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: KidTokens.space2),
          Text(
            '+${achievement['xp']} XP',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
