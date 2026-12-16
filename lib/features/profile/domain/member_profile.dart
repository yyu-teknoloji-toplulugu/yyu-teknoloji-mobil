// ============================================================================
// DOSYA: lib/features/profile/domain/member_profile.dart
// GÖREV: Issue #8 — Üye Profili, Katılım Geçmişi ve QR Güvenlik Sözleşmesi
// ============================================================================
//
// ÖĞRENME NOTU (QR Güvenlik Altın Kuralı - `.antigravityrules` Bölüm 2):
// Dijital üye kartındaki QR kodun içine ASLA sıralı `user_id` ("1", "42", "usr_1")
// veya öğrenci numarası konulamaz! Çünkü kötü niyetli biri sayıyı 43 yapıp başkasının
// yerine geçebilir (IDOR zafiyeti).
// Bunun yerine yalnızca sunucunun ürettiği, tahmin edilemez kriptografik `qr_token`
// değeri kullanılır. Aşağıdaki `QrTokenSecurity` sınıfı bu kuralı kod seviyesinde denetler.

/// Üyenin bir etkinliğe katılım durumu (Ortak Backend `event_registrations.status`).
enum AttendanceStatus {
  /// Etkinliğe kayıt oldu, henüz kapıda QR okutmadı (`REGISTERED`).
  registered,

  /// Etkinlik kapısında QR bileti okutularak katılımı onaylandı (`ATTENDED`).
  attended;

  static AttendanceStatus fromApi(String? raw) {
    return switch (raw?.trim().toUpperCase()) {
      'ATTENDED' => AttendanceStatus.attended,
      _ => AttendanceStatus.registered,
    };
  }
}

/// Profil ekranındaki "Aktif Biletlerim" ve "Geçmiş Katılımlarım" satır modeli.
class EventAttendanceItem {
  const EventAttendanceItem({
    required this.registrationId,
    required this.eventId,
    required this.eventTitle,
    required this.dateLabel,
    required this.location,
    required this.status,
  });

  final String registrationId;
  final String eventId;
  final String eventTitle;
  final String dateLabel;
  final String location;
  final AttendanceStatus status;

  bool get isAttended => status == AttendanceStatus.attended;
}

/// Üye profil bilgilerini, dijital QR kimlik anahtarını ve katılım geçmişini tutan model.
class MemberProfile {
  const MemberProfile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.department,
    required this.gradeLabel,
    required this.studentNumber,
    required this.roleLabel,
    required this.committee,
    required this.memberSince,
    required this.membershipCode,
    required this.memberQrToken,
    required this.isActive,
    required this.attendances,
  });

  final String id;
  final String fullName;
  final String email;
  final String department;
  final String gradeLabel;
  final String studentNumber;
  final String roleLabel;
  final String committee;
  final String memberSince;
  final String membershipCode;

  /// Yalnızca sunucunun ürettiği tahmin edilemez kriptografik QR doğrulama anahtarı.
  final String memberQrToken;

  final bool isActive;
  final List<EventAttendanceItem> attendances;

  /// Avatar dairesinde gösterilecek baş harfler (ör. "Ahmet Can Doğmaz" -> "AD").
  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'ÜY';
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    final first = parts.first.substring(0, 1);
    final last = parts.last.substring(0, 1);
    return '$first$last'.toUpperCase();
  }

  /// Henüz gerçekleşmemiş / aktif kayıtlı olunan etkinlikler.
  List<EventAttendanceItem> get activeRegistrations =>
      attendances.where((item) => !item.isAttended).toList(growable: false);

  /// Kapıda QR yoklaması tamamlanmış geçmiş etkinlikler.
  List<EventAttendanceItem> get attendedHistory =>
      attendances.where((item) => item.isAttended).toList(growable: false);
}

/// QR kimlik kartı için zorunlu siber güvenlik kontrolleri.
abstract final class QrTokenSecurity {
  // Yalnızca rakamlardan oluşan sıralı ID'leri ("1", "1042" vb.) yakalar.
  static final RegExp _sequentialNumericId = RegExp(r'^\d+$');

  // Basit tahmin edilebilir önek+rakam ID'leri ("user_1", "usr_42", "id-5") yakalar.
  static final RegExp _predictablePrefixedId = RegExp(
    r'^(user|usr|member|id|event|evt)[_-]?\d+$',
    caseSensitive: false,
  );

  // İzin verilen güvenli token karakter kümesi (kontrol karakteri / script içeremez).
  static final RegExp _safeTokenChars = RegExp(r'^[A-Za-z0-9._:-]+$');

  /// Verilen değerin QR içinde güvenle gösterilebilecek kriptografik bir token
  /// olup olmadığını doğrular.
  static bool isValidCryptographicToken(String? token) {
    final value = token?.trim() ?? '';
    // Kriptografik token en az 24 karakter uzunluğunda olmalı ve maksimum QR kapasitesini aşmamalı.
    if (value.length < 24 || value.length > 120) return false;
    if (_sequentialNumericId.hasMatch(value)) return false;
    if (_predictablePrefixedId.hasMatch(value)) return false;
    if (!_safeTokenChars.hasMatch(value)) return false;
    return true;
  }

  /// Ekranda ham kriptografik token'ın tamamını açık yazmak yerine
  /// son 4 karakterli maskelenmiş doğrulama kodu üretir (ör. `YYU-••••-9F4C`).
  static String formatMaskedCode(String token) {
    final clean = token.trim();
    if (clean.length < 4) return 'YYU-••••';
    final suffix = clean.substring(clean.length - 4).toUpperCase();
    return 'YYU-••••-$suffix';
  }
}

/// Kullanıcıya gösterilebilecek güvenli profil hatası.
class ProfileException implements Exception {
  const ProfileException(this.message, {this.isUnauthorized = false});

  final String message;

  /// `401 Unauthorized` durumunda `true` olur; kullanıcı giriş ekranına yönlendirilir.
  final bool isUnauthorized;

  @override
  String toString() => message;
}

/// Profil verisini okuma ve güvenli çıkış sözleşmesi.
abstract interface class ProfileRepository {
  Future<MemberProfile> fetchMemberProfile();
  Future<void> clearSessionTokens();
}
