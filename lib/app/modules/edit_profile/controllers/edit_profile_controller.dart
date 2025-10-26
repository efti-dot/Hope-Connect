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
import '../../../utils/utils.dart';
import '../../auth/controllers/auth_controller.dart';

class EditProfileController extends GetxController {
  // Controllers for fields
  final nameController = TextEditingController().obs;
  final dobController = TextEditingController();
  final emailController = TextEditingController().obs;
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
  var isLoggedIn = false.obs; // Reactive login state

  @override
  void onInit() async{
    super.onInit();
    isLoggedIn.value = await Utils.isLogin();
    if(isLoggedIn.value){
      profileResponse(); // Fetch user profile data on init
      //Future.delayed(Duration(milliseconds: 100)); // Optional, to wait for initial setup
      ever(userProfileResponse, (UserProfile? profile) {
        if (profile != null) {
          // Set the fields from the fetched profile
          nameController.value.text = profile.name ?? '';
          emailController.value.text = profile.email ?? '';
          phoneController.text = profile.mobileNumber ?? '';
          dobController.text = profile.dateOfBirth ?? '';
        }
      });
    }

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
            addIfNotEmpty("date_of_birth", dobController.text);
          } else {
            final DateFormat inputFormat = DateFormat('dd MMMM, yyyy');
            final DateFormat outputFormat = DateFormat('yyyy-MM-dd');
            final DateTime parsedDate = inputFormat.parse(dobController.text);
            final String formattedDate = outputFormat.format(parsedDate);
            addIfNotEmpty("date_of_birth", formattedDate);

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
        addIfNotEmpty("mobile_number", phoneController.text.trim());
      }
      // Add name, email to fields
      addIfNotEmpty("name", nameController.value.text);
      //addIfNotEmpty("email", emailController.value.text);
      addIfNotEmpty("address", addressController.value.text);
      //addIfNotEmpty("gender", genderController.value.text);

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
      Future.delayed(const Duration(milliseconds: 200), () {
        box.remove('refresh');
        box.remove('access');

        Get.offAllNamed(Routes.AUTH);
      });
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
  final String? name;
  final String? email;
  final String? mobileNumber;
  final String? dateOfBirth;
  final String? address;
  final String? gender;
  final String? profilePicture;
  final String? dateJoined;
  final String? lastLogin;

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
