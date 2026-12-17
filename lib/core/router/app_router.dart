import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/blog/presentation/screens/blog_detail_screen.dart';
import '../../features/blog/presentation/screens/blog_screen.dart';
import '../../features/profile/presentation/screens/member_qr_card_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../shared/widgets/app_scaffold.dart';
import '../session/session_notifier.dart';
import 'route_names.dart';

/// Placeholder ekranlar için hafif iskelet widget'ı.
/// Gerçek modül ekranları ilgili ekip üyeleri tarafından geliştirilecektir.
class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen({
    required this.title,
    this.showNotificationsAction = false,
  });

  final String title;
  final bool showNotificationsAction;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (showNotificationsAction)
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              tooltip: 'Bildirimler',
              onPressed: () => context.push(RouteNames.notifications),
            ),
        ],
      ),
      body: Center(
        child: Text(title, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshListenable = SessionRouterRefreshListenable(ref);
  ref.onDispose(refreshListenable.dispose);

  return GoRouter(
    initialLocation: RouteNames.splash,
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final sessionStatus = ref.read(sessionProvider);
      final location = state.matchedLocation;
      final isPublicRoute =
          location == RouteNames.login || location == RouteNames.register;

      if (sessionStatus == SessionStatus.unknown) {
        return location == RouteNames.splash ? null : RouteNames.splash;
      }

      if (sessionStatus == SessionStatus.unauthenticated) {
        return isPublicRoute ? null : RouteNames.login;
      }

      if (sessionStatus == SessionStatus.authenticated &&
          (location == RouteNames.splash || isPublicRoute)) {
        return RouteNames.home;
      }

      return null;
    },
    routes: [
      // Auth rotaları
      GoRoute(
        path: RouteNames.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: OnboardingScreen.routePath,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: RouteNames.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RouteNames.register,
        builder: (context, state) => const RegisterScreen(),
      ),

      // Bildirimler (ayrı route)
      GoRoute(
        path: RouteNames.notifications,
        builder: (context, state) =>
            const _PlaceholderScreen(title: 'Bildirimler'),
      ),

      // Tam ekran Dijital QR Üye Kimlik Kartı (alt navigasyon gizlenir)
      GoRoute(
        path: ProfileScreen.qrCardRoutePath,
        builder: (context, state) => const MemberQrCardScreen(),
      ),

      // Blog / Makale Detay (alt navigasyon gizlenir)
      GoRoute(
        path: '${RouteNames.blog}/:slug',
        builder: (context, state) => BlogDetailScreen(
          slug: state.pathParameters['slug']!,
        ),
      ),

      // 4 sekmeli Bottom Navigation ShellRoute
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.home,
                builder: (context, state) => const _PlaceholderScreen(
                  title: 'Ana Akış',
                  showNotificationsAction: true,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.events,
                builder: (context, state) =>
                    const _PlaceholderScreen(title: 'Etkinlikler'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.blog,
                builder: (context, state) => const BlogScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
