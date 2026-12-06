import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/tasks/presentation/task_detail_screen.dart';
import '../../features/tasks/presentation/tasks_screen.dart';
import 'route_names.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      GoRoute(path: AppRoute.tasks.path, builder: (_, _) => const TasksScreen()),
      GoRoute(
        path: AppRoute.taskDetail.path,
        builder: (_, s) => TaskDetailScreen(taskId: int.parse(s.pathParameters['id']!)),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
