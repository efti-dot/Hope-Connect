import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_colors.dart';
import 'package:hope_connect_ai_app/app/modules/edit_profile/views/widgets/custom_country_code_picker.dart';
import 'package:hope_connect_ai_app/app/modules/edit_profile/views/widgets/custom_logout_button.dart';
import 'package:hope_connect_ai_app/app/modules/edit_profile/views/widgets/custom_text_field.dart';
import 'package:hope_connect_ai_app/app/modules/edit_profile/views/widgets/logout_dialog.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_constants.dart';
import '../../auth/views/widgets/custom_button.dart';
import '../controllers/edit_profile_controller.dart';

class EditProfileView extends GetView<EditProfileController> {
  const EditProfileView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        leading: Icon(Icons.arrow_back_ios_new),
        backgroundColor: AppColors.background,
        centerTitle: true,
        title: Text('Edit Profile', style: GoogleFonts.poppins(
          fontSize: 18.sp,
          fontWeight: FontWeight.w600,

        ),),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: controller.formKey,
          child: Column(
            children: [
              // Profile picture
              Center(
                child: Stack(
                  children: [
                    Obx(() => CircleAvatar(
                      radius: 50,
                      backgroundImage: controller.pickedImage.value != null
                          ? FileImage(File(controller.pickedImage.value!.path)) as ImageProvider
                          : controller.userProfileResponse.value?.profilePicture != null
                          ? NetworkImage('http://86.38.204.185${controller.userProfileResponse.value!.profilePicture!}')
                          : const AssetImage('assets/images/profile_pic.png'),
                    )),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: () => _showImagePicker(context),
                        child: const CircleAvatar(
                          radius: 16,
                          backgroundColor: Colors.white,
                          child: Icon(Icons.edit, size: 18, color: Colors.black),
                        ),
                      ),
                    )
                  ],
                ),
              ),

              const SizedBox(height: 12),
              Text('controller.nameController.text', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text('controller.emailController.text', style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Text('Verification succeed', style: TextStyle(color: Colors.green)),
                  SizedBox(width: 5),
                  Icon(Icons.verified, size: 18, color: Colors.green)
                ],
              ),
              const SizedBox(height: 30),

              // Form Fields
              _buildTextField(label: "Name", controller: controller.nameController),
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
              _buildTextField(label: "Gender", controller: controller.genderController),

              const SizedBox(height: 30),

              // Save Button
              SizedBox(
                width: 180.w,
                child: Obx(() {
                  return CustomButton(
                    radius: 8.r,
                    onPressed: () => controller.updateProfile(),
                    text: controller.isUpdating.value ? 'Saving...' : 'Save',
                  );
                },)
              ),
            ],
          ),
        )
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

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
    VoidCallback? onTap,
    IconData? suffixIcon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        readOnly: readOnly,
        onTap: onTap,
        validator: (value) => value == null || value.isEmpty ? 'Please enter $label' : null,
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: suffixIcon != null ? Icon(suffixIcon) : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }
}
