/// Every screen's path. Navigate with the helpers in `navigation.dart`.
enum AppRoute {
  tasks('/'),
  taskDetail('/tasks/:id');

  const AppRoute(this.path);
  final String path;
}
