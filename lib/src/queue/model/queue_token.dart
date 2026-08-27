import 'service_type.dart';

enum TokenStatus { waiting, serving, completed, skipped, cancelled }

class QueueToken {
  final String id;
  final String tokenNumber;
  final ServiceTypeKey serviceType;
  final bool priority;
  TokenStatus status;
  final DateTime createdAt;
  DateTime? calledAt;
  DateTime? completedAt;
  final bool isMine;

  QueueToken({
    required this.id,
    required this.tokenNumber,
    required this.serviceType,
    required this.priority,
    required this.status,
    required this.createdAt,
    this.calledAt,
    this.completedAt,
    this.isMine = false,
  });

  QueueToken copyWith({
    String? id,
    String? tokenNumber,
    ServiceTypeKey? serviceType,
    bool? priority,
    TokenStatus? status,
    DateTime? createdAt,
    DateTime? calledAt,
    DateTime? completedAt,
    bool? isMine,
  }) {
    return QueueToken(
      id: id ?? this.id,
      tokenNumber: tokenNumber ?? this.tokenNumber,
      serviceType: serviceType ?? this.serviceType,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      calledAt: calledAt ?? this.calledAt,
      completedAt: completedAt ?? this.completedAt,
      isMine: isMine ?? this.isMine,
    );
  }


  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tokenNumber': tokenNumber,
      'serviceType': serviceType.name,
      'priority': priority,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'calledAt': calledAt?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'isMine': isMine,
    };
  }

  factory QueueToken.fromJson(Map<String, dynamic> json) {
    return QueueToken(
      id: json['id'],
      tokenNumber: json['tokenNumber'],
      serviceType: ServiceTypeKey.values.firstWhere(
        (e) => e.name == json['serviceType'],
        orElse: () => ServiceTypeKey.general,
      ),
      priority: json['priority'] ?? false,
      status: TokenStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => TokenStatus.waiting,
      ),
      createdAt: DateTime.parse(json['createdAt']),
      calledAt: json['calledAt'] != null ? DateTime.parse(json['calledAt']) : null,
      completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt']) : null,
      isMine: json['isMine'] ?? false,
    );
  }
}
