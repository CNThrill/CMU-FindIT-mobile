class UserModel {
  final String userId; // UUID matching auth.uid
  final String cmuIdNumber;
  final String fullName;
  final String role; // Student, Faculty, Staff
  final String contactInfo;
  final DateTime? lastModified;

  UserModel({
    required this.userId,
    required this.cmuIdNumber,
    required this.fullName,
    required this.role,
    required this.contactInfo,
    this.lastModified,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      userId: map['UserID'] ?? map['id'] ?? '',
      cmuIdNumber: map['CMUIDNumber'] ?? '',
      fullName: map['FullName'] ?? '',
      role: map['Role'] ?? 'Student',
      contactInfo: map['ContactInfo'] ?? '',
      lastModified: map['LastModified'] != null
          ? DateTime.tryParse(map['LastModified'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'UserID': userId,
      'CMUIDNumber': cmuIdNumber,
      'FullName': fullName,
      'Role': role,
      'ContactInfo': contactInfo,
      'LastModified': DateTime.now().toIso8601String(),
    };
  }
}
