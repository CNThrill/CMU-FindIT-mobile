import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/claim_model.dart';
import '../models/item_record_model.dart';
import '../models/status_log_model.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';
import '../widgets/cmu_bottom_nav.dart';
import '../widgets/cmu_logo.dart';
import 'claim_flow_screens.dart';

class MyActivityScreen extends StatefulWidget {
  final int refreshSeed;
  final void Function(int)? onNavigateTab;

  const MyActivityScreen({
    super.key,
    this.refreshSeed = 0,
    this.onNavigateTab,
  });

  @override
  State<MyActivityScreen> createState() => _MyActivityScreenState();
}

class _MyActivityScreenState extends State<MyActivityScreen> {
  String _filter = 'All'; // All, My Reports, My Claims
  List<ItemRecordModel> _myReports = [];
  List<ClaimModel> _myClaims = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadActivity();
  }

  @override
  void didUpdateWidget(covariant MyActivityScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshSeed != widget.refreshSeed) {
      _loadActivity();
    }
  }

  Future<void> _loadActivity() async {
    setState(() => _isLoading = true);
    final userId = SupabaseService().currentUser?.userId ?? 'usr-student-001';
    final reports = await SupabaseService().getUserReports(userId);
    final claims = await SupabaseService().getUserClaims(userId);
    if (mounted) {
      setState(() {
        _myReports = reports;
        _myClaims = claims;
        _isLoading = false;
      });
    }
  }

  List<_ActivityEntry> _buildEntries() {
    final entries = <_ActivityEntry>[];
    if (_filter == 'All' || _filter == 'My Reports') {
      for (final r in _myReports) {
        entries.add(
          _ActivityEntry(
            title: r.itemName,
            kind: 'Report',
            location: r.incidentLocationName ?? 'Campus',
            date: r.incidentDateTime,
            status: r.currentStatus,
            rejectionReason: r.rejectionReason,
            report: r,
          ),
        );
      }
    }
    if (_filter == 'All' || _filter == 'My Claims') {
      for (final c in _myClaims) {
        entries.add(
          _ActivityEntry(
            title: c.itemName ?? 'Claimed Item',
            kind: 'Claim',
            location: c.holdingLocationName ?? 'Security Office',
            date: c.lastModified ?? DateTime.now(),
            status: c.claimStatus == 'UnderVerification'
                ? 'Under Verification'
                : (c.claimStatus == 'Approved'
                    ? 'Approved for Release'
                    : c.claimStatus),
            claim: c,
          ),
        );
      }
    }
    entries.sort((a, b) => b.date.compareTo(a.date));
    return entries;
  }

  Future<void> _openEntry(_ActivityEntry entry) async {
    if (entry.claim != null) {
      final tab = await Navigator.push<int>(
        context,
        MaterialPageRoute(
          builder: (_) => ClaimDetailScreen(claim: entry.claim!),
        ),
      );
      if (!mounted) return;
      if (tab != null && widget.onNavigateTab != null) {
        widget.onNavigateTab!(tab);
      } else {
        _loadActivity();
      }
      return;
    }

    final report = entry.report;
    if (report == null) return;
    final submitAgain = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(report.itemName),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Report ID: ${report.itemId}'),
              Text('Type: ${report.reportType}'),
              Text('Status: ${report.currentStatus}'),
              Text('Location: ${report.incidentLocationName ?? 'Campus'}'),
              const SizedBox(height: 10),
              Text(report.description),
              if (report.currentStatus == 'Rejected' &&
                  (report.rejectionReason?.isNotEmpty ?? false)) ...[
                const SizedBox(height: 12),
                const Text(
                  'Reason for rejection',
                  style: TextStyle(
                    color: AppColors.dangerRed,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(report.rejectionReason!),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Close'),
          ),
          if (report.currentStatus == 'Rejected')
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Report again'),
            ),
        ],
      ),
    );
    if (submitAgain == true && mounted && widget.onNavigateTab != null) {
      widget.onNavigateTab!(2);
    }
  }

  @override
  Widget build(BuildContext context) {
    final entries = _buildEntries();
    final now = DateTime.now();
    final recent =
        entries.where((e) => now.difference(e.date).inDays < 2).toList();
    final pastWeek =
        entries.where((e) => now.difference(e.date).inDays >= 2).toList();

    return Scaffold(
      appBar: AppBar(title: const CmuFindItLogo(height: 30)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                for (final f in ['All', 'My Reports', 'My Claims'])
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: ChoiceChip(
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
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _loadActivity,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                      children: [
                        if (entries.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(32),
                            child: Center(
                              child: Text(
                                'No activity recorded yet.',
                                style:
                                    TextStyle(color: AppColors.textSecondary),
                              ),
                            ),
                          ),
                        if (recent.isNotEmpty) ...[
                          const Padding(
                            padding: EdgeInsets.only(bottom: 8),
                            child: Text(
                              'Recent',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                                color: AppColors.darkGreen,
                              ),
                            ),
                          ),
                          for (final e in recent) ...[
                            _ActivityRowCard(
                              entry: e,
                              onTap: () => _openEntry(e),
                            ),
                            const SizedBox(height: 10),
                          ],
                        ],
                        if (pastWeek.isNotEmpty) ...[
                          const Padding(
                            padding: EdgeInsets.only(top: 6, bottom: 8),
                            child: Text(
                              'Past week',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                                color: AppColors.darkGreen,
                              ),
                            ),
                          ),
                          for (final e in pastWeek) ...[
                            _ActivityRowCard(
                              entry: e,
                              onTap: () => _openEntry(e),
                            ),
                            const SizedBox(height: 10),
                          ],
                        ],
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ActivityEntry {
  final String title;
  final String kind;
  final String location;
  final DateTime date;
  final String status;
  final String? rejectionReason;
  final ClaimModel? claim;
  final ItemRecordModel? report;

  _ActivityEntry({
    required this.title,
    required this.kind,
    required this.location,
    required this.date,
    required this.status,
    this.rejectionReason,
    this.claim,
    this.report,
  });
}

class _ActivityRowCard extends StatelessWidget {
  final _ActivityEntry entry;
  final VoidCallback? onTap;

  const _ActivityRowCard({required this.entry, this.onTap});

  Color _dotColor(String s) {
    if (s == 'Reported') return AppColors.gold;
    if (s == 'Under Verification') return const Color(0xFFD97706);
    if (s == 'Found' || s == 'Approved for Release') {
      return AppColors.primaryGreen;
    }
    if (s == 'Claimed' || s == 'Released') return AppColors.darkGreen;
    if (s == 'Rejected') return AppColors.dangerRed;
    return AppColors.primaryGreen;
  }

  Color _badgeBg(String s) {
    if (s == 'Reported') return const Color(0xFFFFF3CD);
    if (s == 'Under Verification') return const Color(0xFFFFECD9);
    if (s == 'Found' || s == 'Approved for Release') return AppColors.softGreen;
    if (s == 'Claimed' || s == 'Released') return AppColors.darkGreen;
    if (s == 'Rejected') return const Color(0xFFFEE4E2);
    return AppColors.softGreen;
  }

  Color _badgeFg(String s) {
    if (s == 'Reported') return const Color(0xFF8A6500);
    if (s == 'Under Verification') return const Color(0xFFB54708);
    if (s == 'Found' || s == 'Approved for Release') {
      return AppColors.primaryGreen;
    }
    if (s == 'Claimed' || s == 'Released') return Colors.white;
    if (s == 'Rejected') return AppColors.dangerRed;
    return AppColors.primaryGreen;
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMM d').format(entry.date);

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _dotColor(entry.status),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13.5,
                              color: AppColors.darkGreen,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(
                            color: _badgeBg(entry.status),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            entry.status,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: _badgeFg(entry.status),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.softGreen,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            entry.kind,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryGreen,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${entry.location} • $dateStr',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (entry.status == 'Rejected' &&
                        (entry.rejectionReason?.isNotEmpty ?? false)) ...[
                      const SizedBox(height: 7),
                      Text(
                        'Reason: ${entry.rejectionReason}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.dangerRed,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ClaimDetailScreen extends StatefulWidget {
  final ClaimModel claim;

  const ClaimDetailScreen({super.key, required this.claim});

  @override
  State<ClaimDetailScreen> createState() => _ClaimDetailScreenState();
}

class _ClaimDetailScreenState extends State<ClaimDetailScreen> {
  late ClaimModel _claim;
  List<StatusLogModel> _logs = [];

  @override
  void initState() {
    super.initState();
    _claim = widget.claim;
    _refreshClaimDetails();
  }

  Future<void> _refreshClaimDetails() async {
    try {
      final service = SupabaseService();
      final results = await Future.wait([
        service.getClaimById(_claim.claimId),
        service.getStatusLogsForItem(_claim.itemId),
      ]);
      if (!mounted) return;
      setState(() {
        final freshClaim = results[0] as ClaimModel?;
        if (freshClaim != null) _claim = freshClaim;
        _logs = results[1] as List<StatusLogModel>;
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not refresh claim status: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isApproved = _claim.claimStatus == 'Approved';
    final isRejected = _claim.claimStatus == 'Rejected';
    final isClaimed =
        _claim.claimStatus == 'Claimed' || _claim.claimStatus == 'Released';
    final dateStr =
        DateFormat('MMM d, yyyy').format(_claim.lastModified ?? DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Claim Details'),
        actions: [
          IconButton(
            tooltip: 'Refresh status',
            onPressed: _refreshClaimDetails,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: AppColors.imagePlaceholder,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.landscape_outlined,
                      size: 28,
                      color: Color(0xFF8B8B83),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _claim.itemName ?? 'Claimed Item',
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${_claim.holdingLocationName ?? 'Security Office'} • $dateStr',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Claim ${_claim.claimId}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isRejected
                                ? AppColors.dangerRed
                                : AppColors.primaryGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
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
                      style: TextStyle(
                          color: AppColors.textSecondary, fontSize: 13),
                    )
                  else
                    for (var i = 0; i < _logs.length; i++)
                      _TimelineRow(
                        title: _logs[i].lifecycleState,
                        subtitle: DateFormat('MMM d, h:mm a')
                            .format(_logs[i].timestamp),
                        isRejected: _logs[i]
                            .lifecycleState
                            .toLowerCase()
                            .contains('reject'),
                        isLast: i == _logs.length - 1,
                      ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (isRejected)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.dangerRed, width: 1.2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Rejection Reason',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: AppColors.dangerRed,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _claim.rejectionReason ??
                        'The ownership details provided did not match the item records.',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textPrimary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'You may submit a new claim with more specific evidence from the item listing.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Claim ID: ${_claim.claimId}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () async {
                      final item = ItemRecordModel(
                        itemId: _claim.itemId,
                        reporterId: '',
                        categoryId: '',
                        itemName: _claim.itemName ?? 'Found Item',
                        reportType: 'Found',
                        description: '',
                        incidentLocationId: '',
                        incidentDateTime: DateTime.now(),
                        currentStatus: 'UnderVerification',
                        holdingLocationName: _claim.holdingLocationName,
                      );
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProofOfOwnershipScreen(item: item),
                        ),
                      );
                      if (context.mounted) Navigator.pop(context);
                    },
                    child: const Text('Resubmit Stronger Evidence'),
                  ),
                ],
              ),
            ),
          if (isApproved)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.softGreen,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primaryGreen),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pickup Instructions',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: AppColors.darkGreen,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _claim.pickupInstructions ??
                        'Present your CMU ID at ${_claim.holdingLocationName ?? 'the Security Office'} to collect your item.',
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Show these instructions to security staff when collecting the item. Staff will confirm the release in the Admin app.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          if (isClaimed)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.darkGreen,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                children: [
                  Icon(Icons.verified_rounded, color: AppColors.gold, size: 28),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Claimed',
                          style: TextStyle(
                            color: AppColors.gold,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          'Collected at Security Office',
                          style: TextStyle(color: Colors.white, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: CmuBottomNavBar(
        currentIndex: 1,
        onTap: (idx) => Navigator.pop(context, idx),
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isRejected;
  final bool isLast;

  const _TimelineRow({
    required this.title,
    required this.subtitle,
    required this.isRejected,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color:
                      isRejected ? AppColors.dangerRed : AppColors.primaryGreen,
                  shape: BoxShape.circle,
                ),
                child: isRejected
                    ? const Icon(Icons.close, size: 14, color: Colors.white)
                    : null,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    color: AppColors.borderLight,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13.5,
                      color: isRejected
                          ? AppColors.dangerRed
                          : AppColors.darkGreen,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
