import 'package:get/get.dart';
import '../../../services/queue_service.dart';
import '../../queue/model/queue_token.dart';

class QueueHistoryController extends GetxController {
  final QueueService _queueService = Get.find<QueueService>();

  List<QueueToken> get historyTokens {
    final tokens = _queueService.tokens.where((t) {
      return t.status == TokenStatus.completed || 
             t.status == TokenStatus.skipped || 
             t.status == TokenStatus.cancelled;
    }).toList();

    tokens.sort((a, b) {
      final aTime = a.completedAt ?? a.createdAt;
      final bTime = b.completedAt ?? b.createdAt;
      return bTime.compareTo(aTime);
    });

    return tokens;
  }
}
