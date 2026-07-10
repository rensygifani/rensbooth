// lib/data/network/network_api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:rensbooth/data/app_exception.dart';
import 'base_api_service.dart';

class NetworkApiService extends BaseApiService {
  @override
  Future<dynamic> getResponse(String url) async {
    try {
      final response = await http.get(Uri.parse(url));
      return _processResponse(response);
    } catch (e) {
      throw FetchDataException(e.toString());
    }
  }

  @override
  Future<dynamic> postResponse(String url, dynamic data) async {
    try {
      final response = await http.post(Uri.parse(url),
          body: jsonEncode(data),
          headers: {'Content-Type': 'application/json'});
      return _processResponse(response);
    } catch (e) {
      throw BadRequestException(e.toString());
    }
  }

  @override
  Future<dynamic> putResponse(String url, dynamic data) async {
    try {
      final response = await http.put(Uri.parse(url),
          body: jsonEncode(data),
          headers: {'Content-Type': 'application/json'});
      return _processResponse(response);
    } catch (e) {
      throw BadRequestException(e.toString());
    }
  }

  @override
  Future<dynamic> deleteResponse(String url) async {
    try {
      final response = await http.delete(Uri.parse(url));
      return _processResponse(response);
    } catch (e) {
      throw BadRequestException(e.toString());
    }
  }

  dynamic _processResponse(http.Response response) {
    switch (response.statusCode) {
      case 200:
      case 201:
        return jsonDecode(response.body);
      case 400:
        throw BadRequestException(response.body);
      case 401:
        throw UnauthorisedException(response.body);
      default:
        throw FetchDataException('Error: ${response.statusCode}');
    }
  }
}
