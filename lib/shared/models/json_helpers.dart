/// DTO serileştirme/deserileştirme için ortak JSON yardımcı fonksiyonları.
abstract final class JsonHelpers {
  /// Zorunlu String alanı okur.
  /// Alan eksik, null veya String dışında bir tipteyse açıklayıcı [FormatException] fırlatır.
  static String parseRequiredString(
    Map<String, dynamic> json,
    String key, {
    String? context,
  }) {
    final value = json[key];
    if (value is String) {
      return value;
    }
    final prefix = context != null ? '$context: ' : '';
    throw FormatException('$prefix"$key" alanı zorunludur ve String olmalıdır.');
  }

  /// Zorunlu bool alanı okur. Eksik veya bool değilse [FormatException] fırlatır.
  static bool parseRequiredBool(
    Map<String, dynamic> json,
    String key, {
    String? context,
  }) {
    final value = json[key];
    if (value is bool) return value;
    final prefix = context != null ? '$context: ' : '';
    throw FormatException('$prefix"$key" alanı zorunludur ve bool olmalıdır.');
  }

  /// ISO-8601 string veya null değeri güvenli şekilde [DateTime?]'a çevirir.
  static DateTime? parseDateTimeNullable(Object? value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  /// Zorunlu tarih alanını [DateTime]'a çevirir; geçersizse [FormatException] fırlatır.
  static DateTime parseDateTime(Object? value, {String fieldName = 'date'}) {
    final parsed = parseDateTimeNullable(value);
    if (parsed == null) {
      throw FormatException('Geçersiz veya eksik tarih alanı: $fieldName');
    }
    return parsed;
  }

  /// Dinamik JSON nesnesini güvenli şekilde [Map<String, dynamic>?]'a çevirir.
  static Map<String, dynamic>? asMapNullable(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), v));
    }
    return null;
  }

  /// Dinamik JSON listesini [List<T>]'ye dönüştürür; null veya geçersizse boş liste döner.
  static List<T> parseList<T>(
    Object? value,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    if (value is! List) return <T>[];
    return value
        .map(asMapNullable)
        .whereType<Map<String, dynamic>>()
        .map(fromJson)
        .toList();
  }
}
