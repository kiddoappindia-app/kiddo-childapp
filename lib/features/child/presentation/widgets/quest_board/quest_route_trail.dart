import 'package:flutter/material.dart';
import 'package:kiddo_shared/constants/quest_board_copy.dart';
import 'package:kiddo_shared/models/task.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

import 'quest_task_style.dart';

/// A milestone route through today's quests.
///
/// The route line is the one deliberate load motion on the dashboard: it draws
/// from the first waypoint to the last, revealing stickers as it passes. When
/// animations are disabled, or the child turned animations off, the route is
/// shown fully drawn with no ticker running.
class QuestRouteTrail extends StatefulWidget {
  const QuestRouteTrail({
    super.key,
    required this.todayTasks,
    required this.animate,
    this.onOpenActiveLane,
  });

  final List<Task> todayTasks;
  final bool animate;
  final VoidCallback? onOpenActiveLane;

  @override
  State<QuestRouteTrail> createState() => _QuestRouteTrailState();
}

class _QuestRouteTrailState extends State<QuestRouteTrail>
    with SingleTickerProviderStateMixin {
  static const int _maxWaypoints = 5;

  late final AnimationController _controller;
  late final Animation<double> _reveal;
  bool _played = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: KidTokens.durationSlow * 2,
    );
    _reveal = CurvedAnimation(parent: _controller, curve: KidTokens.ease);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _playOnce();
  }

  @override
  void didUpdateWidget(covariant QuestRouteTrail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.animate && widget.animate) {
      _played = false;
      _controller.value = 0;
      _playOnce();
    } else if (oldWidget.animate && !widget.animate) {
      _controller.value = 1;
    }
  }

  void _playOnce() {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!widget.animate || reduceMotion) {
      _played = true;
      _controller.value = 1;
      return;
    }
    if (_played) return;
    _played = true;
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ordered = [...widget.todayTasks]
      ..sort(QuestTaskStyle.compareForBoard);
    final shown = ordered.take(_maxWaypoints).toList();
    final extra = ordered.length - shown.length;
    final cleared = ordered.where((task) => task.isDone).length;
    final remaining = ordered.length - cleared;

    final message = ordered.isEmpty
        ? '${QuestBoardCopy.routeEmpty} ${QuestBoardCopy.routeEmptyNext}'
        : remaining == 0
        ? QuestBoardCopy.routeComplete
        : '${QuestBoardCopy.routeRemaining(remaining)} '
              '${QuestBoardCopy.routeRemainingHint}';

    return Container(
      padding: const EdgeInsets.all(KidTokens.space4),
      decoration: BoxDecoration(
        color: KidTokens.card,
        borderRadius: BorderRadius.circular(KidTokens.radiusXl),
        border: Border.all(color: KidTokens.border),
        boxShadow: KidTokens.shadowSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: KidTokens.surfaceSky,
                  borderRadius: BorderRadius.circular(KidTokens.radiusMd),
                ),
                child: const Icon(
                  Icons.route_rounded,
                  color: KidTokens.sky700,
                  size: 21,
                ),
              ),
              const SizedBox(width: KidTokens.space3),
              Expanded(
                child: Text(
                  QuestBoardCopy.routeTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: KidTokens.midnight,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (ordered.isNotEmpty)
                Semantics(
                  label: '$cleared of ${ordered.length} quests cleared',
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: KidTokens.space2,
                      vertical: KidTokens.space1,
                    ),
                    decoration: BoxDecoration(
                      color: KidTokens.surfaceLeaf,
                      borderRadius: BorderRadius.circular(KidTokens.radiusFull),
                    ),
                    child: Text(
                      '$cleared/${ordered.length} ${QuestBoardCopy.routeClearedLabel}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: KidTokens.leaf700,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: KidTokens.space3),
          Semantics(
            label: ordered.isEmpty
                ? QuestBoardCopy.routeEmpty
                : '$cleared of ${ordered.length} quests cleared',
            child: SizedBox(
              height: 64,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final centers = _nodeCenters(
                    constraints.maxWidth,
                    shown.length,
                  );
                  return AnimatedBuilder(
                    animation: _reveal,
                    builder: (context, _) {
                      final progress = _reveal.value;
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _RoutePainter(
                                progress: progress,
                                centers: centers,
                                trackColor: KidTokens.cloud300,
                                revealColors: const [
                                  KidTokens.sky,
                                  KidTokens.leaf,
                                ],
                              ),
                            ),
                          ),
                          for (var index = 0; index < centers.length; index++)
                            Positioned(
                              left: centers[index] - 18,
                              top: 14,
                              child: Opacity(
                                opacity: _nodeOpacity(
                                  progress,
                                  index,
                                  centers.length,
                                ),
                                child: _MilestoneSticker(
                                  index: index,
                                  task: index < shown.length
                                      ? shown[index]
                                      : null,
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ),
          if (extra > 0) ...[
            const SizedBox(height: KidTokens.space1),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                QuestBoardCopy.moreToday(extra),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: KidTokens.inkMuted,
                ),
              ),
            ),
          ],
          const SizedBox(height: KidTokens.space2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(
                  Icons.signpost_rounded,
                  size: 16,
                  color: KidTokens.sky700,
                ),
              ),
              const SizedBox(width: KidTokens.space2),
              Expanded(
                child: Text(
                  message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: KidTokens.inkMuted,
                    height: KidTokens.lineHeightNormal,
                  ),
                ),
              ),
            ],
          ),
          if (remaining > 0 && widget.onOpenActiveLane != null) ...[
            const SizedBox(height: KidTokens.space1),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: widget.onOpenActiveLane,
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                label: Text(QuestBoardCopy.routeOpenActive),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  textStyle: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static List<double> _nodeCenters(double width, int count) {
    const radius = 18.0;
    if (count <= 1) return [width / 2];
    final start = radius;
    final end = width - radius;
    return List<double>.generate(
      count,
      (index) => start + (end - start) * index / (count - 1),
    );
  }

  static double _nodeOpacity(double progress, int index, int count) {
    if (count <= 1) return progress.clamp(0.0, 1.0).toDouble();
    final threshold = index / (count - 1);
    return ((progress - threshold + 0.08) / 0.2).clamp(0.0, 1.0).toDouble();
  }
}

class _MilestoneSticker extends StatelessWidget {
  const _MilestoneSticker({required this.index, required this.task});

  final int index;
  final Task? task;

  @override
  Widget build(BuildContext context) {
    final task = this.task;
    final accent = task == null
        ? KidTokens.sky700
        : QuestTaskStyle.strongAccentForTask(task);
    final surface = task == null
        ? KidTokens.surfaceSky
        : QuestTaskStyle.softSurfaceForTask(task);
    final icon = task == null
        ? Icons.flag_rounded
        : QuestTaskStyle.iconForTask(task);
    final label = task == null
        ? QuestBoardCopy.routeWaypoint
        : '${QuestBoardCopy.routeWaypoint} ${index + 1}: ${task.title}';

    return Semantics(
      label: label,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: surface,
          shape: BoxShape.circle,
          border: Border.all(color: accent, width: 2),
          boxShadow: KidTokens.shadowSm,
        ),
        child: Icon(icon, color: accent, size: 18),
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  const _RoutePainter({
    required this.progress,
    required this.centers,
    required this.trackColor,
    required this.revealColors,
  });

  final double progress;
  final List<double> centers;
  final Color trackColor;
  final List<Color> revealColors;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final middleY = size.height / 2;
    final path = _buildPath(size, middleY);
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, trackPaint);

    if (progress <= 0) return;
    final metric = path.computeMetrics().first;
    final reveal = metric.extractPath(
      0,
      metric.length * progress.clamp(0.0, 1.0).toDouble(),
    );
    final revealPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = LinearGradient(
        colors: revealColors,
      ).createShader(Offset.zero & size);
    canvas.drawPath(reveal, revealPaint);
  }

  Path _buildPath(Size size, double middleY) {
    final path = Path();
    if (centers.length <= 1) {
      path
        ..moveTo(18, middleY)
        ..lineTo(size.width - 18, middleY);
      return path;
    }

    path.moveTo(centers.first, middleY);
    for (var index = 1; index < centers.length; index++) {
      final from = centers[index - 1];
      final to = centers[index];
      final middleX = (from + to) / 2;
      final lift = index.isOdd ? -7.0 : 7.0;
      path.cubicTo(
        middleX,
        middleY + lift,
        middleX,
        middleY + lift,
        to,
        middleY,
      );
    }
    return path;
  }

  @override
  bool shouldRepaint(covariant _RoutePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.centers != centers ||
      oldDelegate.trackColor != trackColor;
}
