class FavoriteResponse {
  final String? id;
  final String? placeId;
  final String? name;
  final String? formattedAddress;
  final String? formattedPhoneNumber;
  final String? website;
  final double? rating;
  final OpeningHours? openingHours;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  FavoriteResponse({
    this.id,
    this.placeId,
    this.name,
    this.formattedAddress,
    this.formattedPhoneNumber,
    this.website,
    this.rating,
    this.openingHours,
    this.createdAt,
    this.updatedAt,
  });

  factory FavoriteResponse.fromJson(Map<String, dynamic> json) {
    return FavoriteResponse(
      id: json['id'] as String?,
      placeId: json['place_id'] as String?,
      name: json['name'] as String?,
      formattedAddress: json['formatted_address'] as String?,
      formattedPhoneNumber: json['formatted_phone_number'] as String?,
      website: json['website'] as String?,
      rating: json['rating'] != null ? (json['rating'] as num).toDouble() : null,
      openingHours: json['opening_hours'] != null
          ? OpeningHours.fromJson(json['opening_hours'])
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'place_id': placeId,
    'name': name,
    'formatted_address': formattedAddress,
    'formatted_phone_number': formattedPhoneNumber,
    'website': website,
    'rating': rating,
    'opening_hours': openingHours?.toJson(),
    'created_at': createdAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
  };
}

class OpeningHours {
  final bool? openNow;

  OpeningHours({this.openNow});

  factory OpeningHours.fromJson(Map<String, dynamic> json) {
    return OpeningHours(
      openNow: json['open_now'] as bool?,
    );
  }

  Map<String, dynamic> toJson() => {
    'open_now': openNow,
  };
}
