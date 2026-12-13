class ItemRecordModel {
  final String itemId;
  final String reporterId;
  final String categoryId;
  final String itemName;
  final String reportType; // Lost, Found
  final String description;
  final String incidentLocationId;
  final DateTime incidentDateTime;
  final String? holdingLocationId;
  final String? imageUrl;
  final String
      currentStatus; // Reported, Found, UnderVerification, Claimed, Released, Closed
  final DateTime? lastModified;
  final String? rejectionReason;

  // Joined presentation helpers
  final String? categoryName;
  final String? incidentLocationName;
  final String? holdingLocationName;

  ItemRecordModel({
    required this.itemId,
    required this.reporterId,
    required this.categoryId,
    required this.itemName,
    required this.reportType,
    required this.description,
    required this.incidentLocationId,
    required this.incidentDateTime,
    this.holdingLocationId,
    this.imageUrl,
    required this.currentStatus,
    this.lastModified,
    this.rejectionReason,
    this.categoryName,
    this.incidentLocationName,
    this.holdingLocationName,
  });

  factory ItemRecordModel.fromMap(Map<String, dynamic> map) {
    return ItemRecordModel(
      itemId: map['ItemID'] ?? '',
      reporterId: map['ReporterID'] ?? '',
      categoryId: map['CategoryID'] ?? '',
      itemName: map['ItemName'] ?? '',
      reportType: map['ReportType'] ?? 'Lost',
      description: map['Description'] ?? '',
      incidentLocationId: map['IncidentLocationID'] ?? '',
      incidentDateTime: map['IncidentDateTime'] != null
          ? DateTime.tryParse(map['IncidentDateTime']) ?? DateTime.now()
          : DateTime.now(),
      holdingLocationId: map['HoldingLocationID'],
      imageUrl: map['ImageURL'],
      currentStatus: map['CurrentStatus'] ?? 'Reported',
      lastModified: map['LastModified'] != null
          ? DateTime.tryParse(map['LastModified'])
          : null,
      rejectionReason: map['RejectionReason'],
      categoryName:
          map['Category'] != null ? map['Category']['CategoryName'] : null,
      incidentLocationName: map['IncidentLocation'] != null
          ? map['IncidentLocation']['NodeName']
          : null,
      holdingLocationName: map['HoldingLocation'] != null
          ? map['HoldingLocation']['NodeName']
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ItemID': itemId,
      'ReporterID': reporterId,
      'CategoryID': categoryId,
      'ItemName': itemName,
      'ReportType': reportType,
      'Description': description,
      'IncidentLocationID': incidentLocationId,
      'IncidentDateTime': incidentDateTime.toIso8601String(),
      'HoldingLocationID': holdingLocationId,
      'ImageURL': imageUrl,
      'CurrentStatus': currentStatus,
      'LastModified': DateTime.now().toIso8601String(),
      'RejectionReason': rejectionReason,
    };
  }
}
