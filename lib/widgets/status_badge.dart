import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum BadgeType { success, danger, warning, gray, info }

class StatusBadge extends StatelessWidget {
  final String text;
  final BadgeType type;

  const StatusBadge({
    super.key,
    required this.text,
    this.type = BadgeType.gray,
  });

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (type) {
      BadgeType.success => (
          const Color(0xFFDCFCE7),
          AppTheme.green500,
        ),
      BadgeType.danger => (
          const Color(0xFFFEE2E2),
          AppTheme.red500,
        ),
      BadgeType.warning => (
          const Color(0xFFFEF9C3),
          const Color(0xFFA16207),
        ),
      BadgeType.info => (
          const Color(0xFFDBEAFE),
          AppTheme.blue500,
        ),
      BadgeType.gray => (
          AppTheme.slate100,
          AppTheme.slate600,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}
