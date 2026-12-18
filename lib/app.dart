import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/session/session_notifier.dart';
import 'core/theme/app_theme.dart';
import 'features/notifications/data/fcm_push_service.dart';

/// Uygulamanın kök widget'ı.
class YyuTeknolojiApp extends ConsumerWidget {
  const YyuTeknolojiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    ref.listen<SessionStatus>(sessionProvider, (previous, next) {
      final fcmService = ref.read(fcmPushServiceProvider);
      if (next == SessionStatus.authenticated &&
          previous != SessionStatus.authenticated) {
        fcmService.initialize(onDeepLink: router.go);
      } else if (next == SessionStatus.unauthenticated &&
          previous == SessionStatus.authenticated) {
        fcmService.deactivateOnLogout();
      }
    });

    return MaterialApp.router(
      title: 'YYÜ Teknoloji',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
