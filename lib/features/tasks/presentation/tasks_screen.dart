import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../branding/tokens/brand.dart';
import '../../../config/router/navigation.dart';
import '../../../ui/ui.dart';
import '../controller/tasks_controller.dart';
import '../domain/task.dart';

/// Task list with progress, filter chips, pull to refresh and tap-to-toggle.
class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  Future<void> _toggle(BuildContext context, WidgetRef ref, Task t) async {
    final error = await ref.read(tasksControllerProvider.notifier).toggle(t.id);
    if (error != null && context.mounted) showMessage(context, error);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(tasksControllerProvider);
    final controller = ref.read(tasksControllerProvider.notifier);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: Brand.primary,
          onRefresh: controller.load,
          child: CustomScrollView(slivers: [
            SliverToBoxAdapter(child: _Header(state: s)),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final f in TaskFilter.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: AppText(f.label),
                          selected: s.filter == f,
                          onSelected: (_) => controller.setFilter(f),
                          selectedColor: Brand.ink,
                          showCheckmark: false,
                          labelStyle: TextStyle(color: s.filter == f ? Colors.white : Brand.ink, fontWeight: FontWeight.w700),
                          shape: const StadiumBorder(side: BorderSide(color: Brand.line)),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (s.loading && s.tasks.isEmpty)
              const SliverToBoxAdapter(child: ListSkeleton())
            else if (s.error != null && s.tasks.isEmpty)
              SliverFillRemaining(hasScrollBody: false, child: ErrorView(message: s.error!, onRetry: controller.load))
            else if (s.visible.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: AppText('Nothing here.', style: TextStyle(color: Brand.inkSoft))),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                sliver: SliverList.separated(
                  itemCount: s.visible.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final t = s.visible[i];
                    return _TaskTile(task: t, onToggle: () => _toggle(context, ref, t), onOpen: () => context.openTask(t.id));
                  },
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.state});
  final TasksState state;

  @override
  Widget build(BuildContext context) {
    final total = state.tasks.length;
    final progress = total == 0 ? 0.0 : state.doneCount / total;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 10, 12, 14),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(gradient: Brand.heroGradient, borderRadius: BorderRadius.circular(28)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const AppLogo(light: true),
        const SizedBox(height: 22),
        AppText(
          'Today’s tasks',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        AppText('${state.doneCount} of $total done', style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: Colors.white24,
            valueColor: const AlwaysStoppedAnimation(Brand.accent),
          ),
        ),
      ]),
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({required this.task, required this.onToggle, required this.onOpen});
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 10, 14, 10),
        child: Row(children: [
          IconButton(
            tooltip: task.completed ? 'Mark as open' : 'Mark as done',
            onPressed: onToggle,
            icon: Icon(
              task.completed ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              color: task.completed ? Brand.success : Brand.inkSoft,
            ),
          ),
          Expanded(
            child: AppText(
              task.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: task.completed ? Brand.inkSoft : Brand.ink,
                decoration: task.completed ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Brand.inkSoft),
        ]),
      ),
    ),
  );
}
