// lib/data/network/base_api_service.dart
abstract class BaseApiService {
  Future<dynamic> getResponse(String url);
  Future<dynamic> postResponse(String url, dynamic data);
  Future<dynamic> putResponse(String url, dynamic data);
  Future<dynamic> deleteResponse(String url);
}
