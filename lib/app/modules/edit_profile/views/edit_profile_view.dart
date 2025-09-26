import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_colors.dart';
import 'package:hope_connect_ai_app/app/modules/edit_profile/views/widgets/custom_country_code_picker.dart';
import 'package:hope_connect_ai_app/app/modules/edit_profile/views/widgets/custom_logout_button.dart';
import 'package:hope_connect_ai_app/app/modules/edit_profile/views/widgets/custom_text_field.dart';
import 'package:hope_connect_ai_app/app/modules/edit_profile/views/widgets/logout_dialog.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_constants.dart';
import '../../auth/views/widgets/custom_button.dart';
import '../controllers/edit_profile_controller.dart';

class EditProfileView extends GetView<EditProfileController> {
  const EditProfileView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text("Edit Profile"),
        centerTitle: false,
        elevation: 0,
      ),
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: EdgeInsets.only(left: 26.w, right: 26.w),
        child: Obx(() {
          if (controller.isLoading.value) {
            return Center(child: Padding(padding: EdgeInsets.only(top: 50.h),child: CircularProgressIndicator()));
          } else {
            return Column(
              children: [
                // Profile Image
                Center(
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 42.r,
                        backgroundColor: Colors.grey[300],
                        backgroundImage: controller.pickedImage.value != null
                            ? FileImage(
                                File(controller.pickedImage.value!.path),
                              )
                            : (controller
                                          .userProfileResponse
                                          .value
                                          ?.profilePicture !=
                                      null
                                  ? NetworkImage(
                                      'http://86.38.204.185${controller
                                          .userProfileResponse
                                          .value!
                                          .profilePicture!}',
                                    )
                                  : null),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => _showImagePicker(context),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 14.sp,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),

                // Fields
                CustomTextField(
                  hintText: controller.nameController.text.isEmpty
                      ? "Add a name"
                      : controller.nameController.text,
                  prefixIcon: Icons.person_2_outlined,
                  controller: controller.nameController,
                ),
                SizedBox(height: 16.h),

                CustomTextField(
                  hintText: controller.dobController.text.isEmpty
                      ? "Add your date of birth"
                      : controller.dobController.text,
                  prefixIcon: Icons.calendar_month_outlined,
                  controller: controller.dobController,
                  readOnly: true,
                  onTap: () async {
                    DateTime? selectedDate = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(1900),
                      lastDate: DateTime.now(),
                    );
                    if (selectedDate != null) {
                      controller.dobController.text =
                          "${selectedDate.month}/${selectedDate.day}/${selectedDate.year}";
                    }
                  },
                ),
                SizedBox(height: 16.h),

                CustomTextField(
                  readOnly: true,
                  hintText: controller.emailController.text.isEmpty
                      ? "Add your email"
                      : controller.emailController.text,
                  prefixIcon: Icons.email_outlined,
                  controller: controller.emailController,
                ),
                SizedBox(height: 16.h),

                CustomTextField(
                  prefixIcon: Icons.phone,
                  hintText: "Add a phone number",
                  controller: controller.phoneController,
                  validator: phoneValidator,
                ),

                SizedBox(height: 16.h),

                // Update Button
                Align(
                  alignment: Alignment.centerRight,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Logout Button
                      Expanded(
                        child: CustomLogoutButton(
                          onTap: () {
                            showLogoutDialog(context, () {
                              controller.logOut();
                            });
                          },
                        ),
                      ),

                      SizedBox(width: 20.w,),

                      Expanded(
                        child: CustomButton(
                          text: "Update",
                          onPressed: () => controller.updateProfile(),
                        ),
                      ),
                    ],
                  ),
                ),



              ],
            );
          }
        }),
      ),
    );
  }

  void _showImagePicker(BuildContext context) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: AppColors.primary),
              title: const Text("Take Photo"),
              onTap: () => controller.pickImage(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo, color: AppColors.primary),
              title: const Text("Choose from Gallery"),
              onTap: () => controller.pickImage(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
  }

  String? phoneValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }

    // Regex to validate phone numbers with optional country code
    final RegExp phoneRegExp = RegExp(
      r'^\+?\d{1,3}[-.\s]?\(?\d{1,4}?\)?[-.\s]?\d{1,4}[-.\s]?\d{1,4}$',
    );

    if (!phoneRegExp.hasMatch(value)) {
      return 'Enter a valid phone number';
    }
    return null;
  }
}
