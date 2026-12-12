import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../models/claim_model.dart';
import '../models/item_record_model.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';
import '../widgets/cmu_bottom_nav.dart';
import '../widgets/cmu_logo.dart';
import '../widgets/item_photo_view.dart';

class ProofOfOwnershipScreen extends StatefulWidget {
  final ItemRecordModel item;

  const ProofOfOwnershipScreen({super.key, required this.item});

  @override
  State<ProofOfOwnershipScreen> createState() => _ProofOfOwnershipScreenState();
}

class _ProofOfOwnershipScreenState extends State<ProofOfOwnershipScreen> {
  final _formKey = GlobalKey<FormState>();
  final _evidenceController = TextEditingController();
  String? _attachedFileName;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _evidenceController.dispose();
    super.dispose();
  }

  Future<void> _pickProofFile() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 85,
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    final uploadedUrl = await SupabaseService().uploadImageBytes(bytes, picked.name);
    if (mounted) {
      setState(() => _attachedFileName = uploadedUrl);
    }
  }

  Future<void> _submitClaim() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      final claim = await SupabaseService().submitClaim(
        itemId: widget.item.itemId,
        supportingEvidence: _evidenceController.text.trim(),
        evidenceImageUrl: _attachedFileName,
      );

      if (!mounted) return;
      final tabTarget = await Navigator.push<int>(
        context,
        MaterialPageRoute(
          builder: (_) => ClaimConfirmationScreen(claim: claim),
        ),
      );
      if (mounted) {
        Navigator.pop(context, tabTarget ?? 0);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to submit claim: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMM d, yyyy').format(widget.item.incidentDateTime);

    return Scaffold(
      appBar: AppBar(title: const Text('Proof of Ownership')),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            ItemPhotoView(
                              imageUrl: widget.item.imageUrl,
                              width: 78,
                              height: 78,
                              borderRadius: 12,
                              placeholderIconSize: 30,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Item Name',
                                    style: TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
                                  ),
                                  Text(
                                    widget.item.itemName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13.5,
                                      color: AppColors.darkGreen,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Category: ${widget.item.categoryName ?? 'General'}',
                                    style: const TextStyle(fontSize: 11.5, color: AppColors.textPrimary),
                                  ),
                                  Text(
                                    'Date Found: $dateStr',
                                    style: const TextStyle(fontSize: 11.5, color: AppColors.textPrimary),
                                  ),
                                  Text(
                                    'Holding: ${widget.item.holdingLocationName ?? 'Main Gate Guard Post'}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 11.5, color: AppColors.textPrimary),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Ownership Evidence (private)',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _evidenceController,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        hintText:
                            'Describe details only the owner would know:\nPIN, wallpaper, contents, scratches...',
                      ),
                      validator: (v) => (v == null || v.trim().length < 10)
                          ? 'Please provide at least 10 characters of specific proof.'
                          : null,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Only admin/security can see this. Never shown publicly.',
                      style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 14),
                    if (_attachedFileName != null) ...[
                      Center(
                        child: ItemPhotoView(
                          imageUrl: _attachedFileName,
                          width: 140,
                          height: 92,
                          borderRadius: 10,
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    OutlinedButton(
                      onPressed: _pickProofFile,
                      child: Text(
                        _attachedFileName == null
                            ? '+ Add supporting proof (optional)'
                            : 'Proof attached — tap to replace',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submitClaim,
              child: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: AppColors.darkGreen,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Submit Claim'),
            ),
          ),
        ],
      ),
      bottomNavigationBar: CmuBottomNavBar(
        currentIndex: 0,
        onTap: (idx) => Navigator.pop(context, idx),
      ),
    );
  }
}

class ClaimConfirmationScreen extends StatelessWidget {
  final ClaimModel claim;

  const ClaimConfirmationScreen({super.key, required this.claim});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const CmuFindItLogo(height: 28),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              Center(
                child: Container(
                  width: 78,
                  height: 78,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryGreen,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, size: 44, color: Colors.white),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Claim Submitted',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Keep your Claim Reference ID for follow-up',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              Center(
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: claim.claimId));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Copied ${claim.claimId}')),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.primaryGreen, width: 1.3),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          claim.claimId,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.copy_outlined, size: 17, color: AppColors.primaryGreen),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Status',
                        style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFECD9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Under Verification',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFB54708),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Admin/security will review your evidence.\nBring a valid CMU ID when you are notified.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Item: ${claim.itemName ?? 'Campus Item'} • ${claim.holdingLocationName ?? 'Security Office'}',
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, 1), // Tab 1 = Activity
                child: const Text('Track in Activity'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => Navigator.pop(context, 0), // Tab 0 = Home
                child: const Text('Back to Home'),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: CmuBottomNavBar(
        currentIndex: 0,
        onTap: (idx) => Navigator.pop(context, idx),
      ),
    );
  }
}
