class PropertyModel {
  final String id;
  final String? rawId;
  final String title;
  final String permalink;
  final String excerpt;
  final String description;
  final String price;
  final String location;
  final String image;
  /// All property photos from API `images` (primary first). May be empty if only `image` is set.
  final List<String> galleryImages;
  final String bedrooms;
  final String bathrooms;
  final double? area;
  final String? areaUnit;
  final String depth;
  final String garages;
  final bool featured;
  final String category;
  final String propertyFor;
  final List<String> propertyType;
  final List<String> propertyLabel;
  final Map<String, dynamic>? specifications;
  final List<dynamic>? roomDimensions;
  final List<FloorPlanModel> floorPlans;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  PropertyModel({
    required this.id,
    this.rawId,
    required this.title,
    required this.permalink,
    required this.excerpt,
    required this.description,
    required this.price,
    required this.location,
    required this.image,
    this.galleryImages = const [],
    required this.bedrooms,
    required this.bathrooms,
    this.area,
    this.areaUnit,
    required this.depth,
    required this.garages,
    required this.featured,
    required this.category,
    required this.propertyFor,
    required this.propertyType,
    required this.propertyLabel,
    this.specifications,
    this.roomDimensions,
    this.floorPlans = const [],
    this.createdAt,
    this.updatedAt,
  });

  factory PropertyModel.fromJson(Map<String, dynamic> json) {
    final features = (json['features'] as Map?)?.cast<String, dynamic>() ?? const {};
    final locationMap =
        (json['location'] as Map?)?.cast<String, dynamic>() ?? const {};
    final images = (json['images'] as List?)?.cast<dynamic>() ?? const [];

    String primaryImage = '';
    for (final img in images) {
      final m = (img as Map?)?.cast<String, dynamic>();
      if (m == null) continue;
      final isPrimary = m['isPrimary'] == true;
      final url = (m['url'] ?? '').toString();
      if (isPrimary && url.isNotEmpty) {
        primaryImage = url;
        break;
      }
      if (primaryImage.isEmpty && url.isNotEmpty) {
        primaryImage = url;
      }
    }

    final propertyFor = (json['propertyFor'] ?? '').toString();
    final category = (json['category'] ?? '').toString();
    final floorPlansRaw = (json['floorPlans'] as List?) ?? const [];

    final seenUrls = <String>{};
    final galleryImages = <String>[];
    for (final img in images) {
      final m = (img as Map?)?.cast<String, dynamic>();
      if (m == null) continue;
      final url = (m['url'] ?? '').toString().trim();
      if (url.isNotEmpty && seenUrls.add(url)) galleryImages.add(url);
    }

    final resolvedImage = (json['primaryImage'] ?? primaryImage).toString().trim();
    if (galleryImages.isEmpty && resolvedImage.isNotEmpty) {
      galleryImages.add(resolvedImage);
    } else if (resolvedImage.isNotEmpty) {
      galleryImages.remove(resolvedImage);
      galleryImages.insert(0, resolvedImage);
    }

    return PropertyModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      rawId: (json['_id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      permalink: (json['permalink'] ?? '').toString(),
      excerpt: (json['excerpt'] ?? json['description'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      price: (json['formattedPrice'] ?? json['price'] ?? '').toString(),
      location: [
        locationMap['state']?.toString(),
        locationMap['country']?.toString(),
      ].where((v) => v != null && v.trim().isNotEmpty).join(', '),
      image: resolvedImage,
      galleryImages: galleryImages,
      bedrooms: (features['bedrooms'] ?? '').toString(),
      bathrooms: (features['bathrooms'] ?? '').toString(),
      area: (features['area'] as num?)?.toDouble(),
      areaUnit: features['areaUnit']?.toString(),
      depth: (json['depth'] ?? '').toString(),
      garages: (features['garages'] ?? json['garages'] ?? '').toString(),
      featured: json['isFeatured'] == true,
      category: category,
      propertyFor: propertyFor,
      // Used throughout UI for lot-size filtering; we map it from `propertyFor`.
      propertyType: [
        if (propertyFor.isNotEmpty) propertyFor,
        if (category.isNotEmpty) category,
      ],
      propertyLabel: List<String>.from((json['tags'] as List?) ?? const []),
      specifications: (json['specifications'] as Map?)?.cast<String, dynamic>(),
      roomDimensions: (json['roomDimensions'] as List?)?.cast<dynamic>(),
      floorPlans: floorPlansRaw
          .map((e) => FloorPlanModel.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()),
      updatedAt: DateTime.tryParse((json['updatedAt'] ?? '').toString()),
    );
  }

  /// Resolved list for UI: gallery from API, else single `image` URL.
  List<String> get allImageUrls {
    if (galleryImages.isNotEmpty) return galleryImages;
    final u = image.trim();
    if (u.isNotEmpty) return [u];
    return [];
  }
}

/// Shared hero tag for primary-image transitions (e.g. home card → details).
String propertyImageHeroTag(PropertyModel p) {
  final a = p.id.trim();
  final b = (p.rawId ?? '').trim();
  if (a.isNotEmpty) return 'property_img_$a';
  if (b.isNotEmpty) return 'property_img_$b';
  return 'property_img_${p.image.hashCode}';
}

class FloorPlanModel {
  final String name;
  final String url;
  final String caption;
  final String? flipImageUrl;
  final List<FloorPlanModel> subPlans;

  const FloorPlanModel({
    required this.name,
    required this.url,
    required this.caption,
    this.flipImageUrl,
    this.subPlans = const [],
  });

  factory FloorPlanModel.fromJson(Map<String, dynamic> json) {
    final subs = (json['subPlans'] as List?) ?? const [];
    return FloorPlanModel(
      name: (json['name'] ?? '').toString(),
      url: (json['url'] ?? '').toString(),
      caption: (json['caption'] ?? '').toString(),
      flipImageUrl: (json['flipImageUrl'] ?? '').toString().isEmpty
          ? null
          : (json['flipImageUrl'] ?? '').toString(),
      subPlans: subs
          .map((e) => FloorPlanModel.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
    );
  }
}
