///my new location model for location details page

class LocationDetailsModel {
  String? name;
  String? formattedAddress;
  String? phoneNumber;
  String? website;
  bool? openNow;
  List<String>? weekdayText;

  LocationDetailsModel({
    this.name,
    this.formattedAddress,
    this.phoneNumber,
    this.website,
    this.openNow,
    this.weekdayText,
  });

  factory LocationDetailsModel.fromJson(Map<String, dynamic> json) {
    final details = json['details'] ?? {};

    return LocationDetailsModel(
      name: details['name'],
      formattedAddress: details['formatted_address'],
      phoneNumber: details['formatted_phone_number'],
      website: details['website'],
      openNow: details['opening_hours']?['open_now'],
      weekdayText: details['opening_hours']?['weekday_text'] != null
          ? List<String>.from(details['opening_hours']['weekday_text'])
          : [],
    );
  }
}
