import '../../../shared/models/announcement_dto.dart';
import '../../../shared/models/blog_post_dto.dart';
import '../../../shared/models/event_dto.dart';

/// Ana Akış ekranında gösterilen birleşik içerik modeli.
class HomeFeed {
  const HomeFeed({
    required this.upcomingEvents,
    required this.announcements,
    required this.featuredPosts,
  });

  final List<EventDto> upcomingEvents;
  final List<AnnouncementDto> announcements;
  final List<BlogPostDto> featuredPosts;

  bool get isEmpty =>
      upcomingEvents.isEmpty &&
      announcements.isEmpty &&
      featuredPosts.isEmpty;
}

/// Ana Akış veri sözleşmesi.
abstract interface class HomeRepository {
  Future<HomeFeed> fetchHomeFeed();
}
