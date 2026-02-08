import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../controllers/notification_controller.dart';

class AlertCard extends StatefulWidget {
  final AlertItem notification;
  final String time;

  const AlertCard({
    super.key,
    required this.notification,
    required this.time,
  });

  @override
  State<AlertCard> createState() => _AlertCardState();
}

class _AlertCardState extends State<AlertCard>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _controller;
  late Animation<double> _heightAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _heightAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleExpand() {
    setState(() {
      _isExpanded = !_isExpanded;
      _isExpanded ? _controller.forward() : _controller.reverse();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Severity styling
    Color badgeColor;
    Color iconColor;
    IconData icon;

    switch (widget.notification.severity.toLowerCase()) {
      case 'minor':
        badgeColor = Colors.blueAccent;
        iconColor = Colors.blueAccent;
        icon = Icons.info_outline;
        break;
      case 'moderate':
        badgeColor = Colors.orangeAccent;
        iconColor = Colors.orangeAccent;
        icon = Icons.warning_amber_rounded;
        break;
      case 'severe':
        badgeColor = Colors.redAccent;
        iconColor = Colors.redAccent;
        icon = Icons.error_outline;
        break;
      default:
        badgeColor = Colors.grey;
        iconColor = Colors.grey;
        icon = Icons.notifications_outlined;
    }

    return GestureDetector(
      onTap: _toggleExpand,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        margin: EdgeInsets.only(bottom: 14.h, left: 0, right: 0),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: const Color.fromRGBO(0, 0, 0, 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Icon + Headline + Badge
            Row(
              children: [

                Text(
                  widget.time,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    widget.notification.severity.toUpperCase(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(icon, color: iconColor, size: 26.sp),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              widget.notification.headline,
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF2D2D2D),
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(width: 8.w),

                        ],
                      ),
                      SizedBox(height: 8.h),

                      // One-line description (always visible)
                      Visibility(
                        visible: !_isExpanded,
                        child: Text(
                          widget.notification.description,
                          style: TextStyle(
                            fontSize: 13.sp,
                            height: 1.5,
                            color: const Color(0xFF4A4A4A),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      SizedBox(height: 8.h),

                      // Time + Read More (bottom row)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Spacer(),
                          Text(
                            _isExpanded ? "Read less" : "Read more",
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: badgeColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(width: 4.w),
                          AnimatedRotation(
                            turns: _isExpanded ? 0.5 : 0,
                            duration: const Duration(milliseconds: 300),
                            child: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 20.sp,
                              color: badgeColor,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 8.h),
                    ],
                  ),
                ),
              ],
            ),

            // Expanded Full Content
            SizeTransition(
              sizeFactor: _heightAnimation,
              child: Padding(
                padding: EdgeInsets.only(top: 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Divider(height: 1, thickness: 0.5, color: Color(0xFFE0E0E0)),

                    SizedBox(height: 14.h),

                    // Full Description
                    Text(
                      widget.notification.description,
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        height: 1.6,
                        color: const Color(0xFF333333),
                      ),
                    ),

                    // Instruction
                    if (widget.notification.instruction.isNotEmpty) ...[
                      SizedBox(height: 14.h),
                      Text(
                        "Instruction:",
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: badgeColor,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        widget.notification.instruction,
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          height: 1.6,
                          color: const Color(0xFF444444),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],

                    // Area
                    if (widget.notification.area.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.only(top: 14.h),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.location_on_outlined,
                                size: 17.sp, color: Colors.grey.shade700),
                            SizedBox(width: 6.w),
                            Expanded(
                              child: Text(
                                "Area: ${widget.notification.area}",
                                style: TextStyle(
                                  fontSize: 13.5.sp,
                                  color: Colors.grey.shade800,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}