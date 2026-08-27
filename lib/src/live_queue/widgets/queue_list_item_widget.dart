import 'package:flutter/material.dart';
import '../../../../utils/app_colors.dart';
import '../../queue/model/queue_token.dart';
import '../../queue/model/service_type.dart';

class QueueListItemWidget extends StatelessWidget {
  final QueueToken token;
  final VoidCallback? onCancel;

  const QueueListItemWidget({
    super.key,
    required this.token,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final svc = ServiceType.fromKey(token.serviceType);

    Color statusBg = AppColors.background;
    Color statusText = AppColors.textPrimary;

    switch (token.status) {
      case TokenStatus.waiting:
        statusBg = AppColors.waitingLight;
        statusText = AppColors.waiting;
        break;
      case TokenStatus.serving:
        statusBg = AppColors.servingLight;
        statusText = AppColors.serving;
        break;
      case TokenStatus.completed:
        statusBg = AppColors.completedLight;
        statusText = AppColors.completed;
        break;
      case TokenStatus.skipped:
        statusBg = AppColors.skippedLight;
        statusText = AppColors.skipped;
        break;
      case TokenStatus.cancelled:
        statusBg = AppColors.cancelledLight;
        statusText = AppColors.cancelled;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: token.isMine ? AppColors.waitingLight.withValues(alpha: 0.5) : AppColors.paper,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  token.tokenNumber,
                  style: const TextStyle(
                    fontFamily: 'Space Mono',
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                if (token.priority)
                  Text(
                    'PRIORITY',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.waiting,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Text(
              '${svc.name}${token.isMine ? ' · you' : ''}',
              style: TextStyle(
                color: token.isMine ? AppColors.textPrimary : AppColors.textSecondary,
                fontWeight: token.isMine ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: statusBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              token.status.name.toUpperCase(),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: statusText,
                letterSpacing: 1.1,
              ),
            ),
          ),
          if (token.isMine && token.status == TokenStatus.waiting && onCancel != null) ...[
            const SizedBox(width: 8),
            IconButton(
              icon: Icon(Icons.cancel, color: AppColors.skipped, size: 20),
              onPressed: onCancel,
              constraints: const BoxConstraints(),
              padding: EdgeInsets.zero,
            )
          ]
        ],
      ),
    );
  }
}
