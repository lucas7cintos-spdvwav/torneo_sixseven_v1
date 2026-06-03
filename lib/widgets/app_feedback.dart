import 'package:flutter/material.dart';

enum AppFeedbackType {
  success,
  error,
  info,
}

class AppFeedback {
  static void show(
    BuildContext context, {
    required String message,
    AppFeedbackType type = AppFeedbackType.info,
  }) {
    final Color color = _color(type);
    final IconData icon = _icon(type);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          elevation: 0,
          duration: const Duration(seconds: 2),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          padding: EdgeInsets.zero,
          backgroundColor: Colors.transparent,
          content: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.22),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(icon, color: Colors.white, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    message,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
  }

  static Color _color(AppFeedbackType type) {
    switch (type) {
      case AppFeedbackType.success:
        return const Color(0xFF1F9D67);
      case AppFeedbackType.error:
        return const Color(0xFFD94D4D);
      case AppFeedbackType.info:
        return const Color(0xFF2F6FDC);
    }
  }

  static IconData _icon(AppFeedbackType type) {
    switch (type) {
      case AppFeedbackType.success:
        return Icons.check_circle_outline;
      case AppFeedbackType.error:
        return Icons.error_outline;
      case AppFeedbackType.info:
        return Icons.info_outline;
    }
  }
}
