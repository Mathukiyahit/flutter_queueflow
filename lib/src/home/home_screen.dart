import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/app_colors.dart';
import '../dashboard/dashboard_screen.dart';
import '../join_queue/join_queue_screen.dart';
import '../live_queue/live_queue_screen.dart';
import '../queue_history/queue_history_screen.dart';
import 'controller/home_controller.dart';
import '../../../services/queue_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final HomeController controller = Get.put(HomeController());
    final QueueService queueService = Get.find<QueueService>();

    final List<Widget> screens = [
      const DashboardScreen(),
      const JoinQueueScreen(),
      const LiveQueueScreen(),
      const QueueHistoryScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('QueueFlow'),
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
          Obx(() {
            final isOnline = queueService.isOnline.value;
            return Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: ActionChip(
                backgroundColor: isOnline ? AppColors.servingLight : AppColors.skippedLight,
                side: BorderSide(color: isOnline ? AppColors.serving : AppColors.skipped),
                labelStyle: TextStyle(color: isOnline ? AppColors.serving : AppColors.skipped),
                avatar: CircleAvatar(
                  backgroundColor: isOnline ? AppColors.serving : AppColors.skipped,
                  radius: 4,
                ),
                label: Text(isOnline ? 'Online' : 'Offline'),
                onPressed: () => queueService.toggleOnline(),
              ),
            );
          }),
        ],
      ),
      body: Obx(() => screens[controller.selectedIndex.value]),
      bottomNavigationBar: Obx(() => BottomNavigationBar(
        currentIndex: controller.selectedIndex.value,
        onTap: controller.changeTabIndex,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline),
            activeIcon: Icon(Icons.add_circle),
            label: 'Join',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt_outlined),
            activeIcon: Icon(Icons.list_alt),
            label: 'Live',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history),
            label: 'History',
          ),
        ],
      )),
    );
  }
}
