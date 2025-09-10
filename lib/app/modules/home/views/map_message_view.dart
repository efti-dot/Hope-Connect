import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapMessageView extends StatelessWidget {
  const MapMessageView({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200.w,
      height: 150.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.w),
        color: Colors.grey[200],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10.w),
        child: Stack(
          children: [
            // Map widget
            GoogleMap(
              initialCameraPosition: const CameraPosition(
                target: LatLng(23.7935, 90.409972), // Mahakhali
                zoom: 16,
              ),
              markers: {
                const Marker(
                  markerId: MarkerId("mahakhali"),
                  position: LatLng(23.7935, 90.409972),
                ),
              },
              zoomControlsEnabled: false,
              myLocationButtonEnabled: false,
              scrollGesturesEnabled: false,
              rotateGesturesEnabled: false,
              tiltGesturesEnabled: false,
              zoomGesturesEnabled: false,
              mapToolbarEnabled: false,
              liteModeEnabled: true, // lighter version of map
            ),

            // Expand icon
            Positioned(
              top: 5.h,
              right: 5.w,
              child: InkWell(
                onTap: () {
                  // You can launch Google Maps externally here if you want
                },
                child: Icon(
                  Icons.open_in_full,
                  color: Colors.black,
                  size: 20.w,
                ),
              ),
            ),

            // Text hint
            Positioned(
              bottom: 5.h,
              left: 5.w,
              child: Text(
                'Click to open in Google Maps',
                style: GoogleFonts.poppins(
                  fontSize: 10.sp,
                  color: Colors.white,
                  backgroundColor: Colors.black54,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
