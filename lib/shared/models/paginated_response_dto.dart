import 'json_helpers.dart';

/// Sayfalı API yanıtlarındaki `meta` bilgisi.
class PaginationMetaDto {
  const PaginationMetaDto({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
    this.unreadCount,
  });

  final int page;
  final int limit;
  final int total;
  final int totalPages;
  final int? unreadCount;

  factory PaginationMetaDto.fromJson(Map<String, dynamic> json) {
    return PaginationMetaDto(
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 20,
      total: (json['total'] as num?)?.toInt() ?? 0,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 1,
      unreadCount: (json['unreadCount'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'page': page,
      'limit': limit,
      'total': total,
      'totalPages': totalPages,
      if (unreadCount != null) 'unreadCount': unreadCount,
    };
  }
}

/// Sayfalı API yanıt zarfı (`data` + `meta`).
class PaginatedResponseDto<T> {
  const PaginatedResponseDto({
    required this.data,
    required this.meta,
  });

  final List<T> data;
  final PaginationMetaDto meta;

  factory PaginatedResponseDto.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> itemJson) itemFromJson,
  ) {
    final metaMap = JsonHelpers.asMapNullable(json['meta']);
    final items = JsonHelpers.parseList(json['data'], itemFromJson);
    return PaginatedResponseDto<T>(
      data: items,
      meta: metaMap != null
          ? PaginationMetaDto.fromJson(metaMap)
          : PaginationMetaDto(
              page: 1,
              limit: items.length,
              total: items.length,
              totalPages: 1,
            ),
    );
  }

  Map<String, dynamic> toJson(Map<String, dynamic> Function(T item) itemToJson) {
    return {
      'data': data.map(itemToJson).toList(),
      'meta': meta.toJson(),
    };
  }
}
