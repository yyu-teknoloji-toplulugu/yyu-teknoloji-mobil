import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/mock_repository.dart';
import '../../../shared/models/announcement_dto.dart';
import '../../../shared/models/blog_post_dto.dart';
import '../../../shared/models/event_dto.dart';
import '../../../shared/models/json_helpers.dart';
import '../domain/home_feed.dart';

/// Ana Akış verilerini merkezi [DioClient] veya [MockRepository] üzerinden sağlar.
class HomeRepositoryImpl implements HomeRepository {
  HomeRepositoryImpl({
    required this._dioClient,
    required this._mockRepository,
    required this._useMockApi,
  });

  final DioClient _dioClient;
  final MockRepository _mockRepository;
  final bool _useMockApi;

  @override
  Future<HomeFeed> fetchHomeFeed() async {
    if (_useMockApi) {
      final results = await Future.wait([
        _mockRepository.getEvents(),
        _mockRepository.getAnnouncements(),
        _mockRepository.getBlogPosts(),
      ]);

      return HomeFeed(
        upcomingEvents: results[0] as List<EventDto>,
        announcements: results[1] as List<AnnouncementDto>,
        featuredPosts: results[2] as List<BlogPostDto>,
      );
    }

    final responses = await Future.wait([
      _dioClient.get<dynamic>('/events', queryParameters: {'limit': 10}),
      _dioClient.get<dynamic>('/announcements', queryParameters: {'limit': 5}),
      _dioClient.get<dynamic>('/blog/posts', queryParameters: {'limit': 5}),
    ]);

    return HomeFeed(
      upcomingEvents: JsonHelpers.parseList(
        _unwrapData(responses[0].data),
        EventDto.fromJson,
      ),
      announcements: JsonHelpers.parseList(
        _unwrapData(responses[1].data),
        AnnouncementDto.fromJson,
      ),
      featuredPosts: JsonHelpers.parseList(
        _unwrapData(responses[2].data),
        BlogPostDto.fromJson,
      ),
    );
  }

  dynamic _unwrapData(dynamic body) {
    if (body is Map<String, dynamic> && body.containsKey('data')) {
      return body['data'];
    }
    return body;
  }
}

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepositoryImpl(
    dioClient: ref.watch(dioClientProvider),
    mockRepository: ref.watch(mockRepositoryProvider),
    useMockApi: ref.watch(useMockApiProvider),
  );
});
