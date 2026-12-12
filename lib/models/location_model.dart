class LocationModel {
  final String locationId;
  final String nodeName;
  final String nodeType; // GuardStation, CollegeBuilding, CommonArea
  final DateTime? lastModified;

  LocationModel({
    required this.locationId,
    required this.nodeName,
    required this.nodeType,
    this.lastModified,
  });

  factory LocationModel.fromMap(Map<String, dynamic> map) {
    return LocationModel(
      locationId: map['LocationID'] ?? '',
      nodeName: map['NodeName'] ?? '',
      nodeType: map['NodeType'] ?? 'GuardStation',
      lastModified: map['LastModified'] != null
          ? DateTime.tryParse(map['LastModified'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'LocationID': locationId,
      'NodeName': nodeName,
      'NodeType': nodeType,
      'LastModified': DateTime.now().toIso8601String(),
    };
  }
}
