import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/spacing.dart';
import 'controller/live_queue_controller.dart';
import 'widgets/queue_list_item_widget.dart';

class LiveQueueScreen extends StatelessWidget {
  const LiveQueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LiveQueueController());

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSection(
              title: 'Simulation Controls',
              subtitle: 'Stand-in for admin flow — advances the real queue.',
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () => controller.queueService.advanceQueue(),
                            icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                            label: const Text('NEXT'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => controller.queueService.skipCurrent(),
                            icon: Icon(Icons.skip_next_rounded, size: 18, color: AppColors.skipped),
                            label: Text('SKIP', style: TextStyle(color: AppColors.skipped)),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: AppColors.skipped),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                          ),
                          Obx(() {
                            return FilterChip(
                              label: const Text('Auto-advance (4s)'),
                              selected: controller.queueService.isAutoAdvanceEnabled.value,
                              onSelected: (val) => controller.queueService.toggleAutoAdvance(val),
                              selectedColor: AppColors.primaryLight,
                              checkmarkColor: AppColors.primary,
                            );
                          }),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(),
                      Text(
                        'Algorithm: Priority tokens jump ahead, but after 2 priority tokens are served back-to-back, '
                        'a general token is picked to prevent starvation.',
                        style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            _buildSection(
              title: 'Live Queue',
              subtitle: 'Search and filter active and past tokens.',
              child: Column(
                children: [
                  TextField(
                    onChanged: controller.setSearchQuery,
                    decoration: InputDecoration(
                      hintText: 'Search token number...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: AppColors.paper,
                      contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.line),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.line),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.primary),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 40,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: controller.filters.length,
                      separatorBuilder: (context, index) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final filter = controller.filters[index];
                        return Obx(() {
                          final isSelected = controller.activeFilter.value == filter;
                          return ChoiceChip(
                            label: Text(
                              filter,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                              ),
                            ),
                            selected: isSelected,
                            onSelected: (val) {
                              if (val) controller.setFilter(filter);
                            },
                            backgroundColor: AppColors.paper,
                            selectedColor: AppColors.primaryLight,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(color: isSelected ? AppColors.primary : AppColors.line),
                            ),
                            showCheckmark: false,
                          );
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Obx(() {
                    final tokens = controller.filteredTokens;
                    if (tokens.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: Text(
                            'No tokens match this view.',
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
                        return TweenAnimationBuilder<double>(
                          key: ValueKey(token.id),
                          duration: const Duration(milliseconds: 300),
                          tween: Tween<double>(begin: 0, end: 1),
                          builder: (context, value, child) {
                            return Opacity(
                              opacity: value,
                              child: Transform.translate(
                                offset: Offset(0, 20 * (1 - value)),
                                child: child,
                              ),
                            );
                          },
                          child: QueueListItemWidget(
                            token: token,
                            onCancel: () {

                            Get.dialog(
                              Dialog(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                backgroundColor: AppColors.paper,
                                child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: AppColors.skipped.withOpacity(0.1),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.warning_amber_rounded,
                                          color: AppColors.skipped,
                                          size: 32,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'Cancel Token',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        'Are you sure you want to cancel token ${token.tokenNumber}?',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: AppColors.textSecondary,
                                          height: 1.5,
                                        ),
                                      ),
                                      const SizedBox(height: 24),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: OutlinedButton(
                                              onPressed: () => Get.back(),
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor: AppColors.textPrimary,
                                                side: const BorderSide(color: AppColors.line),
                                              ),
                                              child: const Text('Keep it'),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: ElevatedButton(
                                              onPressed: () {
                                                controller.queueService.cancelToken(token.id);
                                                Get.back();
                                              },
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: AppColors.skipped,
                                                foregroundColor: Colors.white,
                                              ),
                                              child: const Text('Cancel it'),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        );
                      },
                    );
                  }),
                ],
              ),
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
