import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/item_record_model.dart';
import '../theme/app_theme.dart';
import 'item_photo_view.dart';

class ItemCard extends StatelessWidget {
  final ItemRecordModel item;
  final VoidCallback onTap;

  const ItemCard({
    super.key,
    required this.item,
    required this.onTap,
  });

  String _relativeTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes.clamp(1, 59)}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    return '${diff.inDays}d ago';
  }

  String _shortCategory(String? cat) {
    final c = cat ?? 'General';
    if (c.contains('Electronics')) return 'Electronics';
    if (c.contains('IDs')) return 'IDs';
    if (c.contains('Wallet') || c.contains('Bag')) return 'Wallet';
    if (c.contains('Tumbler') || c.contains('Bottle')) return 'Tumblers';
    if (c.contains('Personal')) return 'Personal Item';
    return c;
  }

  @override
  Widget build(BuildContext context) {
    final isFound = item.reportType == 'Found';
    final badgeBg = isFound ? AppColors.softGreen : const Color(0xFFFFECD9);
    final badgeFg = isFound ? AppColors.primaryGreen : const Color(0xFFB54708);
    final dateStr = DateFormat('MMM d, yyyy').format(item.incidentDateTime);
    final location = item.incidentLocationName ?? item.holdingLocationName ?? 'Campus';

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      item.reportType,
                      style: TextStyle(
                        color: badgeFg,
                        fontWeight: FontWeight.bold,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _relativeTime(item.incidentDateTime),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Center(
                child: ItemPhotoView(
                  imageUrl: item.imageUrl,
                  width: 140,
                  height: 104,
                  borderRadius: 12,
                  placeholderIconSize: 40,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _MetaPill(text: item.itemName)),
                  const SizedBox(width: 8),
                  Expanded(child: _MetaPill(text: _shortCategory(item.categoryName))),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _MetaPill(text: location)),
                  const SizedBox(width: 8),
                  Expanded(child: _MetaPill(text: dateStr)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  final String text;

  const _MetaPill({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.tagFill,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
