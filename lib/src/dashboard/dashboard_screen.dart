import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/spacing.dart';
import '../queue/model/queue_token.dart';
import 'controller/dashboard_controller.dart';
import 'widgets/flap_board_widget.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DashboardController());

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSection(
              title: 'Now serving',
              subtitle: 'Live status board — updates automatically as the queue moves.',
              child: Obx(() {

                final serving = controller.currentServing;
                final myToken = controller.myActiveToken;
                
                return LayoutBuilder(
                  builder: (context, constraints) {
                    final isTablet = constraints.maxWidth > 600;
                    final crossAxisCount = isTablet ? 4 : 2;
                    return GridView.count(
                      crossAxisCount: crossAxisCount,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.5,
                      children: [
                        FlapBoardWidget(
                          label: 'Current token',
                          value: serving?.tokenNumber ?? '—',
                          isServing: true,
                        ),
                        FlapBoardWidget(
                          label: 'Your token',
                          value: myToken?.tokenNumber ?? '—',
                          isMine: true,
                        ),
                        FlapBoardWidget(
                          label: 'People before you',
                          value: myToken != null && myToken.status == TokenStatus.waiting 
                              ? controller.peopleAhead.toString() 
                              : '—',
                        ),
                        FlapBoardWidget(
                          label: 'Est. wait',
                          value: myToken != null && myToken.status == TokenStatus.waiting
                              ? '${controller.estimatedWait} min'
                              : '—',
                        ),
                      ],
                    );
                  }
                );
              }),
            ),
            const SizedBox(height: AppSpacing.denseSectionGap),
            _buildSection(
              title: 'Your status',
              subtitle: 'Current status in the queue.',
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Obx(() {
                    final myToken = controller.myActiveToken;
                    if (myToken == null) {
                      return Text(
                        "You haven't joined a queue yet — go to Join Queue to take a token.",
                        style: TextStyle(color: AppColors.textSecondary),
                      );
                    } else if (myToken.status == TokenStatus.waiting) {
                      return RichText(
                        text: TextSpan(
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                          children: [
                            const TextSpan(text: 'Token '),
                            TextSpan(text: myToken.tokenNumber, style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                            TextSpan(text: ' — WAITING · ${controller.peopleAhead} people ahead · est. ${controller.estimatedWait} min'),
                          ],
                        ),
                      );
                    } else if (myToken.status == TokenStatus.serving) {
                      return RichText(
                        text: TextSpan(
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                          children: [
                            const TextSpan(text: 'Token '),
                            TextSpan(text: myToken.tokenNumber, style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                            const TextSpan(text: ' is being served right now.'),
                          ],
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  }),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.denseSectionGap),
            _buildSection(
              title: 'Queue snapshot',
              subtitle: 'Last updated —',
              child: Obx(() {
                return Row(
                  children: [
                    Expanded(
                      child: FlapBoardWidget(
                        label: 'Waiting',
                        value: controller.totalWaiting.toString(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: FlapBoardWidget(
                        label: 'Priority',
                        value: controller.priorityWaiting.toString(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: FlapBoardWidget(
                        label: 'Completed',
                        value: controller.completedToday.toString(),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required String subtitle, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: TextStyle(
            fontSize: 12,
            letterSpacing: 1.2,
            fontWeight: FontWeight.bold,
            color: AppColors.textTertiary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.headerGap),
        child,
      ],
    );
  }
}
