import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/calculations.dart';

class AgeGroupBadge extends StatelessWidget {
  final String ageGroup;

  const AgeGroupBadge({super.key, required this.ageGroup});

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.ageGroupColor(ageGroup);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        getAgeGroupLabel(ageGroup),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
