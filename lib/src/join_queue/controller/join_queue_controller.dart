import 'package:get/get.dart';
import '../../../services/queue_service.dart';
import '../../queue/model/queue_token.dart';
import '../../queue/model/service_type.dart';
import '../../home/controller/home_controller.dart';
import 'package:flutter/material.dart';

class JoinQueueController extends GetxController {
  final QueueService _queueService = Get.find<QueueService>();
  
  final Rx<ServiceTypeKey?> selectedService = Rx<ServiceTypeKey?>(null);

  void selectService(ServiceTypeKey key) {
    selectedService.value = key;
  }

  bool get canJoin => selectedService.value != null;

  String get previewText {
    final selected = selectedService.value;
    if (selected == null) {
      return 'Select a service to preview your position — a What If? check before you commit.';
    }
    
    final svc = ServiceType.fromKey(selected);
    

    final mockToken = QueueToken(
      id: '__preview__',
      tokenNumber: 'PREVIEW',
      serviceType: selected,
      priority: selected == ServiceTypeKey.priority,
      status: TokenStatus.waiting,
      createdAt: DateTime.now().add(const Duration(milliseconds: 1)),
    );
    
    final simulatedList = [..._queueService.tokens, mockToken];
    final order = _queueService.simulateServeOrder(simulatedList);
    
    final idx = order.indexWhere((t) => t.id == '__preview__');
    if (idx == -1) return '';
    
    int mins = 0;
    for (int i = 0; i < idx; i++) {
      mins += ServiceType.fromKey(order[i].serviceType).averageWaitMinutes;
    }
    if (_queueService.currentServingId != null) {
      final currentToken = _queueService.getToken(_queueService.currentServingId!);
      if (currentToken != null) {
        mins += (ServiceType.fromKey(currentToken.serviceType).averageWaitMinutes / 2).ceil();
      }
    }
    
    return 'If you join ${svc.name} now: you\'d be #${idx + 1} in the effective serve order, roughly $mins min estimated wait, with $idx people ahead of you.';
  }

  void joinQueue() {
    if (selectedService.value != null) {
      _queueService.joinQueue(selectedService.value!);
      selectedService.value = null;
      

      Get.find<HomeController>().changeTabIndex(0);
    } else {
      Get.snackbar(
        'Error',
        'Please select an option to join the queue.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }
  }
}
