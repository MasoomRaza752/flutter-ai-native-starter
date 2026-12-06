import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Typed navigation. Screens call these instead of building paths by hand.
extension AppNavigation on BuildContext {
  Future<void> openTask(int id) => push('/tasks/$id');
}
