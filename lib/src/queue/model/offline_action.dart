
import 'service_type.dart';

enum ActionType { joinQueue, cancelToken, skipToken, advanceQueue }

class OfflineAction {
  final String id;
  final ActionType type;
  final ServiceTypeKey? serviceType;
  final String? targetId;
  final DateTime timestamp;

  OfflineAction({
    required this.id,
    required this.type,
    this.serviceType,
    this.targetId,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'serviceType': serviceType?.name,
      'targetId': targetId,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory OfflineAction.fromJson(Map<String, dynamic> json) {
    return OfflineAction(
      id: json['id'],
      type: ActionType.values.firstWhere((e) => e.name == json['type']),
      serviceType: json['serviceType'] != null
          ? ServiceTypeKey.values.firstWhere((e) => e.name == json['serviceType'])
          : null,
      targetId: json['targetId'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}
