class ClaimModel {
  final String claimId;
  final String itemId;
  final String claimantId;
  final String supportingEvidence;
  final String? evidenceImageUrl;
  final String claimStatus; // Pending, UnderVerification, Approved, Rejected, Claimed, Released
  final String? rejectionReason;
  final String? pickupInstructions;
  final String? verifiedById;
  final DateTime? lastModified;

  // Joined presentation helpers
  final String? itemName;
  final String? holdingLocationName;
  final String? claimantName;
  final String? claimantCmuId;

  ClaimModel({
    required this.claimId,
    required this.itemId,
    required this.claimantId,
    required this.supportingEvidence,
    this.evidenceImageUrl,
    required this.claimStatus,
    this.rejectionReason,
    this.pickupInstructions,
    this.verifiedById,
    this.lastModified,
    this.itemName,
    this.holdingLocationName,
    this.claimantName,
    this.claimantCmuId,
  });

  factory ClaimModel.fromMap(Map<String, dynamic> map) {
    return ClaimModel(
      claimId: map['ClaimID'] ?? '',
      itemId: map['ItemID'] ?? '',
      claimantId: map['ClaimantID'] ?? '',
      supportingEvidence: map['SupportingEvidence'] ?? '',
      evidenceImageUrl: map['EvidenceImageURL'],
      claimStatus: map['ClaimStatus'] ?? 'Pending',
      rejectionReason: map['RejectionReason'],
      pickupInstructions: map['PickupInstructions'],
      verifiedById: map['VerifiedByID'],
      lastModified: map['LastModified'] != null
          ? DateTime.tryParse(map['LastModified'])
          : null,
      itemName: map['ItemRecord'] != null ? map['ItemRecord']['ItemName'] : null,
      holdingLocationName: map['ItemRecord'] != null &&
              map['ItemRecord']['HoldingLocation'] != null
          ? map['ItemRecord']['HoldingLocation']['NodeName']
          : null,
      claimantName: map['User'] != null ? map['User']['FullName'] : null,
      claimantCmuId: map['User'] != null
          ? (map['User']['CMUIDNumber'] ?? map['User']['CmuIDNumber'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ClaimID': claimId,
      'ItemID': itemId,
      'ClaimantID': claimantId,
      'SupportingEvidence': supportingEvidence,
      'EvidenceImageURL': evidenceImageUrl,
      'ClaimStatus': claimStatus,
      'RejectionReason': rejectionReason,
      'PickupInstructions': pickupInstructions,
      'VerifiedByID': verifiedById,
      'LastModified': DateTime.now().toIso8601String(),
    };
  }
}
