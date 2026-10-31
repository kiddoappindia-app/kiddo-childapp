import 'package:flutter/material.dart';
import 'package:kiddo_shared/widgets/shadcn_empty_state.dart';
import 'package:kiddo_shared/widgets/shadcn_app_bar.dart';

class ActivityFeedScreen extends StatefulWidget {
  const ActivityFeedScreen({super.key});

  @override
  State<ActivityFeedScreen> createState() => _ActivityFeedScreenState();
}

class _ActivityFeedScreenState extends State<ActivityFeedScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ShadcnAppBar(title: 'Activity Feed'),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : const ShadcnEmptyState(
              icon: Icons.timeline,
              title: 'No activity yet',
              subtitle: 'Complete tasks to see your activity here!',
            ),
    );
  }
}
