import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/item_record_model.dart';
import '../theme/app_theme.dart';
import '../widgets/cmu_bottom_nav.dart';
import '../widgets/item_photo_view.dart';
import 'claim_flow_screens.dart';

class ItemDetailScreen extends StatelessWidget {
  final ItemRecordModel item;
  final void Function(int)? onNavigateTab;

  const ItemDetailScreen({
    super.key,
    required this.item,
    this.onNavigateTab,
  });

  @override
  Widget build(BuildContext context) {
    final isFound = item.reportType == 'Found';
    final dateStr = DateFormat('MMM d, yyyy').format(item.incidentDateTime);
    final displayedLocation = isFound
        ? (item.holdingLocationName ?? item.incidentLocationName ?? 'Campus')
        : (item.incidentLocationName ?? 'Campus');

    return Scaffold(
      appBar: AppBar(title: const Text('Item Details')),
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
                            imageUrl: item.imageUrl,
                            width: 126,
                            height: 126,
                            borderRadius: 14,
                            placeholderIconSize: 42,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _MetaField(label: 'Item Name', value: item.itemName),
                                const SizedBox(height: 8),
                                _MetaField(
                                  label: 'Category',
                                  value: item.categoryName ?? 'General',
                                ),
                                const SizedBox(height: 8),
                                _MetaField(
                                  label: isFound ? 'Date Found' : 'Date Lost',
                                  value: dateStr,
                                ),
                                const SizedBox(height: 8),
                                _MetaField(
                                  label: isFound ? 'Holding Location' : 'Campus Location',
                                  value: displayedLocation,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Description',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.description,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.45,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.tagFill,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Ownership details are asked only in the next step.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (isFound)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              child: ElevatedButton(
                onPressed: () async {
                  final tabTarget = await Navigator.push<int>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProofOfOwnershipScreen(item: item),
                    ),
                  );
                  if (tabTarget != null && context.mounted) {
                    Navigator.pop(context, tabTarget);
                  }
                },
                child: const Text('Claim This Item'),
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

class _MetaField extends StatelessWidget {
  final String label;
  final String value;

  const _MetaField({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.bold,
            color: AppColors.darkGreen,
          ),
        ),
      ],
    );
  }
}
