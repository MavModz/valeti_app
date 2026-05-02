import 'package:flutter/material.dart';
import 'package:valeti_app/models/property_model.dart';
import 'package:valeti_app/services/property_service.dart';

class PropertyController with ChangeNotifier {
  final propertyService _service = propertyService();

  List<PropertyModel> _properties = [];
  List<PropertyModel> get properties => _properties;

  List<String> _propertyForOptions = [];
  List<String> get propertyForOptions => _propertyForOptions;

  List<String> _categoryOptions = [];
  List<String> get categoryOptions => _categoryOptions;

  List<String> _bedroomOptions = [];
  List<String> get bedroomOptions => _bedroomOptions;

  List<String> _bathroomOptions = [];
  List<String> get bathroomOptions => _bathroomOptions;

  List<String> _areaOptions = [];
  List<String> get areaOptions => _areaOptions;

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

  Future<void> loadFilters() async {
    final response = await _service.fetchFilters();
    if (response == null) return;

    final data = (response['data'] as Map?)?.cast<String, dynamic>() ?? {};
    final propertyFor = (data['propertyFor'] as List?) ?? [];
    _propertyForOptions = propertyFor.map((e) => e.toString()).toList();

    final categories = (data['category'] as List?) ?? [];
    _categoryOptions = categories.map((e) => e.toString()).toList();

    final bedrooms = (data['bedroom'] as List?) ?? [];
    _bedroomOptions = bedrooms.map((e) => e.toString()).toList();

    final bathrooms = (data['bathroom'] as List?) ?? [];
    _bathroomOptions = bathrooms.map((e) => e.toString()).toList();

    final areas = (data['area'] as List?) ?? [];
    _areaOptions = areas.map((e) => e.toString()).toList();

    notifyListeners();
  }

  Future<void> loadProperties() async {
    _isLoading = true;
    _currentPage = 1;
    _hasMoreData = true;
    notifyListeners();

    final response = await _service.fetchProperties(page: _currentPage);

    if (response != null) {
      final data = (response['data'] as Map?)?.cast<String, dynamic>() ?? {};
      final List<dynamic> propertyList = (data['properties'] as List?) ?? [];
      _properties =
          propertyList.map((json) => PropertyModel.fromJson(json)).toList();

      // Prefer backend timestamps when sorting (newest first)
      _properties.sort((a, b) {
        final ad = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bd = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bd.compareTo(ad);
      });

      final pagination =
          (data['pagination'] as Map?)?.cast<String, dynamic>() ?? {};
      _totalPages = (pagination['totalPages'] as num?)?.toInt() ?? 1;
      _totalProperties = (pagination['totalItems'] as num?)?.toInt() ?? 0;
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
      final data = (response['data'] as Map?)?.cast<String, dynamic>() ?? {};
      final List<dynamic> propertyList = (data['properties'] as List?) ?? [];
      final newProperties = propertyList
          .map((json) => PropertyModel.fromJson(json))
          .toList();

      _properties.addAll(newProperties);

      _properties.sort((a, b) {
        final ad = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bd = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bd.compareTo(ad);
      });

      final pagination =
          (data['pagination'] as Map?)?.cast<String, dynamic>() ?? {};
      _totalPages = (pagination['totalPages'] as num?)?.toInt() ?? _totalPages;
      _totalProperties =
          (pagination['totalItems'] as num?)?.toInt() ?? _totalProperties;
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
