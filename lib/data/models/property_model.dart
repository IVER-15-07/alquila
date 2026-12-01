// lib/data/models/property_model.dart
class PropertyModel {
  const PropertyModel({
    required this.id,
    required this.agentId,
    required this.ownerName,
    required this.phone,
    required this.title,
    this.description,
    this.address,
    this.lat,
    this.lng,
    required this.city,
    this.areaM2,
    required this.price,
    required this.currency,
    this.operationTypeId,
    this.operationTypeName,
    this.propertyTypeId,
    this.propertyTypeName,
    required this.status,
    required this.verificationStatus,
    this.splatUrl,
    this.photoUrls = const [],
  });

  final String id;
  final String agentId;
  final String ownerName;
  final String phone;
  final String title;
  final String? description;
  final String? address;
  final double? lat;
  final double? lng;
  final String city;
  final double? areaM2;
  final double price;
  final String currency;
  final String? operationTypeId;
  final String? operationTypeName;
  final String? propertyTypeId;
  final String? propertyTypeName;
  final String status;
  final String verificationStatus;
  final String? splatUrl;
  final List<String> photoUrls;

  String? get coverUrl => photoUrls.isNotEmpty ? photoUrls.first : null;

  factory PropertyModel.fromJson(Map<String, dynamic> json) {
    final photos = (json['property_photos'] as List<dynamic>?)
            ?.map((p) => p['url'] as String)
            .toList() ??
        [];

    return PropertyModel(
      id: json['id'] as String,
      agentId: json['agent_id'] as String,
      ownerName: json['owner_name'] as String,
      phone: json['phone'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      address: json['address'] as String?,
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
      city: (json['city'] as String?) ?? 'Cochabamba',
      areaM2: (json['area_m2'] as num?)?.toDouble(),
      price: (json['price'] as num).toDouble(),
      currency: (json['currency'] as String?)?.trim() ?? 'USD',
      operationTypeId: json['operation_type_id'] as String?,
      operationTypeName: json['operation_types']?['name'] as String?,
      propertyTypeId: json['property_type_id'] as String?,
      propertyTypeName: json['property_types']?['name'] as String?,
      status: (json['status'] as String?) ?? 'draft',
      verificationStatus:
          (json['verification_status'] as String?) ?? 'pending',
      splatUrl: json['splat_url'] as String?,
      photoUrls: photos,
    );
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'agent_id': agentId,
      'owner_name': ownerName,
      'phone': phone,
      'title': title,
      'description': description,
      'address': address,
      'lat': lat,
      'lng': lng,
      'city': city,
      'area_m2': areaM2,
      'price': price,
      'currency': currency,
      'operation_type_id': operationTypeId,
      'property_type_id': propertyTypeId,
      'status': status,
    };
  }
}