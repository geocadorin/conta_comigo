class ServiceItemModel {
  const ServiceItemModel({
    required this.id,
    required this.name,
    required this.isActive,
    required this.sortOrder,
  });

  final String id;
  final String name;
  final bool isActive;
  final int sortOrder;

  factory ServiceItemModel.fromMap(Map<String, dynamic> map) {
    return ServiceItemModel(
      id: map['id'] as String,
      name: map['name'] as String,
      isActive: map['is_active'] as bool,
      sortOrder: (map['sort_order'] as num).toInt(),
    );
  }
}
