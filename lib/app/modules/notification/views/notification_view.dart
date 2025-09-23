import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:hope_connect_ai_app/app/modules/notification/views/widgets/notification_card.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/notification_controller.dart';

class NotificationView extends GetView<NotificationController> {
  const NotificationView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('NotificationView'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            NotificationCard(
              image: Container(),
              title: 'Heavy Rain Alert',
              body: 'Heavy rainfall expected in your area. Consider staying indoors and avoid low-lying areas.',
              time: '2 min ago',
            ),
            SizedBox(height: 16),
            NotificationCard(
              image: Container(),
              title: 'New Event Alert',
              body: 'A new free meal event has been added. Check your map for details.',
              time: '1 hour ago',
            ),
          ],
        ),
      ),
    );
  }
}
