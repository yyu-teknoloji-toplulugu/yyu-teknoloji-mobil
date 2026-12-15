// ============================================================================
// DOSYA: lib/features/profile/data/profile_repository_impl.dart
// GÖREV: Issue #8 — Sözleşme Öncelikli (Mock + Merkezi DioClient) Profil Verisi
// ============================================================================
//
// ÖĞRENME NOTU:
// 1. `ENABLE_MOCK_API=true` iken `MockProfileRepository` çalışır.
// 2. `ENABLE_MOCK_API=false` iken `RemoteProfileRepository` merkezi `DioClient`
//    üzerinden `/auth/me` ve `/me/registrations` uç noktalarını okur.
// 3. `.antigravityrules` Bölüm 2 gereği:
//    - `401 Unauthorized` alınırsa şifreli kasadaki token'lar temizlenir.
//    - Çıkış yapıldığında cihazın FCM push token'ı sunucudan pasifleştirilir.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/config/env_config.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/network/dio_client.dart';
import '../domain/member_profile.dart';

/// Şifreli kasadaki oturum token'larını temizleyen yardımcı sınıf.
class SecureProfileSessionCleaner {
  SecureProfileSessionCleaner({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(),
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock,
            ),
          );

  final FlutterSecureStorage _storage;

  static const String _accessTokenKey = 'yyu_access_token';
  static const String _refreshTokenKey = 'yyu_refresh_token';

  Future<void> clearTokens() async {
    await Future.wait([
      _storage.delete(key: _accessTokenKey),
      _storage.delete(key: _refreshTokenKey),
    ]);
  }
}

/// Geliştirme ve test ortamı için Swagger sözleşmesine uyumlu Mock profil deposu.
class MockProfileRepository implements ProfileRepository {
  MockProfileRepository({
    SecureProfileSessionCleaner? sessionCleaner,
    this.simulatedDelay = Duration.zero,
  }) : _sessionCleaner = sessionCleaner ?? SecureProfileSessionCleaner();

  final SecureProfileSessionCleaner _sessionCleaner;
  final Duration simulatedDelay;

  @override
  Future<MemberProfile> fetchMemberProfile() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    return const MemberProfile(
      id: 'usr_mock_1',
      fullName: 'Ahmet Can Doğmaz',
      email: 'ahmetcan@yyu.edu.tr',
      department: 'Bilgisayar Mühendisliği',
      gradeLabel: '1. Sınıf',
      studentNumber: '20261042',
      roleLabel: 'Aktif Üye',
      committee: 'Yazılım & Mobil Geliştirme Komitesi',
      memberSince: 'Üyelik: 2026',
      membershipCode: 'YYU-TEK-2026-042',
      // Sunucu tarafından üretilmiş kriptografik üye kimlik token'ı (sıralı ID değildir).
      memberQrToken: 'YYU-MBR:7f9c2e4a8b1d6f30e5a9c4b2d8e17a63f0c59b4e2d1a8f9c',
      isActive: true,
      attendances: [
        EventAttendanceItem(
          registrationId: 'reg_mock_1',
          eventId: '550e8400-e29b-41d4-a716-446655440000',
          eventTitle: 'Flutter ile Mobil Uygulama Geliştirme',
          dateLabel: '18 Mayıs 2026 • 14:00',
          location: 'Mühendislik Fakültesi B101',
          status: AttendanceStatus.registered,
        ),
        EventAttendanceItem(
          registrationId: 'reg_mock_2',
          eventId: '660e8400-e29b-41d4-a716-446655440001',
          eventTitle: 'Siber Güvenlik ve Güvenli Kodlama 101',
          dateLabel: '04 Nisan 2026 • 13:30',
          location: 'Cengiz Andiç Kültür Merkezi',
          status: AttendanceStatus.attended,
        ),
        EventAttendanceItem(
          registrationId: 'reg_mock_3',
          eventId: '770e8400-e29b-41d4-a716-446655440002',
          eventTitle: 'Git, GitHub ve Ekip İçi PR Akışı Atölyesi',
          dateLabel: '21 Mart 2026 • 15:00',
          location: 'Teknokent Seminer Salonu',
          status: AttendanceStatus.attended,
        ),
      ],
    );
  }

  @override
  Future<void> clearSessionTokens() => _sessionCleaner.clearTokens();
}

/// Ortak NestJS Backend API (`GET /auth/me` ve `GET /me/registrations`) ile konuşan gerçek depo.
class RemoteProfileRepository implements ProfileRepository {
  RemoteProfileRepository(
    this._dioClient, {
    SecureProfileSessionCleaner? sessionCleaner,
  }) : _sessionCleaner = sessionCleaner ?? SecureProfileSessionCleaner();

  final DioClient _dioClient;
  final SecureProfileSessionCleaner _sessionCleaner;

  @override
  Future<MemberProfile> fetchMemberProfile() async {
    try {
      final responses = await Future.wait([
        _dioClient.get<Map<String, dynamic>>('/auth/me'),
        _dioClient.get<Map<String, dynamic>>('/me/registrations'),
      ]);

      final userEnvelope = responses[0].data;
      final userData = userEnvelope?['data'] is Map<String, dynamic>
          ? userEnvelope!['data'] as Map<String, dynamic>
          : (userEnvelope ?? const <String, dynamic>{});

      final regEnvelope = responses[1].data;
      final regList = regEnvelope?['data'] is List
          ? regEnvelope!['data'] as List<dynamic>
          : const <dynamic>[];

      final attendances = regList
          .whereType<Map<String, dynamic>>()
          .map(_parseAttendanceItem)
          .toList(growable: false);

      final roleRaw = (userData['role'] as String?) ?? 'MEMBER';
      final createdAt = (userData['createdAt'] as String?) ?? '2026';
      final year = createdAt.length >= 4 ? createdAt.substring(0, 4) : '2026';

      return MemberProfile(
        id: (userData['id'] as String?) ?? '',
        fullName: (userData['fullName'] as String?) ?? 'Topluluk Üyesi',
        email: (userData['email'] as String?) ?? '',
        department:
            (userData['department'] as String?) ??
            'Van Yüzüncü Yıl Üniversitesi',
        gradeLabel: (userData['gradeLabel'] as String?) ?? 'Öğrenci Üye',
        studentNumber: (userData['studentNumber'] as String?) ?? '—',
        roleLabel: _mapRoleLabel(roleRaw),
        committee:
            (userData['committeeName'] as String?) ?? 'YYÜ Teknoloji Topluluğu',
        memberSince: 'Üyelik: $year',
        membershipCode:
            (userData['membershipCode'] as String?) ?? 'YYU-TEK-$year',
        // Yalnızca sunucunun döndürdüğü kriptografik `memberQrToken` / `qrToken` okunur;
        // `id` veya `studentNumber` ASLA fallback olarak QR içine konulmaz!
        memberQrToken:
            (userData['memberQrToken'] as String?) ??
            (userData['qrToken'] as String?) ??
            '',
        isActive: (userData['isActive'] as bool?) ?? true,
        attendances: attendances,
      );
    } on UnauthorizedException catch (e) {
      // `.antigravityrules` Bölüm 2: 401 durumunda SecureStorage temizlenmelidir.
      await _sessionCleaner.clearTokens();
      throw ProfileException(e.message, isUnauthorized: true);
    } on AppException catch (e) {
      throw ProfileException(e.message);
    } catch (_) {
      throw const ProfileException(
        'Profil bilgileri yüklenemedi. Lütfen tekrar deneyin.',
      );
    }
  }

  @override
  Future<void> clearSessionTokens() async {
    try {
      // `.antigravityrules` Bölüm 2: Çıkışta cihaz FCM push token'ı pasifleştirilir.
      await _dioClient.delete<void>('/me/device-tokens');
    } catch (_) {
      // Ağ hatası olsa dahi cihazdaki yerel JWT token'ları mutlaka silinir.
    }
    await _sessionCleaner.clearTokens();
  }

  EventAttendanceItem _parseAttendanceItem(Map<String, dynamic> json) {
    final eventMap = json['event'] is Map<String, dynamic>
        ? json['event'] as Map<String, dynamic>
        : const <String, dynamic>{};

    return EventAttendanceItem(
      registrationId: (json['id'] as String?) ?? '',
      eventId: (eventMap['id'] as String?) ?? '',
      eventTitle: (eventMap['title'] as String?) ?? 'Topluluk Etkinliği',
      dateLabel: _formatIsoDate(
        (eventMap['startsAt'] as String?) ?? (json['createdAt'] as String?),
      ),
      location: (eventMap['location'] as String?) ?? 'YYÜ Kampüs',
      status: AttendanceStatus.fromApi(json['status'] as String?),
    );
  }

  String _mapRoleLabel(String role) {
    return switch (role.toUpperCase()) {
      'SUPER_ADMIN' || 'BOARD_MEMBER' => 'Yönetim Kurulu',
      'COMMITTEE_LEAD' => 'Komite Lideri',
      'EDITOR' => 'İçerik Editörü',
      _ => 'Aktif Üye',
    };
  }

  String _formatIsoDate(String? iso) {
    if (iso == null || iso.length < 10) return 'Tarih güncellenecek';
    return iso.substring(0, 10);
  }
}

/// Ortam ayarına göre Mock veya Gerçek depoyu sağlayan Riverpod provider'ı.
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final env = ref.watch(envConfigProvider);
  if (env.enableMockApi) {
    return MockProfileRepository();
  }
  return RemoteProfileRepository(ref.watch(dioClientProvider));
});
