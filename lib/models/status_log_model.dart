class StatusLogModel {
  final String logId;
  final String itemId;
  final String updatedById;
  final String lifecycleState;
  final DateTime timestamp;

  StatusLogModel({
    required this.logId,
    required this.itemId,
    required this.updatedById,
    required this.lifecycleState,
    required this.timestamp,
  });

  factory StatusLogModel.fromMap(Map<String, dynamic> map) {
    return StatusLogModel(
      logId: map['LogID'] ?? '',
      itemId: map['ItemID'] ?? '',
      updatedById: map['UpdatedByID'] ?? '',
      lifecycleState: map['LifecycleState'] ?? '',
      timestamp: map['Timestamp'] != null
          ? DateTime.tryParse(map['Timestamp']) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'LogID': logId,
      'ItemID': itemId,
      'UpdatedByID': updatedById,
      'LifecycleState': lifecycleState,
      'Timestamp': timestamp.toIso8601String(),
    };
  }
}
