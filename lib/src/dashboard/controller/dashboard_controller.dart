import 'package:get/get.dart';
import '../../../services/queue_service.dart';
import '../../queue/model/queue_token.dart';

class DashboardController extends GetxController {
  final QueueService _queueService = Get.find<QueueService>();

  QueueToken? get currentServing {
    if (_queueService.currentServingId == null) return null;
    return _queueService.getToken(_queueService.currentServingId!);
  }

  QueueToken? get myActiveToken {
    return _queueService.tokens.firstWhereOrNull(
      (t) => t.isMine && (t.status == TokenStatus.waiting || t.status == TokenStatus.serving)
    );
  }

  int get peopleAhead {
    final mine = myActiveToken;
    if (mine == null || mine.status != TokenStatus.waiting) return 0;
    return _queueService.peopleAhead(mine.id);
  }

  int get estimatedWait {
    final mine = myActiveToken;
    if (mine == null || mine.status != TokenStatus.waiting) return 0;
    return _queueService.estimateWaitMinutes(mine.id);
  }

  int get totalWaiting => _queueService.tokens.where((t) => t.status == TokenStatus.waiting).length;
  
  int get priorityWaiting => _queueService.tokens.where((t) => t.status == TokenStatus.waiting && t.priority).length;
  
  int get completedToday => _queueService.tokens.where((t) => t.status == TokenStatus.completed).length;

  String get lastUpdated => DateTime.now().toLocal().toString().split('.')[0];
}
