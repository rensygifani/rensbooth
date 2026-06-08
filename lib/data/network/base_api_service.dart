// lib/data/network/base_api_service.dart

abstract class BaseApiService {
  Future<dynamic> getApiResponse(String endpoint);
  Future<dynamic> postApiResponse(String url, dynamic data);
}
