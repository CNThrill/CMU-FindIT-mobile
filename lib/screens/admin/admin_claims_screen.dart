import 'package:flutter/material.dart';
import '../../models/claim_model.dart';
import '../../services/supabase_service.dart';
import '../../theme/app_theme.dart';
import 'admin_claim_actions_screens.dart';

class AdminClaimsScreen extends StatefulWidget {
  final int refreshSeed;
  final void Function(int) onNavigateTab;

  const AdminClaimsScreen({
    super.key,
    required this.refreshSeed,
    required this.onNavigateTab,
  });

  @override
  State<AdminClaimsScreen> createState() => _AdminClaimsScreenState();
}

class _AdminClaimsScreenState extends State<AdminClaimsScreen> {
  final _searchController = TextEditingController();
  String _filter = 'Under Verif.'; // Under Verif., Approved, Claimed, Rejected
  List<ClaimModel> _claims = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadClaims();
  }

  @override
  void didUpdateWidget(covariant AdminClaimsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshSeed != widget.refreshSeed) {
      _loadClaims();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadClaims() async {
    setState(() => _isLoading = true);
    final list = await SupabaseService().getAllClaims(
      statusFilter: _filter,
      searchQuery: _searchController.text.trim(),
    );
    if (mounted) {
      setState(() {
        _claims = list;
        _isLoading = false;
      });
    }
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'RS';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final staffName = SupabaseService().currentUser?.fullName ?? 'Officer R. Santos';
    return Scaffold(
      body: Column(
        children: [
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
                            const Text(
                              'Claim Reviews',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Campus Security • Admin',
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
                      onChanged: (_) => _loadClaims(),
                      decoration: InputDecoration(
                        hintText: 'Search Claim ID, Item ID, or claimant',
                        hintStyle: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                        prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  _loadClaims();
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(vertical: 11),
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

          // Pinned filter pills
          Container(
            color: AppColors.creamBackground,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final f in ['Under Verif.', 'Approved', 'Claimed', 'Rejected'])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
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
                          _loadClaims();
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),

          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadClaims,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _claims.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(24),
                          children: const [
                            SizedBox(height: 60),
                            Center(
                              child: Text(
                                'No claims in this category.',
                                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                              ),
                            ),
                          ],
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                          itemCount: _claims.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final claim = _claims[index];
                            return _AdminClaimCard(
                              claim: claim,
                              onTap: () async {
                                final tab = await Navigator.push<int>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ReviewClaimScreen(claim: claim),
                                  ),
                                );
                                if (tab != null && mounted) {
                                  widget.onNavigateTab(tab);
                                } else {
                                  _loadClaims();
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

class _AdminClaimCard extends StatelessWidget {
  final ClaimModel claim;
  final VoidCallback onTap;

  const _AdminClaimCard({required this.claim, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final status = claim.claimStatus;
    String statusText = status;
    Color badgeBg = AppColors.softGold;
    Color badgeFg = const Color(0xFF8A6500);

    if (status == 'UnderVerification' || status == 'Pending') {
      statusText = 'Under Verification';
      badgeBg = const Color(0xFFFFECD9);
      badgeFg = const Color(0xFFB54708);
    } else if (status == 'Approved') {
      statusText = 'Approved for Release';
      badgeBg = AppColors.softGreen;
      badgeFg = AppColors.primaryGreen;
    } else if (status == 'Claimed' || status == 'Released') {
      statusText = 'Claimed';
      badgeBg = AppColors.darkGreen;
      badgeFg = Colors.white;
    } else if (status == 'Rejected') {
      statusText = 'Rejected';
      badgeBg = const Color(0xFFFEE4E2);
      badgeFg = AppColors.dangerRed;
    }

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Container(
                width: 140,
                height: 86,
                decoration: BoxDecoration(
                  color: AppColors.imagePlaceholder,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.landscape_outlined,
                  size: 36,
                  color: Color(0xFF8B8B83),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.primaryGreen, width: 1.2),
                ),
                child: Text(
                  claim.claimId,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkGreen,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.tagFill,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      claim.itemName ?? 'Claimed Item',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                        color: AppColors.darkGreen,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Claimant: ${claim.claimantName ?? 'CMU Student'} • ID ${claim.claimantCmuId ?? '2023-30123'}',
                      style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        statusText,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: badgeFg,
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
  }
}
