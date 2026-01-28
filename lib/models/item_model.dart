class Item {
  final String id;
  final String name;
  final String description;
  final String category;
  final String condition;
  final String wantedItem;
  final String ownerName;
  final String ownerPhone;
  final String ownerCampus;
  final String? imagePath;
  final DateTime createdAt;
  final String status; // NEW: Available, Pending, Completed

  Item({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.condition,
    required this.wantedItem,
    required this.ownerName,
    required this.ownerPhone,
    required this.ownerCampus,
    this.imagePath,
    required this.createdAt,
    this.status = 'Available', // Default status
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'condition': condition,
      'wantedItem': wantedItem,
      'ownerName': ownerName,
      'ownerPhone': ownerPhone,
      'ownerCampus': ownerCampus,
      'imagePath': imagePath,
      'createdAt': createdAt.toIso8601String(),
      'status': status,
    };
  }

  factory Item.fromMap(Map<String, dynamic> map) {
    return Item(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      category: map['category'],
      condition: map['condition'],
      wantedItem: map['wantedItem'],
      ownerName: map['ownerName'],
      ownerPhone: map['ownerPhone'],
      ownerCampus: map['ownerCampus'],
      imagePath: map['imagePath'],
      createdAt: DateTime.parse(map['createdAt']),
      status: map['status'] ?? 'Available', // Handle old data without status
    );
  }

  // Helper method to create a copy with updated status
  Item copyWith({
    String? id,
    String? name,
    String? description,
    String? category,
    String? condition,
    String? wantedItem,
    String? ownerName,
    String? ownerPhone,
    String? ownerCampus,
    String? imagePath,
    DateTime? createdAt,
    String? status,
  }) {
    return Item(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      condition: condition ?? this.condition,
      wantedItem: wantedItem ?? this.wantedItem,
      ownerName: ownerName ?? this.ownerName,
      ownerPhone: ownerPhone ?? this.ownerPhone,
      ownerCampus: ownerCampus ?? this.ownerCampus,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
    );
  }
}
