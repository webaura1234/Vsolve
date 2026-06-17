// feature: home | layer: presentation

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/utils/result.dart';
import '../../data/home_repository.dart';
import '../../domain/home_models.dart';

part 'home_provider.g.dart';

@Riverpod(keepAlive: true)
HomeRepository homeRepository(HomeRepositoryRef ref) {
  return HomeRepository();
}

@riverpod
class Home extends _$Home {
  @override
  Future<HomeData> build() async {
    final result = await ref.read(homeRepositoryProvider).fetchHomeData();
    return switch (result) {
      Success(:final data) => data,
      Failure(:final message) => throw Exception(message),
    };
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final result = await ref.read(homeRepositoryProvider).fetchHomeData();
      return switch (result) {
        Success(:final data) => data,
        Failure(:final message) => throw Exception(message),
      };
    });
  }
}
