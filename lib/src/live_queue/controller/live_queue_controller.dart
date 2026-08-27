import 'package:get/get.dart';
import '../../../services/queue_service.dart';
import '../../queue/model/queue_token.dart';

class LiveQueueController extends GetxController {
  final QueueService queueService = Get.find<QueueService>();

  final RxString activeFilter = 'ALL'.obs;
  final RxString searchQuery = ''.obs;

  final List<String> filters = ['ALL', 'WAITING', 'SERVING', 'COMPLETED', 'SKIPPED', 'CANCELLED'];

  void setFilter(String filter) {
    activeFilter.value = filter;
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
  }

  List<QueueToken> get filteredTokens {
    var tokens = queueService.tokens.toList();

    tokens.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    
    if (activeFilter.value != 'ALL') {
      final statusEnum = TokenStatus.values.firstWhere((e) => e.name.toUpperCase() == activeFilter.value);
      tokens = tokens.where((t) => t.status == statusEnum).toList();
    }

    if (searchQuery.value.isNotEmpty) {
      final query = searchQuery.value.toLowerCase();
      tokens = tokens.where((t) => t.tokenNumber.toLowerCase().contains(query)).toList();
    }

    return tokens;
  }
}
