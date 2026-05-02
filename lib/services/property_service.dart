import 'package:valeti_app/api/base_service.dart';
import 'package:valeti_app/api/urls.dart';

class propertyService {
  final BaseService _baseService = BaseService();

  Future<Map<String, dynamic>?> fetchProperties({
    int page = 1,
    int limit = 12,
    Map<String, dynamic>? query,
  }) async {
    final qp = <String, dynamic>{'page': page, 'limit': limit, ...?query};

    final response = await _baseService.makeRequest(
      url: ApiUrls.properties,
      method: 'GET',
      queryParameters: qp,
    );

    if (response != null && response is Map) {
      return response.cast<String, dynamic>();
    }

    print('Failed to fetch or parse properties.');
    return null;
  }

  Future<Map<String, dynamic>?> fetchFilters() async {
    final response = await _baseService.makeRequest(
      url: ApiUrls.propertyFilters,
      method: 'GET',
    );

    if (response != null && response is Map) {
      return response.cast<String, dynamic>();
    }

    print('Failed to fetch or parse property filters.');
    return null;
  }

  Future<Map<String, dynamic>?> fetchPropertyDetails(String id) async {
    final response = await _baseService.makeRequest(
      url: '${ApiUrls.properties}/$id',
      method: 'GET',
    );

    if (response != null && response is Map) {
      return response.cast<String, dynamic>();
    }

    print('Failed to fetch or parse property details.');
    return null;
  }
}
