import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:country_code_picker/country_code_picker.dart';

class CustomCountryPickerField extends StatelessWidget {
  final String initialSelection;
  final List<String>? favorite;
  final Function(CountryCode)? onChanged;

  const CustomCountryPickerField({
    Key? key,
    required this.initialSelection,
    this.favorite,
    this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black54), // solid visible border
      ),
      padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 4.w),
      child: CountryCodePicker(
        initialSelection: initialSelection,
        hideMainText: true,
        showDropDownButton: false,
        onChanged: onChanged,
        builder: (country) {
          return FittedBox(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "${country!.dialCode} ${country.code}",
                    style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w400,
                      fontSize: 16.sp,
                      color: const Color(0xFF0B0B0B),
                    ),
                  ),
                  const Icon(Icons.arrow_drop_down, color: Color(0xFF0B0B0B)),
                ],
              ),
            ),
          );
        },
      ),
    );

  }
}
