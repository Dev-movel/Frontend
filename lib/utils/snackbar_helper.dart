import 'package:flutter/material.dart';
import '../main.dart';

void showAppSnackBar(
  String message, {
  bool isError = false,
  bool isWarning = false,
}) {
  final messenger = scaffoldMessengerKey.currentState;
  if (messenger == null) return;

  Color bg;
  IconData icon;
  if (isError) {
    bg = const Color(0xFFD32F2F);
    icon = Icons.error_outline;
  } else if (isWarning) {
    bg = Colors.orange.shade700;
    icon = Icons.warning_amber_outlined;
  } else {
    bg = const Color(0xFF2D7A1F);
    icon = Icons.check_circle_outline;
  }

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(message, style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
        backgroundColor: bg,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 3),
      ),
    );
}
