class LocationDetailsModel {
  String? placeId;
  String? name;
  String? formattedAddress;
  String? phoneNumber;
  String? website;
  String? placePhoto;
  bool? openNow;
  List<String>? weekdayText;

  LocationDetailsModel({
    this.placeId,
    this.name,
    this.formattedAddress,
    this.phoneNumber,
    this.website,
    this.openNow,
    this.weekdayText,
    this.placePhoto
  });

  factory LocationDetailsModel.fromJson(Map<String, dynamic> json) {
    final details = json['details'] ?? {};

    return LocationDetailsModel(
      placeId: details['place_id'],
      name: details['name'],
      formattedAddress: details['formatted_address'],
      phoneNumber: details['formatted_phone_number'],
      website: details['website'],
      placePhoto: details['main_photo_url'],
      openNow: details['opening_hours']?['open_now'],
      weekdayText: details['opening_hours']?['weekday_text'] != null
          ? List<String>.from(details['opening_hours']['weekday_text'])
          : [],
    );
  }

  /// ✅ Convert model to JSON
  Map<String, dynamic> toJson() {
    return {
      'place_id': placeId,
      'name': name,
      //'main_photo_url': placePhoto,
      'formatted_address': formattedAddress,
      'formatted_phone_number': phoneNumber,
      'website': website,
      'opening_hours': {
        'open_now': openNow,
      },
    };
  }
}
