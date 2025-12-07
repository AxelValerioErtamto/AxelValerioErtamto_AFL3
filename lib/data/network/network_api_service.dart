import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:depd_mvvm_2025/data/app_exception.dart';
import 'package:depd_mvvm_2025/data/network/base_api_service.dart';
import 'package:depd_mvvm_2025/shared/shared.dart';

class NetworkApiServices implements BaseApiServices {
  @override
  Future<dynamic> getApiResponse(String endpoint) async {
    try {
      // 1. SPLIT PATH AND QUERY (The fix your friend used)
      String path = Const.subUrl + endpoint;
      Map<String, dynamic>? queryParams;

      if (endpoint.contains('?')) {
        final parts = endpoint.split('?');
        path = Const.subUrl + parts[0]; 
        queryParams = Uri.splitQueryString(parts[1]);
      }

      final uri = Uri.https(Const.baseUrl, path, queryParams);
      // ----------------------------------------------------

      _logRequest('GET', uri, Const.apiKey);

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'key': Const.apiKey,
        },
      );

      return _returnResponse(response);
    } on SocketException {
      throw NoInternetException('No internet connection');
    } on TimeoutException {
      throw FetchDataException('Network request timeout!');
    } catch (e) {
      throw FetchDataException('Unexpected error: $e');
    }
  }

  @override
  Future<dynamic> postApiResponse(String endpoint, dynamic data) async {
    try {
      final uri = Uri.https(Const.baseUrl, Const.subUrl + endpoint);

      _logRequest('POST', uri, Const.apiKey, data);

      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'key': Const.apiKey,
        },
        body: data,
      );

      return _returnResponse(response);
    } on SocketException {
      throw NoInternetException('No internet connection');
    } on TimeoutException {
      throw FetchDataException('Network request timeout!');
    } catch (e) {
      throw FetchDataException('Unexpected error: $e');
    }
  }

  void _logRequest(String method, Uri uri, String apiKey, [dynamic data]) {
    print("== $method REQUEST ==");
    print("URL: $uri");
    if (data != null) print("Body: $data");
  }

  dynamic _returnResponse(http.Response response) {
    print("Status: ${response.statusCode}");
    
    switch (response.statusCode) {
      case 200:
        try {
          return jsonDecode(response.body);
        } catch (_) {
          throw FetchDataException('Invalid JSON');
        }
      case 400:
        throw BadRequestException(response.body);
      case 404:
        throw NotFoundException('Not Found: ${response.body}');
      case 500:
        throw ServerErrorException('Server error: ${response.body}');
      default:
        throw FetchDataException('Error: ${response.statusCode}');
    }
  }
}