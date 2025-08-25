class PropertyImage {
  final int id;
  final int propertyId;
  final String path;
  final bool isPrimary;
  final String createdAt;

  PropertyImage({
    required this.id,
    required this.propertyId,
    required this.path,
    required this.isPrimary,
    required this.createdAt,
  });

  factory PropertyImage.fromJson(Map<String, dynamic> json) {
    bool isPrimaryValue = false;

    if (json['is_primary'] is bool) {
      isPrimaryValue = json['is_primary'];
    } else if (json['is_primary'] is int) {
      isPrimaryValue = json['is_primary'] == 1;
    }
    return PropertyImage(
      id: json['id'],
      propertyId: json['property_id'],
      path: json['path'],
      isPrimary: isPrimaryValue,
      createdAt: json['created_at'],
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'property_id': propertyId,
      'path': path,
      'is_primary': isPrimary,
      'created_at': createdAt,
    };
  }
}
