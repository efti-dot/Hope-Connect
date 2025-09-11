import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/modules/edit_profile/views/widgets/custom_button.dart';
import 'package:hope_connect_ai_app/app/modules/edit_profile/views/widgets/custom_country_code_picker.dart';
import 'package:hope_connect_ai_app/app/modules/edit_profile/views/widgets/custom_text_field.dart';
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
                  const CircleAvatar(
                    radius: 50,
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
            const SizedBox(height: 20),

            // Fields
            CustomTextField(
              hintText: "Albert Flores",
              prefixIcon: Icons.person,
              controller: nameController,
            ),
            const SizedBox(height: 16),

            CustomTextField(
              hintText: "01/01/1988",
              prefixIcon: Icons.calendar_today,
              controller: dobController,
              readOnly: true,
              onTap: () {
                // show date picker logic
              },
            ),
            const SizedBox(height: 16),

            CustomTextField(
              hintText: "albertflores@mail.com",
              prefixIcon: Icons.email,
              controller: emailController,
            ),
            const SizedBox(height: 16),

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


            const SizedBox(height: 32),

            // Logout Button
            CustomButton(
              text: "Log Out",
              color: Colors.red,
              textColor: Colors.red,
              icon: Icons.logout,
              onTap: () => controller.logout(),
            ),
          ],
        ),
      ),
    );
  }
}
