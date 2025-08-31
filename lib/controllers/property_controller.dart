import 'package:flutter/material.dart';
import 'package:valeti_app/models/property_model.dart';
import 'package:valeti_app/services/property_service.dart';

class PropertyController with ChangeNotifier {
  final propertyService _service = propertyService();

  List<PropertyModel> _properties = [];
  List<PropertyModel> get properties => _properties;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  bool _hasMoreData = true;
  bool get hasMoreData => _hasMoreData;

  int _currentPage = 1;
  int get currentPage => _currentPage;

  int _totalPages = 1;
  int get totalPages => _totalPages;

  int _totalProperties = 0;
  int get totalProperties => _totalProperties;

  Future<void> loadProperties() async {
    _isLoading = true;
    _currentPage = 1;
    _hasMoreData = true;
    notifyListeners();

    final response = await _service.fetchProperties(page: _currentPage);

    if (response != null) {
      final List<dynamic> propertyList = response['properties'] ?? [];
      _properties = propertyList
          .map((json) => PropertyModel.fromJson(json))
          .toList();
      // Sort properties by ID in descending order (newest first)
      _properties.sort((a, b) => b.id.compareTo(a.id));
      _totalPages = response['total_pages'] ?? 1;
      _totalProperties = response['total_properties'] ?? 0;
      _hasMoreData = _currentPage < _totalPages;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadMoreProperties() async {
    if (_isLoadingMore || !_hasMoreData) return;

    _isLoadingMore = true;
    notifyListeners();

    final nextPage = _currentPage + 1;
    final response = await _service.fetchProperties(page: nextPage);

    if (response != null) {
      final List<dynamic> propertyList = response['properties'] ?? [];
      final newProperties = propertyList
          .map((json) => PropertyModel.fromJson(json))
          .toList();

      _properties.addAll(newProperties);
      // Sort all properties by ID in descending order (newest first)
      _properties.sort((a, b) => b.id.compareTo(a.id));
      _currentPage = nextPage;
      _hasMoreData = _currentPage < _totalPages;
    }

    _isLoadingMore = false;
    notifyListeners();
  }

  void resetPagination() {
    _currentPage = 1;
    _hasMoreData = true;
    _properties.clear();
    notifyListeners();
  }
}
