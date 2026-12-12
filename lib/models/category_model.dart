class CategoryModel {
  final String categoryId;
  final String categoryName;
  final String tierLevel; // Primary, Secondary
  final DateTime? lastModified;

  CategoryModel({
    required this.categoryId,
    required this.categoryName,
    required this.tierLevel,
    this.lastModified,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      categoryId: map['CategoryID'] ?? '',
      categoryName: map['CategoryName'] ?? '',
      tierLevel: map['TierLevel'] ?? 'Primary',
      lastModified: map['LastModified'] != null
          ? DateTime.tryParse(map['LastModified'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'CategoryID': categoryId,
      'CategoryName': categoryName,
      'TierLevel': tierLevel,
      'LastModified': DateTime.now().toIso8601String(),
    };
  }
}
