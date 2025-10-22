class LocationDetails {
  String? name;
  String? formattedAddress;
  String? phoneNumber;
  String? website;
  bool? openNow;
  List<String>? weekdayText;

  LocationDetails({
    this.name,
    this.formattedAddress,
    this.phoneNumber,
    this.website,
    this.openNow,
    this.weekdayText,
  });

  factory LocationDetails.fromJson(Map<String, dynamic> json) {
    final details = json['details'] ?? {};

    return LocationDetails(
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
