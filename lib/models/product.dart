class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final String category;
  final double rating;
  final List<String> notes; // E.g., ['القمة: الهيل', 'القلب: الياسمين', 'القاعدة: العود']
  bool isFavorite;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.category,
    this.rating = 4.8,
    required this.notes,
    this.isFavorite = false,
  });

  // Parse Product from JSON
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      price: (json['price'] as num).toDouble(),
      imageUrl: (json['imageUrl'] as String?) ?? (json['image_url'] as String?) ?? '',
      category: json['category'] as String? ?? 'عام',
      rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
      notes: json['notes'] != null
          ? List<String>.from(json['notes'] as Iterable)
          : [],
      isFavorite: json['isFavorite'] as bool? ?? false,
    );
  }

  // Parse Product from Firestore document
  factory Product.fromDoc(Map<String, dynamic> doc, String docId) {
    return Product(
      id: docId,
      name: doc['name'] as String? ?? '',
      description: doc['description'] as String? ?? '',
      price: (doc['price'] as num?)?.toDouble() ?? 0.0,
      imageUrl: doc['imageUrl'] as String? ?? doc['image_url'] as String? ?? '',
      category: doc['category'] as String? ?? 'عام',
      rating: (doc['rating'] as num?)?.toDouble() ?? 4.8,
      notes: doc['notes'] != null
          ? List<String>.from(doc['notes'] as Iterable)
          : [],
      isFavorite: doc['isFavorite'] as bool? ?? false,
    );
  }

  // Convert Product to Firestore document map
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'rating': rating,
      'notes': notes,
      'isFavorite': isFavorite,
    };
  }

  // Convert Product to general JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'rating': rating,
      'notes': notes,
      'isFavorite': isFavorite,
    };
  }

  // Convert Product to essential favorites JSON
  Map<String, dynamic> toFavoriteJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'image_url': imageUrl,
    };
  }

  // Copy with method for immutability operations
  Product copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    String? imageUrl,
    String? category,
    double? rating,
    List<String>? notes,
    bool? isFavorite,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      rating: rating ?? this.rating,
      notes: notes ?? this.notes,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
