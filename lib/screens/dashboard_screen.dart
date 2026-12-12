import 'package:flutter/material.dart';
import '../models/item_record_model.dart';
import '../models/location_model.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';
import '../widgets/cmu_bottom_nav.dart';
import '../widgets/cmu_logo.dart';
import '../widgets/item_card.dart';
import 'item_detail_screen.dart';
import 'matches_screen.dart';
import 'my_activity_screen.dart';
import 'profile_screen.dart';
import 'report_lost_screen.dart';

class DashboardScreen extends StatefulWidget {
  final int initialIndex;

  const DashboardScreen({super.key, this.initialIndex = 0});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late int _currentIndex;
  int _refreshSeed = 0;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _switchTab(int index) {
    setState(() {
      _currentIndex = index;
      _refreshSeed++;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Tab order matches wireframe: Home (0), Activity (1), Report (2), Match (3), Profile (4)
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _HomeFeedTab(refreshSeed: _refreshSeed, onNavigateTab: _switchTab),
          MyActivityScreen(refreshSeed: _refreshSeed, onNavigateTab: _switchTab),
          ReportLostScreen(onNavigateTab: _switchTab),
          MatchesScreen(refreshSeed: _refreshSeed, onNavigateTab: _switchTab),
          ProfileScreen(onNavigateTab: _switchTab),
        ],
      ),
      bottomNavigationBar: CmuBottomNavBar(
        currentIndex: _currentIndex,
        onTap: _switchTab,
      ),
    );
  }
}

class _HomeFeedTab extends StatefulWidget {
  final int refreshSeed;
  final void Function(int) onNavigateTab;

  const _HomeFeedTab({
    required this.refreshSeed,
    required this.onNavigateTab,
  });

  @override
  State<_HomeFeedTab> createState() => _HomeFeedTabState();
}

class _HomeFeedTabState extends State<_HomeFeedTab> {
  final _searchController = TextEditingController();
  String _selectedChip = 'All'; // All, IDs, Electronics, Wallet
  String _selectedType = 'All'; // All, Found, Lost
  String? _selectedLocationId;

  List<ItemRecordModel> _items = [];
  List<LocationModel> _locations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  @override
  void didUpdateWidget(covariant _HomeFeedTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshSeed != widget.refreshSeed) {
      _loadItems();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String? _categoryIdForChip(String chip) {
    switch (chip) {
      case 'IDs':
        return 'CAT-01';
      case 'Electronics':
        return 'CAT-02';
      case 'Wallet':
        return 'CAT-03';
      default:
        return null;
    }
  }

  Future<void> _loadInitial() async {
    final locs = await SupabaseService().getLocations();
    if (mounted) {
      setState(() => _locations = locs);
    }
    await _loadItems();
  }

  Future<void> _loadItems() async {
    setState(() => _isLoading = true);
    final results = await SupabaseService().getItems(
      reportType: _selectedType,
      categoryId: _categoryIdForChip(_selectedChip),
      locationId: _selectedLocationId,
      searchQuery: _searchController.text.trim(),
    );
    if (mounted) {
      setState(() {
        _items = results;
        _isLoading = false;
      });
    }
  }

  Future<void> _openFilterSheet() async {
    await showModalBottomSheet<void>(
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
                  'Filter Listings',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text('Report Type', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final type in ['All', 'Found', 'Lost'])
                      ChoiceChip(
                        label: Text(type),
                        selected: _selectedType == type,
                        selectedColor: AppColors.darkGreen,
                        labelStyle: TextStyle(
                          color: _selectedType == type ? Colors.white : AppColors.textPrimary,
                        ),
                        onSelected: (_) {
                          setModalState(() => _selectedType = type);
                          setState(() => _selectedType = type);
                          _loadItems();
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text('Campus Location', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String?>(
                  initialValue: _selectedLocationId,
                  decoration: const InputDecoration(hintText: 'All Locations'),
                  items: [
                    const DropdownMenuItem<String?>(value: null, child: Text('All Locations')),
                    for (final l in _locations)
                      DropdownMenuItem<String?>(
                        value: l.locationId,
                        child: Text(l.nodeName),
                      ),
                  ],
                  onChanged: (val) {
                    setModalState(() => _selectedLocationId = val);
                    setState(() => _selectedLocationId = val);
                    _loadItems();
                  },
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Apply'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Pinned dark green header + sticky search bar (never covered when scrolling)
          Container(
            color: AppColors.darkGreen,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CmuFindItLogo(height: 30),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _searchController,
                      onChanged: (_) => _loadItems(),
                      decoration: InputDecoration(
                        hintText: 'Search items, categories, locations',
                        hintStyle: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13.5,
                        ),
                        prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  _loadItems();
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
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
                          borderSide: const BorderSide(color: AppColors.gold, width: 1.5),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Pinned filter chips row
          Container(
            color: AppColors.creamBackground,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final chip in ['All', 'IDs', 'Electronics', 'Wallet'])
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(chip),
                              selected: _selectedChip == chip,
                              showCheckmark: false,
                              selectedColor: AppColors.darkGreen,
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                                side: BorderSide(
                                  color: _selectedChip == chip
                                      ? AppColors.darkGreen
                                      : AppColors.borderLight,
                                ),
                              ),
                              labelStyle: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: _selectedChip == chip
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                              onSelected: (_) {
                                setState(() => _selectedChip = chip);
                                _loadItems();
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: _openFilterSheet,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: (_selectedType != 'All' || _selectedLocationId != null)
                          ? AppColors.softGreen
                          : Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: const Icon(Icons.tune, size: 18, color: AppColors.darkGreen),
                  ),
                ),
              ],
            ),
          ),

          // Scrollable feed
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadItems,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _items.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(24),
                          children: [
                            const SizedBox(height: 60),
                            Icon(Icons.search_off_rounded, size: 54, color: Colors.grey[400]),
                            const SizedBox(height: 12),
                            const Text(
                              'No matching items found.',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                            ),
                          ],
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                          itemCount: _items.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final item = _items[index];
                            return ItemCard(
                              item: item,
                              onTap: () async {
                                final result = await Navigator.push<int>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ItemDetailScreen(
                                      item: item,
                                      onNavigateTab: widget.onNavigateTab,
                                    ),
                                  ),
                                );
                                if (result != null && mounted) {
                                  widget.onNavigateTab(result);
                                } else {
                                  _loadItems();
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
