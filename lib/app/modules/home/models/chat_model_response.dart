import 'chat_message_model.dart';



enum MessageType { text, map }

class LocationExtractor {

  // Your specific keywords
  static const List<String> KEYWORDS = [
    "food", "medical", "resources", "shelter", "support", "abuse", "cooling",
    "education", "family", "housing", "hygiene", "meal", "pantry", "mental", "treatment"
  ];


  static List<LocationInfo> extractLocationsFromResponse(String response) {
    List<LocationInfo> locations = [];

    // Detect the main category from the response context using your keywords
    String detectedCategory = _detectCategoryFromContext(response);

    // Parse the response to extract location information
    final lines = response.split('\n');

    String? currentName;
    String? currentAddress;
    String? currentUrl;
    String? currentPhone;
    String? currentHours;

// Inside extractLocationsFromResponse
    for (String line in lines) {
      line = line.trim();

      // Detect new location (starts with number)
      if (RegExp(r'^\d+\.\s+(.+)').hasMatch(line)) {
        // Save the previous location (even if incomplete)
        if (currentName != null) {
          locations.add(LocationInfo(
            name: currentName,
            address: currentAddress ?? '',
            googleMapsUrl: currentUrl ?? '',
            category: detectedCategory,
            phone: currentPhone,
            hours: currentHours,
          ));
        }

        // Start new location
        currentName = line.replaceAll(RegExp(r'^\d+\.\s+'), '').trim();
        currentAddress = null;
        currentUrl = null;
        currentPhone = null;
        currentHours = null;
      }

      // Address line
      if (line.contains(',') && _containsStateAbbreviation(line) && currentName != null) {
        currentAddress = line.trim();
      }

      // Google Maps link
      if (line.contains('https://www.google.com/maps') && currentName != null) {
        currentUrl = line.trim();
      }

      // Phone
      if (_containsPhoneNumber(line) && currentName != null) {
        currentPhone = _extractPhoneNumber(line);
      }

      // Hours
      if (_containsHours(line) && currentName != null) {
        currentHours = line.trim();
      }
    }

// Add the final one
    if (currentName != null) {
      locations.add(LocationInfo(
        name: currentName,
        address: currentAddress ?? '',
        googleMapsUrl: currentUrl ?? '',
        category: detectedCategory,
        phone: currentPhone,
        hours: currentHours,
      ));
    }


/*    // Don't forget the last location
    if (currentName != null && currentAddress != null && currentUrl != null) {
      locations.add(LocationInfo(
        name: currentName,
        address: currentAddress,
        googleMapsUrl: currentUrl,
        category: detectedCategory,
        phone: currentPhone,
        hours: currentHours,
      ));
    }*/

    return locations;
  }

  // Detect category from response context using your keywords
  static String _detectCategoryFromContext(String response) {
    String lowerResponse = response.toLowerCase();

    // Food-related keywords from your list
    List<String> foodKeywords = ["food", "meal", "pantry"];
    for (String keyword in foodKeywords) {
      if (lowerResponse.contains(keyword)) {
        return 'food';
      }
    }

    // Medical-related keywords from your list
    List<String> medicalKeywords = ["medical", "mental", "treatment"];
    for (String keyword in medicalKeywords) {
      if (lowerResponse.contains(keyword)) {
        return 'medical';
      }
    }

    // Shelter-related keywords from your list
    List<String> shelterKeywords = ["shelter", "housing"];
    for (String keyword in shelterKeywords) {
      if (lowerResponse.contains(keyword)) {
        return 'shelter';
      }
    }

    // Support/Resources-related keywords from your list
    List<String> supportKeywords = ["resources", "support", "abuse", "cooling",
      "education", "family", "hygiene"];
    for (String keyword in supportKeywords) {
      if (lowerResponse.contains(keyword)) {
        return 'support'; // or you can use 'resources' as category
      }
    }

    // Check specific location names for category hints using your keywords
    List<String> locationNames = _extractLocationNames(response);
    for (String locationName in locationNames) {
      String category = _detectCategoryFromLocationName(locationName.toLowerCase());
      if (category != 'other') {
        return category;
      }
    }

    // Default fallback - use the first keyword found or 'other'
    for (String keyword in KEYWORDS) {
      if (lowerResponse.contains(keyword)) {
        // Map keyword to main categories
        return _mapKeywordToCategory(keyword);
      }
    }

    return 'other';
  }

  // Map your keywords to main categories
  static String _mapKeywordToCategory(String keyword) {
    switch (keyword.toLowerCase()) {
      case 'food':
      case 'meal':
      case 'pantry':
        return 'food';

      case 'medical':
      case 'mental':
      case 'treatment':
        return 'medical';

      case 'shelter':
      case 'housing':
        return 'shelter';

      case 'resources':
      case 'support':
      case 'abuse':
      case 'cooling':
      case 'education':
      case 'family':
      case 'hygiene':
        return 'support';

      default:
        return 'other';
    }
  }

  // Extract location names from response
  static List<String> _extractLocationNames(String response) {
    List<String> names = [];
    final lines = response.split('\n');

    for (String line in lines) {
      if (RegExp(r'^\d+\.\s+(.+)').hasMatch(line)) {
        String name = line.replaceAll(RegExp(r'^\d+\.\s+'), '').trim();
        names.add(name);
      }
    }

    return names;
  }

  // Detect category from specific location name using your keywords
  static String _detectCategoryFromLocationName(String locationName) {
    // Check each of your keywords in the location name
    for (String keyword in KEYWORDS) {
      if (locationName.contains(keyword)) {
        return _mapKeywordToCategory(keyword);
      }
    }

    // Additional specific checks for common location types
    if (locationName.contains('food bank') ||
        locationName.contains('kitchen') ||
        locationName.contains('nutrition')) {
      return 'food';
    }

    if (locationName.contains('clinic') ||
        locationName.contains('hospital') ||
        locationName.contains('health')) {
      return 'medical';
    }

    if (locationName.contains('shelter') ||
        locationName.contains('home') ||
        locationName.contains('housing')) {
      return 'shelter';
    }

    return 'other';
  }

  // Helper methods
  static bool _containsStateAbbreviation(String text) {
    List<String> stateAbbrs = [
      'AL','AK','AZ','AR','CA','CO','CT','DE','FL','GA',
      'HI','ID','IL','IN','IA','KS','KY','LA','ME','MD',
      'MA','MI','MN','MS','MO','MT','NE','NV','NH','NJ',
      'NM','NY','NC','ND','OH','OK','OR','PA','RI','SC',
      'SD','TN','TX','UT','VT','VA','WA','WV','WI','WY'
    ];

    List<String> tokens = text
        .toUpperCase()
        .replaceAll(',', ' ')
        .replaceAll('.', ' ')
        .replaceAll('-', ' ')
        .split(' ')
        .where((t) => t.isNotEmpty)
        .toList();

    // If any token is an abbreviation, return true
    return tokens.any(stateAbbrs.contains);
  }


  static bool _containsPhoneNumber(String text) {
    // Regex for phone number patterns
    return RegExp(r'\b\d{3}[-.]?\d{3}[-.]?\d{4}\b|\(\d{3}\)\s*\d{3}[-.]?\d{4}').hasMatch(text);
  }

  static String? _extractPhoneNumber(String text) {
    final phoneRegex = RegExp(r'\b\d{3}[-.]?\d{3}[-.]?\d{4}\b|\(\d{3}\)\s*\d{3}[-.]?\d{4}');
    final match = phoneRegex.firstMatch(text);
    return match?.group(0);
  }

  static bool _containsHours(String text) {
    String lowerText = text.toLowerCase();
    return lowerText.contains('hour') ||
        lowerText.contains('open') ||
        lowerText.contains('close') ||
        lowerText.contains('am') ||
        lowerText.contains('pm') ||
        lowerText.contains('monday') ||
        lowerText.contains('tuesday') ||
        lowerText.contains('wednesday') ||
        lowerText.contains('thursday') ||
        lowerText.contains('friday') ||
        lowerText.contains('saturday') ||
        lowerText.contains('sunday') ||
        lowerText.contains('weekday') ||
        lowerText.contains('weekend') ||
        lowerText.contains('daily') ||
        lowerText.contains('24/7') ||
        RegExp(r'\d{1,2}:\d{2}').hasMatch(text);
  }
}


class LocationInfo {
  final String name;
  final String address;
  final String googleMapsUrl;
  final String category;
  final String? phone;
  final String? hours;

  LocationInfo({
    required this.name,
    required this.address,
    required this.googleMapsUrl,
    required this.category,
    this.phone,
    this.hours,
  });

  @override
  String toString() {
    return 'LocationInfo(name: $name, category: $category, address: $address)';
  }
}


class ChatMessageModel {
  final String content;
  final bool isUser;
  final MessageType type;
  final List<LocationInfo>? extractedLocations;

  ChatMessageModel({
    required this.content,
    required this.isUser,
    this.type = MessageType.text,
    this.extractedLocations,
  });

  factory ChatMessageModel.fromChatResponse(ChatResponse response) {
    // Use the new location extractor with your keywords
    final locations = LocationExtractor.extractLocationsFromResponse(response.response);
    final urlRegex = RegExp(r'https?://[^\s]+');
    final hasMap = urlRegex.hasMatch(response.response);

    return ChatMessageModel(
      content: response.response,
      isUser: false,
      type: hasMap ? MessageType.map : MessageType.text,
      extractedLocations: locations.isNotEmpty ? locations : null,
    );
  }

  @override
  String toString() =>
      'ChatMessageModel(content: $content, isUser: $isUser, type: $type, locations: ${extractedLocations?.length})';
}
