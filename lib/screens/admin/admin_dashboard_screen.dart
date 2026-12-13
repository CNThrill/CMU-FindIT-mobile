import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/item_record_model.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/item_photo_view.dart';
import 'verify_report_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  final int refreshSeed;
  final void Function(int) onNavigateTab;

  const AdminDashboardScreen({
    super.key,
    required this.refreshSeed,
    required this.onNavigateTab,
  });

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _searchController = TextEditingController();
  String _filter = 'Pending'; // Pending, Lost, Found, Rejected
  List<ItemRecordModel> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  @override
  void didUpdateWidget(covariant AdminDashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshSeed != widget.refreshSeed) {
      _loadReports();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadReports() async {
    setState(() => _isLoading = true);
    final list = await SupabaseService().getAdminReports(
      filter: _filter,
      searchQuery: _searchController.text.trim(),
    );
    if (mounted) {
      setState(() {
        _items = list;
        _isLoading = false;
      });
    }
  }

  String _initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'RS';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final user = SupabaseService().currentUser;
    final staffName = user?.fullName ?? 'Officer R. Santos';

    return Scaffold(
      body: Column(
        children: [
          // Pinned dark green header + sticky search bar
          Container(
            color: AppColors.darkGreen,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: AppColors.gold,
                          child: Text(
                            _initials(staffName),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: AppColors.darkGreen,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              staffName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Security Office',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.78),
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _searchController,
                      onChanged: (_) => _loadReports(),
                      decoration: InputDecoration(
                        hintText: 'Search by Unique ID, item, or location',
                        hintStyle: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                        prefixIcon: const Icon(Icons.search,
                            color: AppColors.textSecondary),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  _loadReports();
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 11),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28),
                          borderSide: const BorderSide(
                              color: AppColors.gold, width: 1.5),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Pinned report status filters.
          Container(
            color: AppColors.creamBackground,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final f in ['Pending', 'Lost', 'Found', 'Rejected'])
                  ChoiceChip(
                    label: Text(f),
                    selected: _filter == f,
                    showCheckmark: false,
                    selectedColor: AppColors.darkGreen,
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: _filter == f
                            ? AppColors.darkGreen
                            : AppColors.borderLight,
                      ),
                    ),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color:
                          _filter == f ? Colors.white : AppColors.textPrimary,
                    ),
                    onSelected: (_) {
                      setState(() => _filter = f);
                      _loadReports();
                    },
                  ),
              ],
            ),
          ),

          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadReports,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _items.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(24),
                          children: const [
                            SizedBox(height: 60),
                            Center(
                              child: Text(
                                'No reports in this queue.',
                                style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 14),
                              ),
                            ),
                          ],
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                          itemCount: _items.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final item = _items[index];
                            return _AdminQueueCard(
                              item: item,
                              onTap: () async {
                                final tab = await Navigator.push<int>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        VerifyReportScreen(item: item),
                                  ),
                                );
                                if (tab != null && mounted) {
                                  widget.onNavigateTab(tab);
                                } else {
                                  _loadReports();
                                }
                              },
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

class _AdminQueueCard extends StatelessWidget {
  final ItemRecordModel item;
  final VoidCallback onTap;

  const _AdminQueueCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMM d, yyyy').format(item.incidentDateTime);

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              ItemPhotoView(
                imageUrl: item.imageUrl,
                width: 140,
                height: 96,
                borderRadius: 12,
                placeholderIconSize: 38,
              ),
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.primaryGreen, width: 1.2),
                ),
                child: Text(
                  item.itemId,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkGreen,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _QueuePill(text: item.itemName)),
                  const SizedBox(width: 8),
                  Expanded(
                      child: _QueuePill(text: item.categoryName ?? 'General')),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _QueuePill(
                      text: item.incidentLocationName ??
                          item.holdingLocationName ??
                          'Campus',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: _QueuePill(text: dateStr)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QueuePill extends StatelessWidget {
  final String text;

  const _QueuePill({required this.text});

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
