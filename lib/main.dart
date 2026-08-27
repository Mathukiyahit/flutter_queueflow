import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'core/theme.dart';
import 'services/queue_service.dart';
import 'src/splash/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Get.putAsync(() => QueueService().init());

  runApp(const QueueFlowApp());
}

class QueueFlowApp extends StatelessWidget {
  const QueueFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'QueueFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}
