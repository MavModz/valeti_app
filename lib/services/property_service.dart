import 'package:valeti_app/api/base_service.dart';
import 'package:valeti_app/api/urls.dart';
import 'package:valeti_app/models/property_model.dart';

class propertyService {
  final BaseService _baseService = BaseService();

  Future<Map<String, dynamic>?> fetchProperties({
    int page = 1,
    int perPage = 12,
  }) async {
    final response = await _baseService.makeRequest(
      url: '${ApiUrls.properties}?page=$page&per_page=$perPage',
      method: 'GET',
    );
    if (response != null && response is Map<String, dynamic>) {
      return response;
    }

    print('Failed to fetch or parse properties.');
    return null;
  }
}
