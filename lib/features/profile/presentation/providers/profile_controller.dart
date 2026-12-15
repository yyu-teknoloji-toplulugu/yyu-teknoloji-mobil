// ============================================================================
// DOSYA: lib/features/profile/presentation/providers/profile_controller.dart
// GÖREV: Issue #8 — Profil Ekranı Riverpod Durum Yönetimi
// ============================================================================
//
// ÖĞRENME NOTU (`AsyncNotifier` Nedir?):
// Sunucudan veri çekerken 3 durum vardır:
//   1. `AsyncLoading` -> Veri henüz yükleniyor (LoadingView gösteririz).
//   2. `AsyncError`   -> Hata oluştu (ErrorView ve "Tekrar Dene" butonu gösteririz).
//   3. `AsyncData`    -> Veri başarıyla geldi (Profil ve QR kartı çizeriz).
// Riverpod'daki `AsyncNotifier` bu 3 durumu otomatik olarak yönetir!

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/profile_repository_impl.dart';
import '../../domain/member_profile.dart';

class ProfileController extends AsyncNotifier<MemberProfile> {
  @override
  Future<MemberProfile> build() {
    return ref.watch(profileRepositoryProvider).fetchMemberProfile();
  }

  /// Kullanıcı aşağı çekip yenilediğinde veya "Tekrar Dene" butonuna bastığında çalışır.
  Future<void> refreshProfile() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(profileRepositoryProvider).fetchMemberProfile(),
    );
  }

  /// Şifreli kasadaki (`flutter_secure_storage`) JWT oturum anahtarlarını temizler.
  Future<void> logout() async {
    await ref.read(profileRepositoryProvider).clearSessionTokens();
  }
}

final profileControllerProvider =
    AsyncNotifierProvider<ProfileController, MemberProfile>(
      ProfileController.new,
    );
