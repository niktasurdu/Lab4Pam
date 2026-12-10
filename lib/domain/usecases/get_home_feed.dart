import '../../core/result.dart';
import '../entities/home_feed.dart';
import '../repositories/health_repository.dart';

/// Use case: încarcă datele ecranului Home.
class GetHomeFeed {
  const GetHomeFeed(this._repository);
  final HealthRepository _repository;

  Future<Result<HomeFeed>> call() => _repository.getHomeFeed();
}
