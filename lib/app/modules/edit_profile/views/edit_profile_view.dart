import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hope_connect_ai_app/app/modules/edit_profile/views/widgets/custom_country_code_picker.dart';
import 'package:hope_connect_ai_app/app/modules/edit_profile/views/widgets/custom_logout_button.dart';
import 'package:hope_connect_ai_app/app/modules/edit_profile/views/widgets/custom_text_field.dart';
import 'package:hope_connect_ai_app/app/modules/edit_profile/views/widgets/logout_dialog.dart';
import '../controllers/edit_profile_controller.dart';

class EditProfileView extends GetView<EditProfileController> {
  const EditProfileView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final nameController = TextEditingController(text: "Albert Flores");
    final dobController = TextEditingController(text: "01/01/1988");
    final emailController = TextEditingController(
      text: "albertflores@mail.com",
    );
    final phoneController = TextEditingController(text: "(308) 555-0121");

    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Profile"),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(left: 26.w, right: 26.w),
        child: Column(
          children: [
            // Profile Image
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 50.r,
                    backgroundImage: AssetImage(
                      "assets/images/profile.jpg",
                    ), // replace with network if needed
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: CircleAvatar(
                      backgroundColor: Colors.blue,
                      radius: 18,
                      child: Icon(Icons.edit, color: Colors.white, size: 18),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),

            // Fields
            CustomTextField(
              hintText: "Albert Flores",
              prefixIcon: Icons.person_2_outlined,
              controller: nameController,
            ),
            SizedBox(height: 16.h),

            CustomTextField(
              hintText: "01/01/1988",
              prefixIcon: Icons.calendar_month_outlined,
              controller: dobController,
              readOnly: true,
              onTap: () {
                // show date picker logic
              },
            ),
            SizedBox(height: 16.h),

            CustomTextField(
              hintText: "albertflores@mail.com",
              prefixIcon: Icons.email_outlined,
              controller: emailController,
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
                    hintText: "(308) 555-0121",
                    controller: phoneController,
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
          ],
        ),
      ),
    );
  }
}
