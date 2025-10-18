import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/api_class.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/http_client/client.dart';
import '../../../routes/app_pages.dart';
import '../../auth/controllers/auth_controller.dart';

class EditProfileController extends GetxController {
  // Controllers for fields
  final nameController = TextEditingController();
  final dobController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();


  final addressController = TextEditingController();
  final genderController = TextEditingController();
  final RxBool isUpdating = false.obs;
  //final Rxn<File> pickedImage = Rxn<File>();
  var pickedImage = Rx<XFile?>(null); // For profile image
  final isLoading = false.obs; // Loading state
  final BaseApiClient client = BaseApiClient();
  final ApiService baseUrl = ApiService();

  // For user profile response
  var userProfileResponse = Rxn<UserProfile>();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  void onInit() {
    super.onInit();
    profileResponse(); // Fetch user profile data on init
    Future.delayed(Duration(milliseconds: 100)); // Optional, to wait for initial setup
    ever(userProfileResponse, (UserProfile? profile) {
      if (profile != null) {
        // Set the fields from the fetched profile
        nameController.text = profile.fullName ?? '';
        emailController.text = profile.email ?? '';
        phoneController.text = profile.phoneNumber ?? '';
        dobController.text = profile.birthDate ?? '';
      }
    });
  }

  // Fetch profile details from the server
  Future<void> profileResponse() async {
    isLoading.value = true;
    try {
      final response = await client.get(endPoint: ApiService.userProfileEndpoint);

      final profileResponse = ProfileResponse.fromJson(response);
      if (profileResponse.data != null) {
        userProfileResponse.value = profileResponse.data;
        print('profile pic: ${userProfileResponse.value?.profilePicture}');


      } else {
        print("No profile data found");
      }
    } catch (e) {
      print("Profile Fetch Failed: $e");
      Get.snackbar(
          backgroundColor: AppColors.background,"Error", "Profile Fetch Failed: $e", snackPosition: SnackPosition.TOP);
    } finally {
      isLoading.value = false;
    }
  }

  // Update the profile details
  Future<void> updateProfile() async {
    isLoading.value = true;
    try {
      final Map<String, String> fields = {};

      // Add fields only if they are not empty
      void addIfNotEmpty(String key, String? value) {
        if (value != null && value.trim().isNotEmpty) {
          fields[key] = value.trim();
        }
      }

      // Date formatting for dob
      if (dobController.text.isNotEmpty) {
        try {
          if (dobController.text.contains('-')) {
            addIfNotEmpty("birth_date", dobController.text);
          } else {
            final DateFormat inputFormat = DateFormat('MM/dd/yyyy');
            final DateFormat outputFormat = DateFormat('yyyy-MM-dd');
            final DateTime parsedDate = inputFormat.parse(dobController.text);
            final String formattedDate = outputFormat.format(parsedDate);
            addIfNotEmpty("birth_date", formattedDate);
          }
        } catch (e) {
          print("Error parsing the date: $e");
          Get.snackbar(
          backgroundColor: AppColors.background,"Error", "Invalid date format. Please use MM/dd/yyyy.", snackPosition: SnackPosition.TOP);
          return;
        }
      }

      // Ensure phone number format
      if (phoneController.text.isNotEmpty) {
        addIfNotEmpty("phone_number", phoneController.text.trim());
      }
      // Add name, email to fields
      addIfNotEmpty("full_name", nameController.text);
      addIfNotEmpty("email", emailController.text);

      // Send the request with the fields
      final response = await client.patchMultipart(
        endPoint: ApiService.updateProfileEndpoint,
        fields: fields,
        file: pickedImage.value != null ? File(pickedImage.value!.path) : null,
        fileFieldName: "profile_picture",
      );

      print("Profile Edit Success: $response");

      final driverProfileResponse = ProfileResponse.fromJson(response);
      userProfileResponse.value = driverProfileResponse.data;

      Get.snackbar(
          backgroundColor: AppColors.background,
        "Success",
        "Profile Edit Successful",
        snackPosition: SnackPosition.TOP,
      );
    } catch (e) {
      print("Profile Edit Failed: $e");
      Get.snackbar(
          backgroundColor: AppColors.background,"Error", e.toString(), snackPosition: SnackPosition.TOP);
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
      print('signout response: $response');

      if (response["message"] != null) {
        AuthSnackbarUtils.showSuccess(response['message'] ?? "Signed Out");
        Future.delayed(const Duration(milliseconds: 200), () {
          box.remove('refresh');
          box.remove('access');

          Get.offAllNamed(Routes.AUTH);
        });
      }
    } catch (e) {
      print("SignOut Failed: $e");
      Get.snackbar(
          backgroundColor: AppColors.background,"Error", e.toString(), snackPosition: SnackPosition.TOP);
    } finally {
      isLoading.value = false;
    }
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
  final String? fullName;
  final String? birthDate;
  final String? profilePicture;
  final String? phoneNumber;
  final String? email;

  UserProfile({
    this.id,
    this.fullName,
    this.birthDate,
    this.profilePicture,
    this.phoneNumber,
    this.email,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    String? rawPic = json['profile_picture'] as String?;
    return UserProfile(
      id: json['id'] as String?,
      fullName: json['full_name'] as String?,
      birthDate: json['birth_date'] as String?,
      profilePicture: rawPic,
      phoneNumber: json['phone_number'] as String?,
      email: json['email'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'birth_date': birthDate,
      'profile_picture': profilePicture,
      'phone_number': phoneNumber,
      'email': email,
    };
  }

  String toJsonString() => jsonEncode(toJson());

  factory UserProfile.fromJsonString(String source) =>
      UserProfile.fromJson(jsonDecode(source));

  UserProfile copyWith({
    String? id,
    String? fullName,
    String? birthDate,
    String? profilePicture,
    String? phoneNumber,
    String? email,
  }) {
    return UserProfile(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      birthDate: birthDate ?? this.birthDate,
      profilePicture: profilePicture ?? this.profilePicture,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
    );
  }

  @override
  String toString() {
    return '''
ProfileBasic(
  id: $id, 
  fullName: $fullName, 
  birthDate: $birthDate, 
  profilePicture: $profilePicture, 
  phoneNumber: $phoneNumber, 
  email: $email
)''';
  }
}
