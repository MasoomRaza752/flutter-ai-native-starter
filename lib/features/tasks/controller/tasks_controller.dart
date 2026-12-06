import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/http/api_exception.dart';
import '../data/tasks_repository.dart';
import '../domain/task.dart';

enum TaskFilter {
  all('All'),
  open('Open'),
  done('Done');

  const TaskFilter(this.label);
  final String label;
}

/// Hand-written immutable state (no code generation).
class TasksState {
  const TasksState({this.tasks = const [], this.filter = TaskFilter.all, this.loading = false, this.error});

  final List<Task> tasks;
  final TaskFilter filter;
  final bool loading;

  /// Set only when the list could not be loaded.
  final String? error;

  List<Task> get visible => switch (filter) {
    TaskFilter.all => tasks,
    TaskFilter.open => [for (final t in tasks) if (!t.completed) t],
    TaskFilter.done => [for (final t in tasks) if (t.completed) t],
  };

  int get doneCount => tasks.where((t) => t.completed).length;

  TasksState copyWith({List<Task>? tasks, TaskFilter? filter, bool? loading, String? error, bool clearError = false}) => TasksState(
    tasks: tasks ?? this.tasks,
    filter: filter ?? this.filter,
    loading: loading ?? this.loading,
    error: clearError ? null : (error ?? this.error),
  );
}

/// Loads tasks, filters them and toggles completion with an optimistic update
/// that rolls back if the server refuses.
class TasksController extends Notifier<TasksState> {
  @override
  TasksState build() {
    Future.microtask(load);
    return const TasksState(loading: true);
  }

  TasksRepository get _repo => ref.read(tasksRepositoryProvider);

  Future<void> load() async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      state = state.copyWith(tasks: await _repo.list(), loading: false);
    } on ApiException catch (e) {
      state = state.copyWith(loading: false, error: e.message);
    }
  }

  void setFilter(TaskFilter filter) => state = state.copyWith(filter: filter);

  /// Returns an error message to show, or `null` on success.
  Future<String?> toggle(int id) async {
    final before = state.tasks;
    final task = before.firstWhere((t) => t.id == id);
    state = state.copyWith(tasks: [for (final t in before) t.id == id ? t.copyWith(completed: !t.completed) : t]);
    try {
      await _repo.setCompleted(id, !task.completed);
      return null;
    } on ApiException catch (e) {
      state = state.copyWith(tasks: before);
      return e.message;
    }
  }
}

final tasksControllerProvider = NotifierProvider<TasksController, TasksState>(TasksController.new);

/// One task for the detail screen, always fetched fresh.
final taskProvider = FutureProvider.autoDispose.family<Task, int>((ref, id) => ref.watch(tasksRepositoryProvider).get(id));
