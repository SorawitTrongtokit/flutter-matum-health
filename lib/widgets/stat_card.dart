import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StatCard extends StatelessWidget {
  final String value;
  final String label;
  final String? emoji;
  final Gradient? gradient;

  const StatCard({
    super.key,
    required this.value,
    required this.label,
    this.emoji,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    const defaultGradient = LinearGradient(
      colors: [AppTheme.teal500, AppTheme.teal600],
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ShaderMask(
            shaderCallback: (bounds) =>
                (gradient ?? defaultGradient).createShader(bounds),
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${emoji != null ? '$emoji ' : ''}$label',
            style: const TextStyle(
              fontSize: 13,
              color: AppTheme.slate500,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
