enum ServiceTypeKey { general, priority, payments, documents }

class ServiceType {
  final ServiceTypeKey key;
  final String name;
  final String prefix;
  final int averageWaitMinutes;
  final String description;

  const ServiceType({
    required this.key,
    required this.name,
    required this.prefix,
    required this.averageWaitMinutes,
    required this.description,
  });

  static const List<ServiceType> values = [
    ServiceType(
      key: ServiceTypeKey.general,
      name: 'General',
      prefix: 'A',
      averageWaitMinutes: 5,
      description: 'Standard walk-in service',
    ),
    ServiceType(
      key: ServiceTypeKey.priority,
      name: 'Priority',
      prefix: 'P',
      averageWaitMinutes: 4,
      description: 'Elderly, pregnant, urgent cases',
    ),
    ServiceType(
      key: ServiceTypeKey.payments,
      name: 'Payments',
      prefix: 'B',
      averageWaitMinutes: 8,
      description: 'Bill & counter payments',
    ),
    ServiceType(
      key: ServiceTypeKey.documents,
      name: 'Documents',
      prefix: 'D',
      averageWaitMinutes: 6,
      description: 'Forms, verification, printing',
    ),
  ];

  static ServiceType fromKey(ServiceTypeKey key) {
    return values.firstWhere((s) => s.key == key);
  }
}
