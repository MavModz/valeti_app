import 'dart:convert';
import 'package:dio/dio.dart';

class BaseService {
  Dio dio = Dio(); // Initialize Dio

  /// Method to make HTTP requests
  Future<dynamic> makeRequest({
    required String url,
    required String method,
    dynamic body,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    String? token, // Accept token as a parameter
  }) async {
    try {
      // Set default headers (you can modify it if needed)
      dio.options.headers = {
        'Authorization': token != null ? 'Bearer $token' : '',  // Use the passed token if available
        'Content-Type': 'application/json',
      };

      // Switch based on request type
      Response response;
      switch (method) {
        case 'GET':
          response = await dio.get(
            url,
            queryParameters: queryParameters,
            cancelToken: cancelToken,
          );
          break;

        case 'POST':
          response = await dio.post(
            url,
            data: json.encode(body),
            queryParameters: queryParameters,
            cancelToken: cancelToken,
          );
          break;

        case 'PUT':
          response = await dio.put(
            url,
            data: json.encode(body),
            queryParameters: queryParameters,
            cancelToken: cancelToken,
          );
          break;

        case 'PATCH':
          response = await dio.patch(
            url,
            data: json.encode(body),
            queryParameters: queryParameters,
            cancelToken: cancelToken,
          );
          break;

        case 'DELETE':
          response = await dio.delete(
            url,
            queryParameters: queryParameters,
            cancelToken: cancelToken,
          );
          break;

        default:
          throw Exception('Invalid HTTP method');
      }

      // Return the response data
      return response.data;
    } catch (e) {
      // Handle errors (you can customize error handling here)
      print('Error occurred: $e');
      return null;
    }
  }
}
