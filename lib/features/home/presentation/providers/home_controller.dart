import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/home_repository_impl.dart';
import '../../domain/home_feed.dart';

/// Ana Akış verisini yöneten Riverpod provider'ı.
final homeFeedProvider = FutureProvider<HomeFeed>((ref) {
  return ref.watch(homeRepositoryProvider).fetchHomeFeed();
});
