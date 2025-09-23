import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/api_class.dart';
import '../../../core/http_client/client.dart';
import '../../../routes/app_pages.dart';
import '../../auth/controllers/auth_controller.dart';

class EditProfileController extends GetxController {
  var name = ''.obs;
  var dob = ''.obs;
  var email = ''.obs;
  var phoneCode = '+1 (US)'.obs;
  var phoneNumber = ''.obs;
  var userProfileResponse = Rxn<UserProfile>();

  var pickedImage = Rx<XFile?>(null);
  var pickedImages = <XFile>[].obs;

  final BaseApiClient client = BaseApiClient();
  final ApiService baseUrl = ApiService();
  var isLoading = false.obs;

  @override
  void onInit() async{
    super.onInit();
    // Call the profile response method when the controller is initialized
    profileResponse();
    Future.delayed(Duration(milliseconds: 100));
    ever(userProfileResponse, (UserProfile? profile) {
      if (profile != null) {
        name.value = profile.fullName ?? '';
        email.value = profile.email ?? 'email empty';
        phoneCode.value = profile.phoneNumber ?? '';
        phoneCode.value = profile.birthDate ?? '';
        dob.value = profile.birthDate ?? '';
      }
    });
  }

  // Method for email signup request
  Future<void> logOut() async {
    //Get.toNamed(Routes.AUTH);///todo remove this line
    final box = GetStorage();
    String? refreshToken = box.read('refresh');
    try {
      // Send request to API for OTP generation
      final response = await client.post(
        endPoint: ApiService.registerOtpRequest,
        data: {"refresh": refreshToken},
      );

      print("SignOut Success: $response");

      if (response["message"] != null) {
        AuthSnackbarUtils.showSuccess(response['message'] ?? "Signed Out");
        Future.delayed(const Duration(milliseconds: 200), () {
          Get.toNamed(Routes.AUTH); // Navigate to OTP page
        });
      }
    } catch (e) {
      print("SignOut Failed: $e");
      Get.snackbar("Error", e.toString(), snackPosition: SnackPosition.TOP);
    } finally {
      isLoading.value = false; // End loading state
    }
  }

  Future<void> profileResponse() async {
    isLoading.value = true;
    try {
      final response = await client.get(
        endPoint: ApiService.userProfileEndpoint,
      );

      final profileResponse = ProfileResponse.fromJson(response);
      if (profileResponse.data != null) {
        // Update observable values directly

        print("Profile Success: $response");

        final profileResponse = ProfileResponse.fromJson(response);
        userProfileResponse.value = profileResponse.data;

        print('user profile info: ${profileResponse.data}');

      } else {
        print("No profile data found");
      }

    } catch (e) {
      print("Profile Fetch Failed: $e");
      Get.snackbar("Error", "Profile Fetch Failed: $e", snackPosition: SnackPosition.TOP);
    } finally {
      isLoading.value = false;
    }
  }

  //for profile image
  void pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source);
    if (picked != null) {
      pickedImage.value = picked;
      print("Picked image path: ${picked.path}");
      print("Picked image name: ${picked.name}");

      // Update driverResponse safely
      //driverResponse.value = DriverProfile(profilePicture: picked.path);
      if (userProfileResponse.value != null) {
        userProfileResponse.value = userProfileResponse.value!.copyWith(
          profilePicture: picked.path,
        );
        print("Called if");
      } else {
        userProfileResponse.value = UserProfile(profilePicture: picked.path);
        print("Called else");
      }
    }
    Get.back(); // close bottom sheet
  }


  //update user profile
  Future<void> updateProfile() async {
    isLoading.value = true;
    try {
      final Map<String, String> fields = {};
      void addIfNotEmpty(String key, String? value) {
        if (value != null && value.trim().isNotEmpty) {
          fields[key] = value.trim();
        }
      }

      addIfNotEmpty("full_name", name.value);
      addIfNotEmpty("email", email.value);
      addIfNotEmpty("phone_number", '${phoneNumber.value}');//handle phone code
      addIfNotEmpty("birth_date", dob.value);

      final response = await client.patchMultipart(
        endPoint: ApiService.updateProfileEndpoint,
        fields: fields,
        file: pickedImage.value != null ? File(pickedImage.value!.path) : null,
        fileFieldName: "profile_picture",
      );

      print("Profile Edit Success: $response");

      final driverProfileResponse = ProfileResponse.fromJson(response);
      userProfileResponse.value = driverProfileResponse.data;

      print("Model Response: ${userProfileResponse.value}");
      Get.snackbar(
        "Success",
        "Profile Edit Successful",
        snackPosition: SnackPosition.TOP,
      );
    } catch (e) {
      print("Profile Edit Failed: $e");
      Get.snackbar("Error", e.toString(), snackPosition: SnackPosition.TOP);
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
