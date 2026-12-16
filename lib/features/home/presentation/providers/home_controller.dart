// ============================================================================
// DOSYA: lib/features/home/presentation/providers/home_controller.dart
// GÖREV: Issue #9 — Ana Akış Riverpod Durum Yönetimi
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/home_repository.dart';

class HomeController extends AsyncNotifier<HomeFeedData> {
  @override
  Future<HomeFeedData> build() {
    return ref.watch(homeRepositoryProvider).fetchHomeFeed();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(homeRepositoryProvider).fetchHomeFeed(),
    );
  }
}

final homeControllerProvider =
    AsyncNotifierProvider<HomeController, HomeFeedData>(HomeController.new);
