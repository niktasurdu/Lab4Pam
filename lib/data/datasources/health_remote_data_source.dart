import '../../core/network/api_client.dart';
import '../../core/network/api_config.dart';
import '../models/appointment_details_model.dart';
import '../models/feed_response_model.dart';

/// Sursa de date de la distanță: vorbește cu serviciul Web REST.
abstract interface class HealthRemoteDataSource {
  Future<FeedResponseModel> fetchFeed();

  Future<AppointmentDetailsModel> fetchDetails(String doctorId);
}

class HealthRemoteDataSourceImpl implements HealthRemoteDataSource {
  const HealthRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  /// GET {baseUrl}/feed
  @override
  Future<FeedResponseModel> fetchFeed() async {
    final json = await _client.getJson(ApiConfig.feed);
    return FeedResponseModel.fromJson(json);
  }

  /// GET {baseUrl}/feed/details?id={doctorId}
  @override
  Future<AppointmentDetailsModel> fetchDetails(String doctorId) async {
    final json =
        await _client.getJson(ApiConfig.feedDetails, query: {'id': doctorId});
    return AppointmentDetailsModel.fromJson(json);
  }
}
