import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/secure_storage_service.dart';

/// Uygulama genelindeki oturum durumu.
enum SessionStatus {
  unknown,
  authenticated,
  unauthenticated,
}

/// SecureStorage üzerindeki token varlığına göre oturum durumunu yönetir.
class SessionNotifier extends Notifier<SessionStatus> {
  @override
  SessionStatus build() {
    Future.microtask(checkSession);
    return SessionStatus.unknown;
  }

  Future<void> checkSession() async {
    final storage = ref.read(secureStorageServiceProvider);
    final hasTokens = await storage.hasTokens();
    state = hasTokens
        ? SessionStatus.authenticated
        : SessionStatus.unauthenticated;
  }

  void setAuthenticated() {
    state = SessionStatus.authenticated;
  }

  Future<void> logout() async {
    final storage = ref.read(secureStorageServiceProvider);
    await storage.clearTokens();
    state = SessionStatus.unauthenticated;
  }
}

final sessionProvider = NotifierProvider<SessionNotifier, SessionStatus>(
  SessionNotifier.new,
);

/// GoRouter'ın `sessionProvider` değişikliklerini dinlemesi için köprü.
class SessionRouterRefreshListenable extends ChangeNotifier {
  SessionRouterRefreshListenable(Ref ref) {
    ref.listen<SessionStatus>(sessionProvider, (previous, next) {
      if (previous != next) {
        notifyListeners();
      }
    });
  }
}
