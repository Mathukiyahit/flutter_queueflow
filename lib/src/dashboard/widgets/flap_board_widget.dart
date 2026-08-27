import 'package:flutter/material.dart';
import '../../../../utils/app_colors.dart';

class FlapBoardWidget extends StatelessWidget {
  final String label;
  final String value;
  final bool isServing;
  final bool isMine;

  const FlapBoardWidget({
    super.key,
    required this.label,
    required this.value,
    this.isServing = false,
    this.isMine = false,
  });

  @override
  Widget build(BuildContext context) {
    Color borderColor = AppColors.line;
    Color valueColor = AppColors.textPrimary;
    Color bgColor = AppColors.background;

    if (isServing) {
      borderColor = AppColors.primary;
      valueColor = AppColors.primary;
      bgColor = AppColors.primaryLight;
    } else if (isMine) {
      borderColor = AppColors.waiting;
      valueColor = AppColors.waiting;
      bgColor = AppColors.waitingLight;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 1.2,
              fontWeight: FontWeight.bold,
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: animation,
                  child: child,
                ),
              );
            },
            child: Text(
              value,
              key: ValueKey<String>(value),
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
