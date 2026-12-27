class Club {
  Club({//zorunlu alanları required ile belirtiyoruz.
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.contact,
    List<String> adminUids = const [],//Admin kullanıcı idlerini const ile tutarak değiştirilemez bir liste oluşturuyoruz.
    this.logoUrl,
  }) : adminUids = List.unmodifiable(adminUids);// List.unmodifiable ile adminUids listesini değiştirilemez hale getiriyoruz.

  factory Club.fromMap(String id, Map<String, Object?> map) { //firebase den gelen verileri map olarak alıp, Club nesnesine dönüştürüyoruz.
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
  
  //club nesnesinin özelliklerini tanımlıyoruz.
  final String id;
  final String name;
  final String description;
  final String category;
  final String contact;
  final List<String> adminUids;
  final String? logoUrl;

  Map<String, Object?> toMap() => { // firebase e veri gönderirken club içindekileri tanımladığımız map yapısına dönüştürüyoruz.
    'name': name,
    'description': description,
    'category': category,
    'contact': contact,
    'adminUids': adminUids,
    'logoUrl': logoUrl,
  };
}
