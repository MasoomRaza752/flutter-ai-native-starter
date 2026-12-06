import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../branding/theme/app_theme.dart';
import '../config/app_config.dart';
import '../config/router/app_router.dart';

class StarterApp extends ConsumerWidget {
  const StarterApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: AppConfig.appName,
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    routerConfig: ref.watch(appRouterProvider),
  );
}
