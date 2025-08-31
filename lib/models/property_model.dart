class PropertyModel {
  final int id;
  final String title;
  final String permalink;
  final String excerpt;
  final String price;
  final String location;
  final String image;
  final String bedrooms;
  final String bathrooms;
  final String depth;
  final String garages;
  final bool featured;
  final List<String> propertyType;
  final List<String> propertyLabel;

  PropertyModel({
    required this.id,
    required this.title,
    required this.permalink,
    required this.excerpt,
    required this.price,
    required this.location,
    required this.image,
    required this.bedrooms,
    required this.bathrooms,
    required this.depth,
    required this.garages,
    required this.featured,
    required this.propertyType,
    required this.propertyLabel,
  });

  factory PropertyModel.fromJson(Map<String, dynamic> json) {
    return PropertyModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      permalink: json['permalink'] ?? '',
      excerpt: json['excerpt'] ?? '',
      price: json['price'] ?? '',
      location: json['location'] ?? '',
      image: json['image'] ?? '',
      bedrooms: json['bedrooms'] ?? '',
      bathrooms: json['bathrooms'] ?? '',
      depth: json['depth'] ?? '',
      garages: json['garages'] ?? '',
      featured: json['featured'] == '1',
      propertyType: List<String>.from(json['property_type'] ?? []),
      propertyLabel: List<String>.from(json['property_label'] ?? []),
    );
  }
}
