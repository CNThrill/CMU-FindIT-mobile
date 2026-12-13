import 'package:flutter/material.dart';
import '../../models/item_record_model.dart';
import '../../models/location_model.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/admin_bottom_nav.dart';
import '../../widgets/item_photo_view.dart';

class VerifyReportScreen extends StatefulWidget {
  final ItemRecordModel item;

  const VerifyReportScreen({super.key, required this.item});

  @override
  State<VerifyReportScreen> createState() => _VerifyReportScreenState();
}

class _VerifyReportScreenState extends State<VerifyReportScreen> {
  List<LocationModel> _locations = [];
  String? _selectedHoldingLocationId;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedHoldingLocationId = widget.item.holdingLocationId ?? 'LOC-01';
    _loadLocations();
  }

  Future<void> _loadLocations() async {
    final locs = await SupabaseService().getLocations();
    if (mounted) {
      setState(() {
        _locations = locs;
        if (locs.isNotEmpty &&
            !locs.any((l) => l.locationId == _selectedHoldingLocationId)) {
          _selectedHoldingLocationId = locs.first.locationId;
        }
      });
    }
  }

  Future<void> _verifyAndPost() async {
    setState(() => _isSaving = true);
    await SupabaseService().verifyAndPostReport(
      itemId: widget.item.itemId,
      holdingLocationId: _selectedHoldingLocationId ?? 'LOC-01',
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('${widget.item.itemId} posted to User Home Feed.')),
      );
      Navigator.pop(context);
    }
  }

  Future<void> _rejectReport() async {
    final reasonController = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reject report'),
        content: TextField(
          controller: reasonController,
          autofocus: true,
          maxLines: 3,
          maxLength: 300,
          decoration: const InputDecoration(
            labelText: 'Reason for rejection',
            hintText: 'Explain what needs to be corrected',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final value = reasonController.text.trim();
              if (value.isEmpty) return;
              Navigator.pop(dialogContext, value);
            },
            child: const Text('Reject report'),
          ),
        ],
      ),
    );
    reasonController.dispose();
    if (reason == null || reason.isEmpty || !mounted) return;

    setState(() => _isSaving = true);
    try {
      await SupabaseService().rejectReport(
        itemId: widget.item.itemId,
        rejectionReason: reason,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${widget.item.itemId} marked as Rejected.')),
      );
      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not reject report: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isRejected = widget.item.currentStatus == 'Rejected';
    return Scaffold(
      appBar: AppBar(title: const Text('Verify Report')),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ItemPhotoView(
                            imageUrl: widget.item.imageUrl,
                            width: 112,
                            height: 112,
                            borderRadius: 14,
                            placeholderIconSize: 38,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Item Name',
                                  style: TextStyle(
                                      fontSize: 10.5,
                                      color: AppColors.textSecondary),
                                ),
                                Text(
                                  widget.item.itemName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13.5,
                                    color: AppColors.darkGreen,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Category',
                                  style: TextStyle(
                                      fontSize: 10.5,
                                      color: AppColors.textSecondary),
                                ),
                                Text(
                                  widget.item.categoryName ?? 'General',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12.5,
                                    color: AppColors.darkGreen,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Holding Location',
                                  style: TextStyle(
                                      fontSize: 10.5,
                                      color: AppColors.textSecondary),
                                ),
                                const SizedBox(height: 4),
                                DropdownButtonFormField<String>(
                                  isExpanded: true,
                                  initialValue: _locations.any((l) =>
                                          l.locationId ==
                                          _selectedHoldingLocationId)
                                      ? _selectedHoldingLocationId
                                      : null,
                                  decoration: const InputDecoration(
                                    contentPadding: EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 8),
                                  ),
                                  items: _locations
                                      .map((l) => DropdownMenuItem(
                                            value: l.locationId,
                                            child: Text(
                                              l.nodeName,
                                              overflow: TextOverflow.ellipsis,
                                              style:
                                                  const TextStyle(fontSize: 12),
                                            ),
                                          ))
                                      .toList(),
                                  onChanged: (val) => setState(
                                      () => _selectedHoldingLocationId = val),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                                color: AppColors.primaryGreen, width: 1.2),
                          ),
                          child: Text(
                            widget.item.itemId,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: AppColors.darkGreen,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Public Description',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.tagFill,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          widget.item.description,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.45,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (isRejected &&
                          (widget.item.rejectionReason?.isNotEmpty ??
                              false)) ...[
                        const SizedBox(height: 14),
                        const Text(
                          'Rejection reason',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.dangerRed,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(widget.item.rejectionReason!),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
            child: Column(
              children: isRejected
                  ? const [Text('This report has already been rejected.')]
                  : [
                      ElevatedButton(
                        onPressed: _isSaving ? null : _verifyAndPost,
                        child: const Text('Verify & Post'),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: _isSaving ? null : _rejectReport,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.dangerRed,
                          side: const BorderSide(color: AppColors.dangerRed),
                        ),
                        child: const Text('Reject'),
                      ),
                    ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: AdminBottomNavBar(
        currentIndex: 0,
        onTap: (idx) => Navigator.pop(context, idx),
      ),
    );
  }
}
