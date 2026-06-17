// feature: home | layer: data

import '../../../core/utils/result.dart';
import '../domain/home_models.dart';
import 'home_mock_data.dart';

/// Home data access — providers must never call Dio directly.
class HomeRepository {
  Future<Result<HomeData>> fetchHomeData() async {
    try {
      // Simulate network latency for skeleton demo.
      await Future<void>.delayed(const Duration(milliseconds: 600));
      return Success(HomeMockData.data);
    } catch (e) {
      return Failure('Failed to load home', exception: Exception('$e'));
    }
  }
}
