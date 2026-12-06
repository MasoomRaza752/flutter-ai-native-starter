import 'package:ai_native_starter/features/tasks/controller/tasks_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  final list = [taskJson(1), taskJson(2, completed: true), taskJson(3)];

  test('loads tasks and filters them', () async {
    final c = containerWith(fakeApi({'GET /todos': (200, list)}));
    addTearDown(c.dispose);
    c.read(tasksControllerProvider);
    await settle();
    await settle();

    final s = c.read(tasksControllerProvider);
    expect(s.loading, isFalse);
    expect(s.tasks, hasLength(3));
    expect(s.doneCount, 1);

    c.read(tasksControllerProvider.notifier).setFilter(TaskFilter.open);
    expect(c.read(tasksControllerProvider).visible.map((t) => t.id), [1, 3]);
  });

  test('a load error is kept for the screen to show', () async {
    final c = containerWith(fakeApi({'GET /todos': (500, {'message': 'Server is down.'})}));
    addTearDown(c.dispose);
    c.read(tasksControllerProvider);
    await settle();
    await settle();

    expect(c.read(tasksControllerProvider).error, 'Server is down.');
  });

  test('toggle updates at once and stays when the server agrees', () async {
    final c = containerWith(fakeApi({
      'GET /todos': (200, list),
      'PATCH /todos/1': (200, taskJson(1, completed: true)),
    }));
    addTearDown(c.dispose);
    c.read(tasksControllerProvider);
    await settle();
    await settle();

    final error = await c.read(tasksControllerProvider.notifier).toggle(1);
    expect(error, isNull);
    expect(c.read(tasksControllerProvider).tasks.first.completed, isTrue);
  });

  test('toggle rolls back when the server refuses', () async {
    final c = containerWith(fakeApi({
      'GET /todos': (200, list),
      'PATCH /todos/1': (422, {'message': 'Task is locked.'}),
    }));
    addTearDown(c.dispose);
    c.read(tasksControllerProvider);
    await settle();
    await settle();

    final error = await c.read(tasksControllerProvider.notifier).toggle(1);
    expect(error, 'Task is locked.');
    expect(c.read(tasksControllerProvider).tasks.first.completed, isFalse);
  });
}
