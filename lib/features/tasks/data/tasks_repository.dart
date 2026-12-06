import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/http/api_client.dart';
import '../../../core/http/api_providers.dart';
import '../../../core/json/json_read.dart';
import '../domain/task.dart';

/// The only place that knows the tasks endpoints.
class TasksRepository {
  TasksRepository(this._api);

  final ApiClient _api;

  Future<List<Task>> list({int limit = 20}) async => readList(await _api.get('/todos', query: {'_limit': '$limit'}), Task.fromJson);

  Future<Task> get(int id) async => Task.fromJson(asJsonMap(await _api.get('/todos/$id')));

  Future<Task> setCompleted(int id, bool completed) async =>
      Task.fromJson(asJsonMap(await _api.patch('/todos/$id', body: {'completed': completed})));
}

final tasksRepositoryProvider = Provider<TasksRepository>((ref) => TasksRepository(ref.watch(apiClientProvider)));
