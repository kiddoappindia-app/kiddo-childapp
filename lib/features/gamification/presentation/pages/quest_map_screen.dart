import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_child/core/ui/quest_atlas_ui.dart';
import 'package:kiddo_child/features/school/presentation/controllers/school_provider.dart';
import 'package:kiddo_shared/models/task.dart';
import 'package:kiddo_shared/services/logger.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

class QuestMapScreen extends StatefulWidget {
  const QuestMapScreen({super.key});

  @override
  State<QuestMapScreen> createState() => _QuestMapScreenState();
}

class _QuestMapScreenState extends State<QuestMapScreen> {
  List<Task> _tasks = [];
  bool _loading = true;
  final TransformationController _transformationController =
      TransformationController();

  @override
  void initState() {
    super.initState();
    _loadTasks();
    _transformationController.value = Matrix4.identity()
      ..translateByDouble(-400.0, -500.0, 0.0, 1.0);
  }

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  Future<void> _loadTasks() async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final provider = context.read<SchoolProvider>();
      await provider.fetchAllTasks();
      if (!mounted) return;
      setState(() => _tasks = provider.allTasks);
    } catch (error) {
      Logger.error('Map load failed: $error');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quest Map'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: KidTokens.space4),
            child: Center(
              child: QuestBadge(
                label: 'Star route',
                icon: Icons.stars_rounded,
                color: KidTokens.marigold700,
                background: KidTokens.surfaceMarigold,
              ),
            ),
          ),
        ],
      ),
      body: _loading
          ? const QuestLoading(message: 'Drawing the quest mapâ€¦')
          : _tasks.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(KidTokens.space4),
              child: QuestEmptyState(
                icon: Icons.map_rounded,
                title: 'No quests on the map',
                message:
                    'New quests will appear here as soon as a grown-up adds them.',
                actionLabel: 'Refresh map',
                onAction: _loadTasks,
              ),
            )
          : _buildMapGrid(),
    );
  }

  Widget _buildMapGrid() {
    final positions = <Offset>[];
    final random = math.Random(42);
    for (var index = 0; index < _tasks.length; index++) {
      final angle = (index * 0.8) + (random.nextDouble() * 0.4);
      final radius = 150 + (index * 120.0);
      positions.add(
        Offset(500 + math.cos(angle) * radius, 600 + math.sin(angle) * radius),
      );
    }

    return InteractiveViewer(
      transformationController: _transformationController,
      boundaryMargin: const EdgeInsets.all(1000),
      minScale: 0.3,
      maxScale: 1.5,
      child: SizedBox(
        width: 2000,
        height: 2000,
        child: Stack(
          children: [
            CustomPaint(
              size: const Size(2000, 2000),
              painter: _MapPathPainter(positions: positions),
            ),
            ...List.generate(_tasks.length, (index) {
              return Positioned(
                left: positions[index].dx - 65,
                top: positions[index].dy - 60,
                child: _QuestMarker(
                  task: _tasks[index],
                  onTap: () => _showQuestDetails(context, _tasks[index]),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  void _showQuestDetails(BuildContext context, Task task) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: KidTokens.card.withValues(alpha: 0),
      builder: (context) => Container(
        padding: const EdgeInsets.all(KidTokens.space5),
        decoration: const BoxDecoration(
          color: KidTokens.card,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(KidTokens.radius2xl),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: KidTokens.cloud300,
                    borderRadius: BorderRadius.circular(KidTokens.radiusFull),
                  ),
                ),
              ),
              const SizedBox(height: KidTokens.space4),
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: _categorySurface(task.category),
                      borderRadius: BorderRadius.circular(KidTokens.radiusMd),
                    ),
                    child: Icon(
                      _categoryIcon(task.category),
                      color: _categoryColor(task.category),
                    ),
                  ),
                  const SizedBox(width: KidTokens.space3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.category.toUpperCase(),
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: _categoryColor(task.category),
                                fontWeight: FontWeight.w800,
                                letterSpacing: KidTokens.trackingWide,
                              ),
                        ),
                        Text(
                          task.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge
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
              if (task.description.isNotEmpty) ...[
                const SizedBox(height: KidTokens.space3),
                Text(
                  task.description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: KidTokens.inkMuted,
                    height: KidTokens.lineHeightRelaxed,
                  ),
                ),
              ],
              const SizedBox(height: KidTokens.space4),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(KidTokens.space3),
                      decoration: BoxDecoration(
                        color: KidTokens.surfaceMarigold,
                        borderRadius: BorderRadius.circular(KidTokens.radiusMd),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.stars_rounded,
                            color: KidTokens.marigold700,
                          ),
                          const SizedBox(width: KidTokens.space1),
                          Text(
                            '${task.points} points',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(
                                  color: KidTokens.marigold700,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: KidTokens.space2),
                  FilledButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _categoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'chores':
        return KidTokens.leaf700;
      case 'school':
        return KidTokens.sky700;
      case 'fitness':
        return KidTokens.coral700;
      default:
        return KidTokens.marigold700;
    }
  }

  Color _categorySurface(String category) {
    switch (category.toLowerCase()) {
      case 'chores':
        return KidTokens.surfaceLeaf;
      case 'school':
        return KidTokens.surfaceSky;
      case 'fitness':
        return KidTokens.surfaceCoral;
      default:
        return KidTokens.surfaceMarigold;
    }
  }

  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'chores':
        return Icons.home_rounded;
      case 'school':
        return Icons.menu_book_rounded;
      case 'fitness':
        return Icons.fitness_center_rounded;
      default:
        return Icons.rocket_launch_rounded;
    }
  }
}

class _MapPathPainter extends CustomPainter {
  _MapPathPainter({required this.positions});

  final List<Offset> positions;

  @override
  void paint(Canvas canvas, Size size) {
    if (positions.length < 2) return;

    final paint = Paint()
      ..color = KidTokens.sky700.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    for (var index = 0; index < positions.length - 1; index++) {
      final from = positions[index];
      final to = positions[index + 1];
      final path = Path()
        ..moveTo(from.dx, from.dy)
        ..quadraticBezierTo(
          (from.dx + to.dx) / 2 + 50,
          (from.dy + to.dy) / 2 - 50,
          to.dx,
          to.dy,
        );
      _drawDashedPath(canvas, path, paint);
    }
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    const dashWidth = 12.0;
    const dashSpace = 10.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, distance + dashWidth),
          paint,
        );
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MapPathPainter oldDelegate) =>
      oldDelegate.positions != positions;
}

class _QuestMarker extends StatelessWidget {
  const _QuestMarker({required this.task, required this.onTap});

  final Task task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = _categoryColor(task.category);
    final surface = _categorySurface(task.category);

    return Semantics(
      button: true,
      label: '${task.title}, ${task.points} points',
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 86,
                  height: 86,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: surface,
                    border: Border.all(color: color, width: 3),
                    boxShadow: KidTokens.shadowMd,
                  ),
                  child: Icon(
                    _categoryIcon(task.category),
                    color: color,
                    size: 34,
                  ),
                ),
                if (task.isDone)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: KidTokens.leaf,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: KidTokens.white,
                        size: 14,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: KidTokens.space2),
            Container(
              constraints: const BoxConstraints(maxWidth: 136),
              padding: const EdgeInsets.symmetric(
                horizontal: KidTokens.space2,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: KidTokens.card,
                borderRadius: BorderRadius.circular(KidTokens.radiusFull),
                border: Border.all(color: KidTokens.border),
                boxShadow: KidTokens.shadowSm,
              ),
              child: Text(
                task.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: KidTokens.midnight,
                  fontWeight: FontWeight.w800,
                  letterSpacing: KidTokens.trackingNormal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _categoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'chores':
        return KidTokens.leaf700;
      case 'school':
        return KidTokens.sky700;
      case 'fitness':
        return KidTokens.coral700;
      default:
        return KidTokens.marigold700;
    }
  }

  Color _categorySurface(String category) {
    switch (category.toLowerCase()) {
      case 'chores':
        return KidTokens.surfaceLeaf;
      case 'school':
        return KidTokens.surfaceSky;
      case 'fitness':
        return KidTokens.surfaceCoral;
      default:
        return KidTokens.surfaceMarigold;
    }
  }

  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'chores':
        return Icons.home_rounded;
      case 'school':
        return Icons.menu_book_rounded;
      case 'fitness':
        return Icons.fitness_center_rounded;
      default:
        return Icons.rocket_launch_rounded;
    }
  }
}

