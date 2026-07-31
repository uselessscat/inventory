class Inventory {
  const Inventory({
    required this.id,
    required this.name,
    required this.description,
    required this.createdAt,
    this.deletedAt,
  });

  final int id;
  final String name;
  final String? description;
  final DateTime createdAt;
  final DateTime? deletedAt;
}
