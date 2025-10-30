import 'package:flutter/material.dart';
import '../../controllers/notification_controller.dart'; // Assuming NotificationItem is defined here

class AlertCard extends StatelessWidget {
  final AlertItem notification;
  final String time;

  const AlertCard({
    super.key,
    required this.notification,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    // Customize icon based on severity
    IconData icon;
    Color iconColor;
    switch (notification.severity.toLowerCase()) {
      case 'minor':
        icon = Icons.info_outline;
        iconColor = Colors.blueAccent;
        break;
      case 'moderate':
        icon = Icons.warning_amber_rounded;
        iconColor = Colors.orangeAccent;
        break;
      case 'severe':
        icon = Icons.error_outline;
        iconColor = Colors.redAccent;
        break;
      default:
        icon = Icons.notifications;
        iconColor = Colors.grey;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Alert icon container
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF9F3EB),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 28,
            ),
          ),
          const SizedBox(width: 12),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Headline + Badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        notification.headline,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF3C3C3C),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: iconColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        notification.severity,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                Text(
                  notification.description,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: Color(0xFF4A4A4A),
                  ),
                ),
                if (notification.instruction.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Instruction: ${notification.instruction}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.blueGrey,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
                if (notification.area.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Area: ${notification.area}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.blueGrey,
                    ),
                  ),
                ],
                const SizedBox(height: 8),

                Text(
                  time,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}