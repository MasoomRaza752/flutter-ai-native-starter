import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../branding/tokens/brand.dart';
import '../../../ui/ui.dart';
import '../controller/tasks_controller.dart';

/// One task, loaded fresh from the API.
class TaskDetailScreen extends ConsumerWidget {
  const TaskDetailScreen({super.key, required this.taskId});
  final int taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const AppText('Task')),
      body: ref.watch(taskProvider(taskId)).when(
        skipLoadingOnRefresh: false,
        loading: () => const ListSkeleton(rows: 2, height: 120),
        error: (e, _) => ErrorView(message: '$e', onRetry: () => ref.invalidate(taskProvider(taskId))),
        data: (t) => ListView(padding: const EdgeInsets.all(16), children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                StatusPill(done: t.completed),
                const SizedBox(height: 14),
                AppText(t.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 18),
                CopyField(label: 'Task ID', value: '${t.id}'),
                const SizedBox(height: 12),
                AppText('Owner: user ${t.userId}', style: const TextStyle(color: Brand.inkSoft)),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}
