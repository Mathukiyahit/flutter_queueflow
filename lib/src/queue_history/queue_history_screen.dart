import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/spacing.dart';
import '../queue/model/service_type.dart';
import '../queue/model/queue_token.dart';
import 'controller/queue_history_controller.dart';

class QueueHistoryScreen extends StatelessWidget {
  const QueueHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(QueueHistoryController());

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'QUEUE HISTORY',
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 1.2,
                fontWeight: FontWeight.bold,
                color: AppColors.textTertiary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Completed, skipped, and cancelled tokens.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.headerGap),
            

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 70,
                    child: Text(
                      'TOKEN',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textTertiary),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'SERVICE',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textTertiary),
                    ),
                  ),
                  SizedBox(
                    width: 90,
                    child: Text(
                      'STATUS',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textTertiary),
                    ),
                  ),
                  SizedBox(
                    width: 80,
                    child: Text(
                      'WHEN',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textTertiary),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            
            Obx(() {
              final tokens = controller.historyTokens;
              if (tokens.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Text(
                      'No history yet.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: tokens.length,
                itemBuilder: (context, index) {
                  final token = tokens[index];
                  final svc = ServiceType.fromKey(token.serviceType);
                  
                  Color statusBg = AppColors.background;
                  Color statusText = AppColors.textPrimary;

                  if (token.status == TokenStatus.completed) {
                    statusBg = AppColors.completedLight;
                    statusText = AppColors.completed;
                  } else if (token.status == TokenStatus.skipped) {
                    statusBg = AppColors.skippedLight;
                    statusText = AppColors.skipped;
                  } else if (token.status == TokenStatus.cancelled) {
                    statusBg = AppColors.cancelledLight;
                    statusText = AppColors.cancelled;
                  }

                  final time = token.completedAt ?? token.createdAt;
                  final timeStr = '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: const BoxDecoration(
                      border: Border(bottom: BorderSide(color: AppColors.line)),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 70,
                          child: Text(
                            token.tokenNumber,
                            style: const TextStyle(
                              fontFamily: 'Space Mono',
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            svc.name,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                        SizedBox(
                          width: 90,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: statusBg,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                token.status.name.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: statusText,
                                  letterSpacing: 1.1,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 80,
                          child: Text(
                            timeStr,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}
