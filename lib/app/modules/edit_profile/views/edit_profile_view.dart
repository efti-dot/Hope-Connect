import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_colors.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/custom_button.dart';
import 'package:hope_connect_ai_app/app/modules/edit_profile/views/widgets/custom_country_code_picker.dart';
import 'package:hope_connect_ai_app/app/modules/edit_profile/views/widgets/custom_logout_button.dart';
import 'package:hope_connect_ai_app/app/modules/edit_profile/views/widgets/custom_text_field.dart';
import 'package:hope_connect_ai_app/app/modules/edit_profile/views/widgets/logout_dialog.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_constants.dart';
import '../controllers/edit_profile_controller.dart';

class EditProfileView extends GetView<EditProfileController> {
  const EditProfileView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Binding TextEditingControllers to the controller's observables
    final nameController = TextEditingController(text: controller.name.value);
    final dobController = TextEditingController(text: controller.dob.value);
    final emailController = TextEditingController(text: controller.email.value);
    final phoneController = TextEditingController(text: controller.phoneNumber.value);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text("Edit Profile"),
        centerTitle: false,
        elevation: 0,
      ),
      backgroundColor: AppColors.background,
      body: Obx(() {
        return SingleChildScrollView(
          padding: EdgeInsets.only(left: 26.w, right: 26.w),
          child: Column(
            children: [
              // Profile Image
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 42.r,
                      backgroundColor: Colors.grey[300],
                      backgroundImage: controller.pickedImage.value != null
                          ? FileImage(File(controller.pickedImage.value!.path))
                          : (controller.userProfileResponse.value?.profilePicture != null
                          ? NetworkImage(controller.userProfileResponse.value!.profilePicture!)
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

                hintText: "Add a name",
                prefixIcon: Icons.person_2_outlined,
                controller: nameController,
                //validator: (value) => value?.isEmpty ?? true ? 'Name is required' : null,
              ),
              SizedBox(height: 16.h),

              CustomTextField(
                hintText: 'Add your date of barth',
                prefixIcon: Icons.calendar_month_outlined,
                controller: dobController,
                readOnly: true,
                onTap: () async {
                  // Date picker logic
                  DateTime? selectedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                  );
                  if (selectedDate != null) {
                    // Update the date of birth in controller
                    controller.dob.value = "${selectedDate.month}/${selectedDate.day}/${selectedDate.year}";
                    dobController.text = controller.dob.value; // Update the text controller
                  }
                },
              ),
              SizedBox(height: 16.h),

              CustomTextField(
                hintText: '',
                prefixIcon: Icons.email_outlined,
                controller: emailController,

                //validator: (value) => value?.isEmpty ?? true ? 'Email is required' : null,
              ),
              SizedBox(height: 16.h),

              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: CustomCountryPickerField(
                      initialSelection: 'US',
                      favorite: const ['+1', 'US'],
                      onChanged: (country) {
                        // handle changes
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 4,
                    child: CustomTextField(
                      hintText: "Add a phone number",
                      controller: phoneController,
                      //validator: (value) => value?.isEmpty ?? true ? 'Phone number is required' : null,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 16.h),
              // Logout Button
              CustomLogoutButton(
                onTap: () {
                  showLogoutDialog(context, () {
                    controller.logOut();
                  });
                },
              ),
              
              SizedBox(height: 16.h,),
              CustomButton(text: "Update", onPressed: (){})
            ],
          ),
        );
      },)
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
}
