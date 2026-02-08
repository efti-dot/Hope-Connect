import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OpeningHoursWidget extends StatefulWidget {
  final bool openNow;
  final String closingTime;
  final String closingIn;
  final List<String> weekdayText;

  const OpeningHoursWidget({
    super.key,
    required this.openNow,
    required this.closingTime,
    required this.closingIn,
    required this.weekdayText,
  });

  @override
  State<OpeningHoursWidget> createState() => _OpeningHoursWidgetState();
}

class _OpeningHoursWidgetState extends State<OpeningHoursWidget> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final openColor = widget.openNow ? Colors.green : Colors.red;
    final openText = widget.openNow ? "Open Now" : "Closed";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Row
        InkWell(
          onTap: (){
            setState(() => _isExpanded = !_isExpanded);
          },
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Open status + until time
                  Row(
                    children: [
                      Text(openText,
                          style: TextStyle(
                              color: openColor,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600)),
                      SizedBox(width: 4.w),
                      Text("Until ${widget.closingTime}",
                          style: TextStyle(
                              color: Colors.black87,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    widget.closingIn,
                    style: TextStyle(color: Colors.black54, fontSize: 13.sp),
                  ),
                ],
              ),
              // Expand/collapse arrow
              InkWell(
                onTap: () {
                  setState(() => _isExpanded = !_isExpanded);
                },
                child: Icon(
                  _isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: Colors.black,
                  size: 20.sp,
                ),
              )
            ],
          ),
        ),

        // Expanded content
        if (_isExpanded) ...[
          Divider(height: 20.h),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: widget.weekdayText
                .map(
                  (day) => Padding(
                padding: EdgeInsets.symmetric(vertical: 2.h),
                child: Text(
                  day,
                  style: TextStyle(color: Colors.black87, fontSize: 13.sp),
                ),
              ),
            )
                .toList(),
          )
        ]
      ],
    );
  }
}


