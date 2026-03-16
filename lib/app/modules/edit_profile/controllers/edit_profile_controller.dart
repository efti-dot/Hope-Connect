import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/api_class.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/http_client/client.dart';
import '../../../routes/app_pages.dart';
import '../../../utils/utils.dart';
import '../../auth/controllers/auth_controller.dart';

class EditProfileController extends GetxController {
  // Controllers for fields (removed unnecessary .obs)
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  // For gender dropdown
  final RxString selectedGender = ''.obs;
  final RxBool aiDataConsent = false.obs; // AI data sharing consent

  final RxBool isUpdating = false.obs;
  var pickedImage = Rx<XFile?>(null); // For profile image
  final isLoading = false.obs; // Loading state
  final BaseApiClient client = BaseApiClient();
  final ApiService baseUrl = ApiService(); // Note: Seems unused; consider removing
  // For user profile response
  var userProfileResponse = Rxn<UserProfile>();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  var isLoggedIn = false.obs; // Reactive login state

  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  Future<void> _initialize() async {
    isLoggedIn.value = await Utils.isLogin();
    if (isLoggedIn.value) {
      await profileResponse(); // Fetch user profile data
      print('profile fetch sucessfull');
      if (userProfileResponse.value != null) {
        _populateFormFields(userProfileResponse.value!);
      }
      // Load AI consent from local storage
      _loadAIConsentFromStorage();
      // Set fields after profile is fetched
      ever(userProfileResponse, (UserProfile? profile) {
        if (profile != null) {
          print('before set valuse: $profile');
          nameController.text = profile.name ?? '';
          emailController.text = profile.email ?? '';
          phoneController.text = profile.mobileNumber ?? '';
          dobController.text = _formatDateForDisplay(profile.dateOfBirth);
          addressController.text = profile.address ?? '';
          selectedGender.value = _capitalizeGender(profile.gender ?? '');
        }
      });
    } else {
      // Optionally redirect to login if not logged in
      Get.offAllNamed(Routes.AUTH);
    }
  }

  @override
  void onClose() {
    // Dispose controllers to prevent memory leaks
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    dobController.dispose();
    addressController.dispose();
    super.onClose();
  }

  void _populateFormFields(UserProfile profile) {
    nameController.text = profile.name ?? '';
    emailController.text = profile.email ?? '';
    phoneController.text = profile.mobileNumber ?? '';
    dobController.text = _formatDateForDisplay(profile.dateOfBirth);
    addressController.text = profile.address ?? '';
    selectedGender.value = _capitalizeGender(profile.gender ?? '');
    aiDataConsent.value = profile.aiDataConsent ?? false;
  }
  // Fetch profile details from the server
  Future<void> profileResponse() async {
    print('fetching profile response: ');
    isLoading.value = true;
    try {
      final response = await client.get(endPoint: ApiService.userProfileEndpoint);

      final profileResponse = ProfileResponse.fromJson(response);
      if (profileResponse.data != null) {
        userProfileResponse.value = profileResponse.data;
        if (kDebugMode) {

          print('profile pic: ${userProfileResponse.value?.profilePicture}');
        }
      } else {
        if (kDebugMode) {
          print("No profile data found");
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print("Profile Fetch Failed: $e");
      }
      Get.snackbar(
        "Error",
        "Failed to fetch profile. Please try again.",
        backgroundColor: AppColors.background,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Update the profile details
  Future<void> updateProfile() async {
    //if (!formKey.currentState!.validate()) return;
    print('updating profile');
    isLoading.value = true;
    try {
      final Map<String, String> fields = {};

      // Add fields only if they are not empty or changed (optional: compare with original)
      void addIfNotEmpty(String key, String? value) {
        if (value != null && value.trim().isNotEmpty) {
          fields[key] = value.trim();
        }
      }

      // Date formatting for dob
      if (dobController.text.isNotEmpty) {
        try {
          final DateFormat inputFormat = DateFormat('dd MMMM, yyyy');
          final DateFormat outputFormat = DateFormat('yyyy-MM-dd');
          final DateTime parsedDate = inputFormat.parse(dobController.text);
          final String formattedDate = outputFormat.format(parsedDate);
          addIfNotEmpty("date_of_birth", formattedDate);
        } catch (e) {
          if (kDebugMode) {
            print("Error parsing the date: $e");
          }
          Get.snackbar(
            "Error",
            "Invalid date format. Please use dd MMMM, yyyy.",
            backgroundColor: AppColors.background,
            snackPosition: SnackPosition.TOP,
          );
          return;
        }
      }

      // Add other fields
      addIfNotEmpty("name", nameController.text);
      // Email is typically not editable in profiles; commented as per original
      // addIfNotEmpty("email", emailController.text);
      addIfNotEmpty("mobile_number", phoneController.text);
      addIfNotEmpty("address", addressController.text);
      if (selectedGender.value.isNotEmpty) {
        addIfNotEmpty("gender", selectedGender.value.toLowerCase());
      }

      // Send the request with the fields
      final response = await client.patchMultipart(
        endPoint: ApiService.updateProfileEndpoint,
        fields: fields,
        file: pickedImage.value != null ? File(pickedImage.value!.path) : null,
        fileFieldName: "profile_picture",
      );

      if (kDebugMode) {
        print("Profile Edit Success: $response");
      }

      final driverProfileResponse = ProfileResponse.fromJson(response);
      userProfileResponse.value = driverProfileResponse.data;

      Get.snackbar(
        "Success",
        "Profile updated successfully",
        backgroundColor: AppColors.background,
        snackPosition: SnackPosition.TOP,
      );
    } catch (e) {
      if (kDebugMode) {
        print("Profile Edit Failed: $e");
      }
      Get.snackbar(
        "Error",
        "Failed to update profile. Please try again.",
        backgroundColor: AppColors.background,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Function to pick an image for the profile
  void pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source);
    if (picked != null) {
      pickedImage.value = picked;
      if (userProfileResponse.value != null) {
        userProfileResponse.value = userProfileResponse.value!.copyWith(
          profilePicture: picked.path,
        );
      } else {
        userProfileResponse.value = UserProfile(profilePicture: picked.path);
      }
    }
    Get.back(); // Close the image picker bottom sheet
  }

  // Log out the user (remove refresh token)
  Future<void> logOut() async {
    final box = GetStorage();
    String? refreshToken = box.read('refresh');
    try {
      final response = await client.post(
        endPoint: ApiService.logoutEndpoint,
        data: {"refresh": refreshToken},
      );
      if (kDebugMode) {
        print('signout response: $response');
      }

      if (response["message"] != null) {
        AuthSnackbarUtils.showSuccess(response['message'] ?? "Signed Out");
      }
    } catch (e) {
      if (kDebugMode) {
        print("SignOut Failed: $e");
      }
      Get.snackbar(
        "Error",
        "Logout failed, but clearing local data.",
        backgroundColor: AppColors.background,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      box.remove('refresh');
      box.remove('access');
      Get.offAllNamed(Routes.AUTH);
      isLoading.value = false;
    }
  }

  // Delete user account
  Future<void> deleteAccount() async {
    final box = GetStorage();
    isLoading.value = true;
    try {
      final response = await client.delete(
        endPoint: ApiService.deleteAccountEndpoint,
      );
      if (kDebugMode) {
        print('delete account response: $response');
      }

      // ✅ Check if deletion was successful
      if (response["success"] == true) {
        AuthSnackbarUtils.showSuccess(response['message'] ?? "Account deleted successfully");

        // Clear all local data only on success
        box.remove('refresh');
        box.remove('access');
        box.remove('ai_data_consent');

        // Navigate to Welcome/Auth page
        Get.offAllNamed(Routes.AUTH);
      } else {
        // Show error if success is false
        Get.snackbar(
          "Error",
          response['message'] ?? "Failed to delete account. Please try again.",
          backgroundColor: AppColors.background,
          snackPosition: SnackPosition.TOP,
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print("Delete Account Failed: $e");
      }
      Get.snackbar(
        "Error",
        "Failed to delete account. Please try again.",
        backgroundColor: AppColors.background,
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // ✅ Local storage methods for AI consent
  void _loadAIConsentFromStorage() {
    final box = GetStorage();
    aiDataConsent.value = box.read('ai_data_consent') ?? false;
    print('Loaded AI consent from storage: ${aiDataConsent.value}');
  }

  // Helper to format date for display (yyyy-MM-dd to dd MMMM, yyyy)
  String _formatDateForDisplay(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    try {
      final DateFormat inputFormat = DateFormat('yyyy-MM-dd');
      final DateFormat outputFormat = DateFormat('dd MMMM, yyyy');
      final DateTime parsedDate = inputFormat.parse(dateStr);
      return outputFormat.format(parsedDate);
    } catch (e) {
      return dateStr; // Fallback to original if parsing fails
    }
  }

  // Helper to capitalize gender (male -> Male)
  String _capitalizeGender(String gender) {
    if (gender.isEmpty) return '';
    return '${gender[0].toUpperCase()}${gender.substring(1).toLowerCase()}';
  }
}

class ProfileResponse {
  final String? status;
  final String? message;
  final UserProfile? data;

  ProfileResponse({this.status, this.message, this.data});

  factory ProfileResponse.fromJson(Map<String, dynamic> json) {
    return ProfileResponse(
      status: json['status'] as String?,
      message: json['message'] as String?,
      data: json['data'] != null ? UserProfile.fromJson(json['data']) : null,
    );
  }
}

class UserProfile {
  final String? id;
  final String? name;
  final String? email;
  final String? mobileNumber;
  final String? dateOfBirth;
  final String? address;
  final String? gender;
  final String? profilePicture;
  final String? dateJoined;
  final String? lastLogin;
  final bool? aiDataConsent; // AI data sharing consent for Apple requirement

  UserProfile({
    this.id,
    this.name,
    this.email,
    this.mobileNumber,
    this.dateOfBirth,
    this.address,
    this.gender,
    this.profilePicture,
    this.dateJoined,
    this.lastLogin,
    this.aiDataConsent,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String?,
      name: json['name'] as String?,
      email: json['email'] as String?,
      mobileNumber: json['mobile_number'] as String?,
      dateOfBirth: json['date_of_birth'] as String?,
      address: json['address'] as String?,
      gender: json['gender'] as String?,
      profilePicture: json['profile_picture'] as String?,
      dateJoined: json['date_joined'] as String?,
      lastLogin: json['last_login'] as String?,
      aiDataConsent: json['ai_data_consent'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'mobile_number': mobileNumber,
      'date_of_birth': dateOfBirth,
      'address': address,
      'gender': gender,
      'profile_picture': profilePicture,
      'date_joined': dateJoined,
      'last_login': lastLogin,
      'ai_data_consent': aiDataConsent,
    };
  }

  String toJsonString() => jsonEncode(toJson());

  factory UserProfile.fromJsonString(String source) =>
      UserProfile.fromJson(jsonDecode(source));

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? mobileNumber,
    String? dateOfBirth,
    String? address,
    String? gender,
    String? profilePicture,
    String? dateJoined,
    String? lastLogin,
    bool? aiDataConsent,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      address: address ?? this.address,
      gender: gender ?? this.gender,
      profilePicture: profilePicture ?? this.profilePicture,
      dateJoined: dateJoined ?? this.dateJoined,
      lastLogin: lastLogin ?? this.lastLogin,
      aiDataConsent: aiDataConsent ?? this.aiDataConsent,
    );
  }

  @override
  String toString() {
    return '''
UserProfile(
  id: $id,
  name: $name,
  email: $email,
  mobileNumber: $mobileNumber,
  dateOfBirth: $dateOfBirth,
  address: $address,
  gender: $gender,
  profilePicture: $profilePicture,
  dateJoined: $dateJoined,
  lastLogin: $lastLogin
)
''';
  }
}