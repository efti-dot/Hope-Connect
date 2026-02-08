import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_colors.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/api_class.dart';
import '../../../core/constants/app_constants.dart';
import '../../auth/views/widgets/custom_button.dart';
import '../../home/controllers/home_controller.dart';
import '../controllers/edit_profile_controller.dart';

class EditProfileView extends GetView<EditProfileController> {
  const EditProfileView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: InkWell(
          onTap: () async{
            final homeController = Get.find<HomeController>();
            await homeController.profileResponse();
            Get.back();
          },
          child: const Icon(Icons.arrow_back_ios_new),
        ),
        backgroundColor: AppColors.background,
        centerTitle: true,
        title: Text(
          'Edit Profile',
          style: GoogleFonts.poppins(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Obx(() {
        // Show loader while data is fetching or updating
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Form(
            key: controller.formKey,
            child: Column(
              children: [
                // Profile picture section
                Center(
                  child: Stack(
                    children: [
                      Obx(() => CircleAvatar(
                        radius: 50.sp,
                        backgroundImage: controller.pickedImage.value != null
                            ? FileImage(File(controller.pickedImage.value!.path)) as ImageProvider
                            : controller.userProfileResponse.value?.profilePicture != null
                            ? NetworkImage(
                          '${ApiService.baseUrl}${controller.userProfileResponse.value!.profilePicture!}',
                        )
                            : const AssetImage('assets/images/profile_pic.png'),
                      )),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: () => _showImagePicker(context),
                          child: CircleAvatar(
                            radius: 16.sp,
                            backgroundColor: Colors.white,
                            child: Icon(Icons.edit, size: 18.sp, color: Colors.black),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 12.h),

                // Live name and email (auto-updating with Obx)
                Text(
                  controller.nameController.text.isNotEmpty
                      ? controller.nameController.text
                      : "No name set",
                  style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
                ),
                Text(
                  controller.emailController.text.isNotEmpty
                      ? controller.emailController.text
                      : "No email set",
                  style: TextStyle(color: Colors.grey, fontSize: 14.sp),
                ),

                SizedBox(height: 6.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Verification succeed', style: TextStyle(color: Colors.green, fontSize: 13.sp)),
                    SizedBox(width: 5.w),
                    Icon(Icons.verified, size: 18.sp, color: Colors.green),
                  ],
                ),

                SizedBox(height: 30.h),

                // Form fields
                _buildTextField(label: "Name", controller: controller.nameController, ),
                _buildTextField(
                  label: "Mobile Number",
                  controller: controller.phoneController,
                  keyboardType: TextInputType.phone,
                ),
                _buildTextField(
                  label: "Date of Birth",
                  controller: controller.dobController,
                  readOnly: true,
                  suffixIcon: Icons.calendar_today,
                  onTap: () => _selectDate(context),
                ),
                _buildTextField(label: "Address", controller: controller.addressController),
                _buildGenderDropdown(),

                SizedBox(height: 30.h),

                // Save button with loading state
                SafeArea(
                  child: SizedBox(
                    width: 180.w,
                    child: Obx(() {
                      return CustomButton(
                        radius: 8.r,
                        onPressed: () {
                          if (controller.isLoading.value) return;
                          _updateProfileAndReturn();
                        },
                        text: controller.isLoading.value ? 'Saving...' : 'Save',
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  // Image Picker Bottom Sheet
  void _showImagePicker(BuildContext context) {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        child: Wrap(
          children: [
            ListTile(
              leading: Icon(Icons.camera_alt, color: AppColors.primary, size: 24.sp),
              title: Text("Take Photo", style: TextStyle(fontSize: 15.sp)),
              onTap: () => controller.pickImage(ImageSource.camera),
            ),
            ListTile(
              leading: Icon(Icons.photo, color: AppColors.primary, size: 24.sp),
              title: Text("Choose from Gallery", style: TextStyle(fontSize: 15.sp)),
              onTap: () => controller.pickImage(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
  }

  // Date Picker
  Future<void> _selectDate(BuildContext context) async {
    DateTime initialDate = DateTime.now();
    try {
      initialDate = DateFormat('dd MMMM, yyyy').parse(controller.dobController.text);
    } catch (_) {}

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      controller.dobController.text = DateFormat('dd MMMM, yyyy').format(picked);
    }
  }

  // Reusable text field builder
  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
    VoidCallback? onTap,
    IconData? suffixIcon,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 20.h),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        readOnly: readOnly,
        onTap: onTap,
        style: TextStyle(fontSize: 15.sp),
        validator: (value) => value == null || value.isEmpty ? 'Please enter $label' : null,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(fontSize: 14.sp),
          suffixIcon: suffixIcon != null ? Icon(suffixIcon, size: 20.sp) : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r)),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        ),
      ),
    );
  }

  // Gender Dropdown
  Widget _buildGenderDropdown() {
    final List<String> genders = ['Male', 'Female', 'Other'];
    return Padding(
      padding: EdgeInsets.only(bottom: 20.h),
      child: Obx(() => DropdownButtonFormField<String>(
        value: controller.selectedGender.value.isEmpty ? null : controller.selectedGender.value,
        style: TextStyle(fontSize: 15.sp, color: Colors.black),
        decoration: InputDecoration(
          labelText: 'Gender',
          labelStyle: TextStyle(fontSize: 14.sp),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r)),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        ),
        items: genders.map((gender) {
          return DropdownMenuItem<String>(
            value: gender,
            child: Text(gender, style: TextStyle(fontSize: 15.sp)),
          );
        }).toList(),
        onChanged: (value) {
          if (value != null) {
            controller.selectedGender.value = value;
          }
        },
        validator: (value) => value == null || value.isEmpty ? 'Please select gender' : null,
      )),
    );
  }

  Future<void> _updateProfileAndReturn() async {
    // This assumes your controller's updateProfile() is async
    await controller.updateProfile();

    // Refresh the home controller's profile data
    final homeController = Get.find<HomeController>();
    await homeController.profileResponse();

    // Then navigate back
    Get.back();
  }
}