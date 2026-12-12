import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/item_record_model.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';
import '../widgets/cmu_bottom_nav.dart';
import '../widgets/cmu_logo.dart';
import '../widgets/item_photo_view.dart';
import 'claim_flow_screens.dart';

class MatchesScreen extends StatefulWidget {
  final int refreshSeed;
  final void Function(int) onNavigateTab;

  const MatchesScreen({
    super.key,
    required this.refreshSeed,
    required this.onNavigateTab,
  });

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  List<MatchLead> _leads = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMatches();
  }

  @override
  void didUpdateWidget(covariant MatchesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshSeed != widget.refreshSeed) {
      _loadMatches();
    }
  }

  Future<void> _loadMatches() async {
    setState(() => _isLoading = true);
    final userId = SupabaseService().currentUser?.userId ?? 'usr-student-001';
    final leads = await SupabaseService().getPotentialMatchesForUser(userId);
    if (mounted) {
      setState(() {
        _leads = leads;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const CmuFindItLogo(height: 30)),
      body: RefreshIndicator(
        onRefresh: _loadMatches,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.softGreen,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.primaryGreen.withValues(alpha: 0.2)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info, size: 18, color: AppColors.primaryGreen),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Suggested leads based on item name, category, and location — not proof of ownership',
                      style: TextStyle(fontSize: 12, color: AppColors.darkGreen),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_leads.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(Icons.join_inner, size: 48, color: Colors.grey[400]),
                      const SizedBox(height: 12),
                      const Text(
                        'No potential matches yet',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15.5),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'File a Lost Item report so CMU FindIt can surface matching Found items here.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton(
                        onPressed: () => widget.onNavigateTab(2),
                        child: const Text('Report Lost Item'),
                      ),
                    ],
                  ),
                ),
              )
            else
              for (final lead in _leads) ...[
                _MatchLeadCard(
                  lead: lead,
                  onCompare: () async {
                    final tabTarget = await Navigator.push<int>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MatchingItemsScreen(lead: lead),
                      ),
                    );
                    if (tabTarget != null && mounted) {
                      widget.onNavigateTab(tabTarget);
                    } else {
                      _loadMatches();
                    }
                  },
                ),
                const SizedBox(height: 14),
              ],
          ],
        ),
      ),
    );
  }
}

class _MatchLeadCard extends StatelessWidget {
  final MatchLead lead;
  final VoidCallback onCompare;

  const _MatchLeadCard({required this.lead, required this.onCompare});

  @override
  Widget build(BuildContext context) {
    final lost = lead.lostReport;
    final first = lead.candidates.first;
    final dateStr = DateFormat('MMM d, yyyy').format(first.incidentDateTime);

    final sameLocation = first.incidentLocationId == lost.incidentLocationId;
    final matchReason = sameLocation ? 'Name + Location match' : 'Category + Location';

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Your lost item: ${lost.itemName}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                ItemPhotoView(
                  imageUrl: first.imageUrl,
                  width: 70,
                  height: 70,
                  borderRadius: 12,
                  placeholderIconSize: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        first.itemName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14.5,
                          color: AppColors.darkGreen,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Found • ${first.incidentLocationName ?? 'Campus'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                      Text(
                        dateStr,
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.softGreen,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          matchReason,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: onCompare,
              child: const Text('Compare / Claim'),
            ),
          ],
        ),
      ),
    );
  }
}

class MatchingItemsScreen extends StatefulWidget {
  final MatchLead lead;

  const MatchingItemsScreen({super.key, required this.lead});

  @override
  State<MatchingItemsScreen> createState() => _MatchingItemsScreenState();
}

class _MatchingItemsScreenState extends State<MatchingItemsScreen> {
  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    if (index < 0 || index >= widget.lead.candidates.length) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final lost = widget.lead.lostReport;
    final candidates = widget.lead.candidates;
    final lostDateStr = DateFormat('MMM d, yyyy').format(lost.incidentDateTime);

    return Scaffold(
      appBar: AppBar(title: const Text('Matching Items')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your Lost Item',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        ItemPhotoView(
                          imageUrl: lost.imageUrl,
                          width: 94,
                          height: 94,
                          borderRadius: 12,
                          placeholderIconSize: 34,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _LabeledValue('Item Name', lost.itemName),
                              const SizedBox(height: 4),
                              _LabeledValue('Category', lost.categoryName ?? 'General'),
                              const SizedBox(height: 4),
                              _LabeledValue('Date Lost', lostDateStr),
                              const SizedBox(height: 4),
                              _LabeledValue(
                                'Campus Location',
                                lost.incidentLocationName ?? 'Campus',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 4, 6, 14),
              child: Row(
                children: [
                  _CircleArrowButton(
                    icon: Icons.arrow_back,
                    enabled: _currentPage > 0,
                    onTap: () => _goToPage(_currentPage - 1),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: candidates.length,
                      onPageChanged: (idx) => setState(() => _currentPage = idx),
                      itemBuilder: (context, index) {
                        final ItemRecordModel candidate = candidates[index];
                        final dateStr = DateFormat('MMM d, yyyy').format(candidate.incidentDateTime);
                        final sameLoc = candidate.incidentLocationId == lost.incidentLocationId;

                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Suggested found item • ${index + 1} of ${candidates.length}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppColors.softGreen,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      sameLoc ? 'Name + Location match' : 'Category + Location',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primaryGreen,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ItemPhotoView(
                                      imageUrl: candidate.imageUrl,
                                      width: 82,
                                      height: 82,
                                      borderRadius: 12,
                                      placeholderIconSize: 32,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          _LabeledValue('Item Name', candidate.itemName),
                                          const SizedBox(height: 4),
                                          _LabeledValue(
                                            'Category',
                                            candidate.categoryName ?? 'General',
                                          ),
                                          const SizedBox(height: 4),
                                          _LabeledValue('Date Found', dateStr),
                                          const SizedBox(height: 4),
                                          _LabeledValue(
                                            'Holding Location',
                                            candidate.holdingLocationName ?? 'Main Gate Guard Post',
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                ElevatedButton(
                                  onPressed: () async {
                                    final tabTarget = await Navigator.push<int>(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ProofOfOwnershipScreen(item: candidate),
                                      ),
                                    );
                                    if (tabTarget != null && context.mounted) {
                                      Navigator.pop(context, tabTarget);
                                    }
                                  },
                                  child: const Text('Claim This Item'),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  _CircleArrowButton(
                    icon: Icons.arrow_forward,
                    enabled: _currentPage < candidates.length - 1,
                    onTap: () => _goToPage(_currentPage + 1),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: CmuBottomNavBar(
        currentIndex: 3,
        onTap: (idx) => Navigator.pop(context, idx),
      ),
    );
  }
}

class _LabeledValue extends StatelessWidget {
  final String label;
  final String value;

  const _LabeledValue(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
        ),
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

class _CircleArrowButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _CircleArrowButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(
            color: enabled ? AppColors.darkGreen : AppColors.borderLight,
          ),
        ),
        child: Icon(
          icon,
          size: 16,
          color: enabled ? AppColors.darkGreen : Colors.grey[400],
        ),
      ),
    );
  }
}
