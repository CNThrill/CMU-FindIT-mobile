import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/item_record_model.dart';
import '../../models/location_model.dart';
import '../../models/status_log_model.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/admin_bottom_nav.dart';
import '../../widgets/cmu_logo.dart';
import '../../widgets/item_photo_view.dart';

class AdminInventoryScreen extends StatefulWidget {
  final int refreshSeed;
  final void Function(int) onNavigateTab;

  const AdminInventoryScreen({
    super.key,
    required this.refreshSeed,
    required this.onNavigateTab,
  });

  @override
  State<AdminInventoryScreen> createState() => _AdminInventoryScreenState();
}

class _AdminInventoryScreenState extends State<AdminInventoryScreen> {
  String _filter = 'All'; // All, Posted, Claimed
  List<ItemRecordModel> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInventory();
  }

  @override
  void didUpdateWidget(covariant AdminInventoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshSeed != widget.refreshSeed) {
      _loadInventory();
    }
  }

  Future<void> _loadInventory() async {
    setState(() => _isLoading = true);
    final items = await SupabaseService().getInventoryItems(filter: _filter);
    if (mounted) {
      setState(() {
        _items = items;
        _isLoading = false;
      });
    }
  }

  Color _dotColor(String s) {
    if (s == 'Pending' || s == 'Reported') return const Color(0xFFD97706);
    if (s == 'Found' || s == 'Posted' || s == 'UnderVerification') {
      return AppColors.primaryGreen;
    }
    if (s == 'Claimed' || s == 'Released') return AppColors.darkGreen;
    if (s == 'Rejected') return AppColors.dangerRed;
    return AppColors.primaryGreen;
  }

  String _displayStatus(String s) {
    if (s == 'Pending') return 'Pending Verification';
    if (s == 'Found') return 'Posted';
    return s;
  }

  Color _badgeBg(String s) {
    if (s == 'Pending' || s == 'Reported') return const Color(0xFFFFECD9);
    if (s == 'Found' || s == 'Posted' || s == 'UnderVerification') return AppColors.softGreen;
    if (s == 'Claimed' || s == 'Released') return AppColors.darkGreen;
    if (s == 'Rejected') return const Color(0xFFFEE4E2);
    return AppColors.softGreen;
  }

  Color _badgeFg(String s) {
    if (s == 'Pending' || s == 'Reported') return const Color(0xFFB54708);
    if (s == 'Found' || s == 'Posted' || s == 'UnderVerification') {
      return AppColors.primaryGreen;
    }
    if (s == 'Claimed' || s == 'Released') return Colors.white;
    if (s == 'Rejected') return AppColors.dangerRed;
    return AppColors.primaryGreen;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            CmuFindItLogo(height: 26, markOnly: true),
            SizedBox(width: 10),
            Text('Item Inventory'),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                for (final f in ['All', 'Posted', 'Claimed'])
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      label: Text(f),
                      selected: _filter == f,
                      showCheckmark: false,
                      selectedColor: AppColors.darkGreen,
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: _filter == f ? AppColors.darkGreen : AppColors.borderLight,
                        ),
                      ),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _filter == f ? Colors.white : AppColors.textPrimary,
                      ),
                      onSelected: (_) {
                        setState(() => _filter = f);
                        _loadInventory();
                      },
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _loadInventory,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                      itemCount: _items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = _items[index];
                        return Card(
                          margin: EdgeInsets.zero,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () async {
                              final tab = await Navigator.push<int>(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ItemManagementScreen(item: item),
                                ),
                              );
                              if (tab != null && mounted) {
                                widget.onNavigateTab(tab);
                              } else {
                                _loadInventory();
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              child: Row(
                                children: [
                                  Container(
                                    width: 11,
                                    height: 11,
                                    decoration: BoxDecoration(
                                      color: _dotColor(item.currentStatus),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.itemName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13.5,
                                            color: AppColors.darkGreen,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${item.itemId} • ${item.holdingLocationName ?? item.incidentLocationName ?? 'Security Office'}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 9, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: _badgeBg(item.currentStatus),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            _displayStatus(item.currentStatus),
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.bold,
                                              color: _badgeFg(item.currentStatus),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class ItemManagementScreen extends StatefulWidget {
  final ItemRecordModel item;

  const ItemManagementScreen({super.key, required this.item});

  @override
  State<ItemManagementScreen> createState() => _ItemManagementScreenState();
}

class _ItemManagementScreenState extends State<ItemManagementScreen> {
  late ItemRecordModel _item;
  List<StatusLogModel> _logs = [];
  List<LocationModel> _locations = [];

  @override
  void initState() {
    super.initState();
    _item = widget.item;
    _loadData();
  }

  Future<void> _loadData() async {
    final service = SupabaseService();
    final logs = await service.getStatusLogsForItem(_item.itemId);
    final locs = await service.getLocations();
    if (mounted) {
      setState(() {
        _logs = logs;
        _locations = locs;
      });
    }
  }

  Future<void> _openUpdateModal() async {
    String selectedStatus = _item.currentStatus;
    String selectedLocationId =
        _item.holdingLocationId ?? (_locations.isNotEmpty ? _locations.first.locationId : 'LOC-01');

    const statuses = ['Pending', 'Found', 'Posted', 'UnderVerification', 'Claimed', 'Rejected'];
    if (!statuses.contains(selectedStatus)) selectedStatus = 'Found';

    final saved = await showModalBottomSheet<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Update Status / Holding Location',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: selectedStatus,
                  decoration: const InputDecoration(labelText: 'Lifecycle Status'),
                  items: statuses
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => selectedStatus = v);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _locations.any((l) => l.locationId == selectedLocationId)
                      ? selectedLocationId
                      : null,
                  decoration: const InputDecoration(labelText: 'Holding Location'),
                  items: _locations
                      .map((l) => DropdownMenuItem(
                            value: l.locationId,
                            child: Text(l.nodeName, overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => selectedLocationId = v);
                  },
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () async {
                    final updated = await SupabaseService().updateItemStatusAndLocation(
                      itemId: _item.itemId,
                      newStatus: selectedStatus,
                      holdingLocationId: selectedLocationId,
                    );
                    if (updated != null && mounted) {
                      setState(() => _item = updated);
                    }
                    if (ctx.mounted) Navigator.pop(ctx, true);
                  },
                  child: const Text('Save Changes'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (saved == true) {
      await _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Record updated & StatusLog saved.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Item Management')),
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
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ItemPhotoView(
                          imageUrl: _item.imageUrl,
                          width: 96,
                          height: 96,
                          borderRadius: 12,
                          placeholderIconSize: 34,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _Field('Item Name', _item.itemName),
                              const SizedBox(height: 4),
                              _Field('Unique ID', _item.itemId),
                              const SizedBox(height: 4),
                              _Field(
                                'Holding Location',
                                _item.holdingLocationName ?? 'Security Office',
                              ),
                              const SizedBox(height: 4),
                              _Field('Current Status', _item.currentStatus),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'StatusLog',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14.5,
                            color: AppColors.darkGreen,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (_logs.isEmpty)
                          const Text(
                            'No status log entries yet.',
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                          )
                        else
                          for (var i = 0; i < _logs.length; i++)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Column(
                                  children: [
                                    Container(
                                      width: 14,
                                      height: 14,
                                      decoration: BoxDecoration(
                                        color: i == 0
                                            ? Colors.white
                                            : AppColors.primaryGreen,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: AppColors.darkGreen,
                                          width: 1.8,
                                        ),
                                      ),
                                    ),
                                    if (i < _logs.length - 1)
                                      Container(
                                        width: 2,
                                        height: 26,
                                        color: AppColors.borderLight,
                                      ),
                                  ],
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _logs[i].lifecycleState,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                            color: AppColors.darkGreen,
                                          ),
                                        ),
                                        Text(
                                          DateFormat('MMM d, h:mm a')
                                              .format(_logs[i].timestamp),
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                      ],
                    ),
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
                  onPressed: _openUpdateModal,
                  child: const Text('Update Status / Location'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back'),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: AdminBottomNavBar(
        currentIndex: 3,
        onTap: (idx) => Navigator.pop(context, idx),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final String value;

  const _Field(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
            color: AppColors.darkGreen,
          ),
        ),
      ],
    );
  }
}
