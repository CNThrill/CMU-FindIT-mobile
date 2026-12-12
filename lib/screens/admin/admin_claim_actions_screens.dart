import 'package:flutter/material.dart';
import '../../models/claim_model.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/admin_bottom_nav.dart';
import '../../widgets/item_photo_view.dart';

class ReviewClaimScreen extends StatelessWidget {
  final ClaimModel claim;

  const ReviewClaimScreen({super.key, required this.claim});

  @override
  Widget build(BuildContext context) {
    final isUnderVerif =
        claim.claimStatus == 'UnderVerification' || claim.claimStatus == 'Pending';
    final isApproved = claim.claimStatus == 'Approved';

    return Scaffold(
      appBar: AppBar(title: const Text('Review Claim')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Found Item Summary',
                          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          claim.itemName ?? 'Found Item',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen,
                          ),
                        ),
                        Text(
                          '${claim.itemId} • ${claim.holdingLocationName ?? 'Security Office'}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Claimant Info',
                          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          claim.claimantName ?? 'CMU Student',
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen,
                          ),
                        ),
                        Text(
                          '${claim.claimantCmuId ?? '2023-30123'} • ${claim.claimId}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Private Ownership Evidence',
                          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          claim.supportingEvidence,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.4,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Visible to admin only',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Supporting Proof Image',
                          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 8),
                        ItemPhotoView(
                          imageUrl: claim.evidenceImageUrl,
                          height: 100,
                          width: double.infinity,
                          borderRadius: 12,
                          placeholderIconSize: 38,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isUnderVerif)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              child: Column(
                children: [
                  ElevatedButton(
                    onPressed: () async {
                      final done = await Navigator.push<dynamic>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ApproveClaimScreen(claim: claim),
                        ),
                      );
                      if (done != null && context.mounted) {
                        Navigator.pop(context, done is int ? done : null);
                      }
                    },
                    child: const Text('Approve for Release'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    onPressed: () async {
                      final done = await Navigator.push<dynamic>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RejectClaimScreen(claim: claim),
                        ),
                      );
                      if (done != null && context.mounted) {
                        Navigator.pop(context, done is int ? done : null);
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.dangerRed,
                      side: const BorderSide(color: AppColors.dangerRed),
                    ),
                    child: const Text('Reject'),
                  ),
                ],
              ),
            ),
          if (isApproved)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              child: ElevatedButton(
                onPressed: () async {
                  final done = await Navigator.push<dynamic>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ConfirmReleaseScreen(claim: claim),
                    ),
                  );
                  if (done != null && context.mounted) {
                    Navigator.pop(context, done is int ? done : null);
                  }
                },
                child: const Text('Confirm Release'),
              ),
            ),
        ],
      ),
      bottomNavigationBar: AdminBottomNavBar(
        currentIndex: 1,
        onTap: (idx) => Navigator.pop(context, idx),
      ),
    );
  }
}

class ApproveClaimScreen extends StatefulWidget {
  final ClaimModel claim;

  const ApproveClaimScreen({super.key, required this.claim});

  @override
  State<ApproveClaimScreen> createState() => _ApproveClaimScreenState();
}

class _ApproveClaimScreenState extends State<ApproveClaimScreen> {
  late final TextEditingController _instructionsController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _instructionsController = TextEditingController(
      text:
          'Present valid CMU ID at ${widget.claim.holdingLocationName ?? 'Security Office'}, Admin Building. Mon-Fri, 8:00 AM–5:00 PM.',
    );
  }

  @override
  void dispose() {
    _instructionsController.dispose();
    super.dispose();
  }

  Future<void> _confirmApproval() async {
    if (_instructionsController.text.trim().isEmpty) return;
    setState(() => _isSaving = true);
    await SupabaseService().approveClaim(
      claimId: widget.claim.claimId,
      pickupInstructions: _instructionsController.text.trim(),
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${widget.claim.claimId} approved for release.')),
      );
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Approve Claim')),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.primaryGreen, width: 1.2),
                    ),
                    child: Text(
                      '${widget.claim.claimId} • ${widget.claim.itemName ?? 'Item'}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: AppColors.darkGreen,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Pickup Instructions',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: AppColors.darkGreen,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _instructionsController,
                    maxLines: 8,
                    decoration: const InputDecoration(
                      hintText: 'Enter pickup hours, office location, and required ID...',
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Shown to the claimant in Activity once approved.',
                    style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
            child: Column(
              children: [
                ElevatedButton(
                  onPressed: _isSaving ? null : _confirmApproval,
                  child: const Text('Confirm Approval'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: AdminBottomNavBar(
        currentIndex: 1,
        onTap: (idx) => Navigator.pop(context, idx),
      ),
    );
  }
}

class RejectClaimScreen extends StatefulWidget {
  final ClaimModel claim;

  const RejectClaimScreen({super.key, required this.claim});

  @override
  State<RejectClaimScreen> createState() => _RejectClaimScreenState();
}

class _RejectClaimScreenState extends State<RejectClaimScreen> {
  final _reasonController = TextEditingController();
  bool _isSaving = false;

  final _quickReasons = const [
    "Details don't match",
    'Insufficient proof',
    'Duplicate claim',
    'Wrong item',
  ];

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _confirmRejection() async {
    final text = _reasonController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter or pick a rejection reason.')),
      );
      return;
    }
    setState(() => _isSaving = true);
    await SupabaseService().rejectClaim(
      claimId: widget.claim.claimId,
      rejectionReason: text,
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${widget.claim.claimId} rejected.')),
      );
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reject Claim')),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.primaryGreen, width: 1.2),
                    ),
                    child: Text(
                      widget.claim.claimId,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                        color: AppColors.darkGreen,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Rejection Reason',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: AppColors.darkGreen,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _reasonController,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      hintText: 'Explain why this claim is rejected...',
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Quick reasons',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final q in _quickReasons)
                        ActionChip(
                          label: Text(q, style: const TextStyle(fontSize: 12)),
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                            side: const BorderSide(color: AppColors.borderLight),
                          ),
                          onPressed: () {
                            setState(() => _reasonController.text = q);
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
            child: Column(
              children: [
                ElevatedButton(
                  onPressed: _isSaving ? null : _confirmRejection,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.dangerRed,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Confirm Rejection'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: AdminBottomNavBar(
        currentIndex: 1,
        onTap: (idx) => Navigator.pop(context, idx),
      ),
    );
  }
}

class ConfirmReleaseScreen extends StatefulWidget {
  final ClaimModel claim;

  const ConfirmReleaseScreen({super.key, required this.claim});

  @override
  State<ConfirmReleaseScreen> createState() => _ConfirmReleaseScreenState();
}

class _ConfirmReleaseScreenState extends State<ConfirmReleaseScreen> {
  bool _idChecked = true;
  bool _claimMatched = true;
  bool _handedOver = true;
  bool _timeLogged = true;
  bool _isSaving = false;

  bool get _allChecked => _idChecked && _claimMatched && _handedOver && _timeLogged;

  Future<void> _markClaimed() async {
    setState(() => _isSaving = true);
    await SupabaseService().confirmClaimRelease(claimId: widget.claim.claimId);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${widget.claim.claimId} marked as Claimed.')),
      );
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Confirm Release')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.softGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Approved for Release',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Claimant & Item',
                          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${widget.claim.claimantName ?? 'CMU Student'} • ID ${widget.claim.claimantCmuId ?? '2023-30123'}',
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen,
                          ),
                        ),
                        Text(
                          '${widget.claim.claimId} • ${widget.claim.itemName ?? 'Item'}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Found item: ${widget.claim.itemId}',
                          style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _ChecklistTile(
                                label: 'Physical CMU ID checked',
                                value: _idChecked,
                                onChanged: (v) => setState(() => _idChecked = v ?? false),
                              ),
                            ),
                            Expanded(
                              child: _ChecklistTile(
                                label: 'Claim ID matched',
                                value: _claimMatched,
                                onChanged: (v) => setState(() => _claimMatched = v ?? false),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: _ChecklistTile(
                                label: 'Item handed over',
                                value: _handedOver,
                                onChanged: (v) => setState(() => _handedOver = v ?? false),
                              ),
                            ),
                            Expanded(
                              child: _ChecklistTile(
                                label: 'Release time logged',
                                value: _timeLogged,
                                onChanged: (v) => setState(() => _timeLogged = v ?? false),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.tagFill,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Release is logged with your Staff ID and time for audit. Hand over only after an in-person ID check.',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
            child: Column(
              children: [
                ElevatedButton(
                  onPressed: (_isSaving || !_allChecked) ? null : _markClaimed,
                  child: const Text('Mark as Claimed'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: AdminBottomNavBar(
        currentIndex: 1,
        onTap: (idx) => Navigator.pop(context, idx),
      ),
    );
  }
}

class _ChecklistTile extends StatelessWidget {
  final String label;
  final bool value;
  final void Function(bool?) onChanged;

  const _ChecklistTile({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          children: [
            SizedBox(
              width: 22,
              height: 22,
              child: Checkbox(
                value: value,
                activeColor: AppColors.primaryGreen,
                onChanged: onChanged,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
