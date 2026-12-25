class Club {
  Club({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.contact,
    List<String> adminUids = const [],
    this.logoUrl,
  }) : adminUids = List.unmodifiable(adminUids);

  factory Club.fromMap(String id, Map<String, Object?> map) {
    return Club(
      id: id,
      name: map['name'] as String,
      description: map['description'] as String,
      category: map['category'] as String,
      contact: map['contact'] as String,
      adminUids: List<String>.from(map['adminUids'] as List? ?? const []),
      logoUrl: map['logoUrl'] as String?,
    );
  }

  final String id;
  final String name;
  final String description;
  final String category;
  final String contact;
  final List<String> adminUids;
  final String? logoUrl;

  Map<String, Object?> toMap() => {
    'name': name,
    'description': description,
    'category': category,
    'contact': contact,
    'adminUids': adminUids,
    'logoUrl': logoUrl,
  };
}
