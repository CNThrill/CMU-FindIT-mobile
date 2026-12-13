import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import '../models/location_model.dart';
import '../models/category_model.dart';
import '../models/item_record_model.dart';
import '../models/claim_model.dart';
import '../models/status_log_model.dart';

class MatchLead {
  final ItemRecordModel lostReport;
  final List<ItemRecordModel> candidates;

  MatchLead({required this.lostReport, required this.candidates});
}

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  SupabaseClient? _client;
  bool _useMock = true;
  int _sequence = 43;
  final Random _idRandom = Random.secure();

  UserModel? _currentUser;
  final List<LocationModel> _locations = [];
  final List<CategoryModel> _categories = [];
  final List<ItemRecordModel> _items = [];
  final List<ClaimModel> _claims = [];
  final List<StatusLogModel> _logs = [];

  bool get isMockMode => _useMock;
  UserModel? get currentUser => _currentUser;
  String? get currentAuthEmail => _client?.auth.currentUser?.email;

  String _newLiveId(String prefix) {
    // Client-side counters reset on app restart and can collide with existing
    // database rows. Combine the current microsecond timestamp with a random
    // suffix so independently installed clients can create IDs safely.
    final timestamp = DateTime.now().microsecondsSinceEpoch;
    final nonce = _idRandom.nextInt(1000000).toString().padLeft(6, '0');
    return '$prefix-$timestamp-$nonce';
  }

  Future<void> initialize(
      {String? supabaseUrl, String? supabaseAnonKey}) async {
    if (supabaseUrl != null &&
        supabaseAnonKey != null &&
        supabaseUrl.isNotEmpty &&
        supabaseAnonKey.isNotEmpty &&
        !supabaseUrl.contains('YOUR_SUPABASE')) {
      try {
        await Supabase.initialize(
          url: supabaseUrl,
          publishableKey: supabaseAnonKey,
        );
        _client = Supabase.instance.client;
        _useMock = false;
        if (kDebugMode) {
          print('Supabase connected successfully.');
        }
      } catch (e) {
        if (kDebugMode) {
          print('Supabase init failed, falling back to mock mode: $e');
        }
        _useMock = true;
      }
    } else {
      _useMock = true;
    }

    if (_useMock) {
      _seedMockData();
    }
  }

  void _seedMockData() {
    _locations.clear();
    _locations.addAll([
      LocationModel(
          locationId: 'LOC-01',
          nodeName: 'Main Gate Guard Post',
          nodeType: 'GuardStation'),
      LocationModel(
          locationId: 'LOC-02',
          nodeName: 'University Library Post',
          nodeType: 'GuardStation'),
      LocationModel(
          locationId: 'LOC-03',
          nodeName: 'College of Information Sciences',
          nodeType: 'CollegeBuilding'),
      LocationModel(
          locationId: 'LOC-04',
          nodeName: 'College of Engineering Post',
          nodeType: 'GuardStation'),
      LocationModel(
          locationId: 'LOC-05',
          nodeName: 'University Grandstand / Oval',
          nodeType: 'CommonArea'),
      LocationModel(
          locationId: 'LOC-06',
          nodeName: 'Administration Building Guard Post',
          nodeType: 'GuardStation'),
    ]);

    _categories.clear();
    _categories.addAll([
      CategoryModel(
          categoryId: 'CAT-01',
          categoryName: 'IDs & Cards',
          tierLevel: 'Primary'),
      CategoryModel(
          categoryId: 'CAT-02',
          categoryName: 'Electronics & Gadgets',
          tierLevel: 'Primary'),
      CategoryModel(
          categoryId: 'CAT-03',
          categoryName: 'Bags & Wallets',
          tierLevel: 'Primary'),
      CategoryModel(
          categoryId: 'CAT-04',
          categoryName: 'Tumblers & Bottles',
          tierLevel: 'Primary'),
      CategoryModel(
          categoryId: 'CAT-05',
          categoryName: 'Books & School Supplies',
          tierLevel: 'Primary'),
      CategoryModel(
          categoryId: 'CAT-06',
          categoryName: 'Personal Accessories',
          tierLevel: 'Primary'),
    ]);

    _currentUser = UserModel(
      userId: 'usr-student-001',
      cmuIdNumber: '2023-30123',
      fullName: 'Marc Randolph H. Arpon',
      role: 'Student',
      contactInfo: 'm.arpon@cmu.edu.ph',
    );

    _items.clear();
    _items.addAll([
      ItemRecordModel(
        itemId: 'CMU-F-0038',
        reporterId: 'usr-guard-01',
        categoryId: 'CAT-04',
        itemName: 'Hydro Flask Water Tumbler (Black, 32oz)',
        reportType: 'Found',
        description:
            'Black insulated tumbler found near the bleachers. Specific sticker details withheld for verification.',
        incidentLocationId: 'LOC-05',
        incidentDateTime:
            DateTime.now().subtract(const Duration(days: 1, hours: 3)),
        holdingLocationId: 'LOC-01',
        imageUrl: 'assets/images/tumbler.jpg',
        currentStatus: 'Found',
        categoryName: 'Tumblers & Bottles',
        incidentLocationName: 'University Grandstand / Oval',
        holdingLocationName: 'Main Gate Guard Post',
      ),
      ItemRecordModel(
        itemId: 'CMU-F-0039',
        reporterId: 'usr-student-02',
        categoryId: 'CAT-01',
        itemName: 'CMU Student ID Card',
        reportType: 'Found',
        description:
            'Undergraduate student ID found along the 2nd floor corridor. Name and ID number masked for privacy.',
        incidentLocationId: 'LOC-03',
        incidentDateTime: DateTime.now().subtract(const Duration(hours: 5)),
        holdingLocationId: 'LOC-03',
        imageUrl: 'assets/images/student_id.jpg',
        currentStatus: 'Found',
        categoryName: 'IDs & Cards',
        incidentLocationName: 'College of Information Sciences',
        holdingLocationName: 'College of Information Sciences',
      ),
      ItemRecordModel(
        itemId: 'CMU-F-0040',
        reporterId: 'usr-guard-02',
        categoryId: 'CAT-02',
        itemName: 'Casio Scientific Calculator (Black)',
        reportType: 'Found',
        description:
            'Scientific calculator left on a drafting table. Markings on the back cover withheld for owner verification.',
        incidentLocationId: 'LOC-04',
        incidentDateTime: DateTime.now().subtract(const Duration(hours: 9)),
        holdingLocationId: 'LOC-04',
        imageUrl: 'assets/images/calculator.jpg',
        currentStatus: 'Found',
        categoryName: 'Electronics & Gadgets',
        incidentLocationName: 'College of Engineering Post',
        holdingLocationName: 'College of Engineering Post',
      ),
      ItemRecordModel(
        itemId: 'CMU-F-0041',
        reporterId: 'usr-guard-03',
        categoryId: 'CAT-03',
        itemName: 'Brown Leather Bifold Wallet',
        reportType: 'Found',
        description:
            'Turned in at the University Library front desk. Contents are secured and masked.',
        incidentLocationId: 'LOC-02',
        incidentDateTime:
            DateTime.now().subtract(const Duration(days: 1, hours: 8)),
        holdingLocationId: 'LOC-02',
        imageUrl: 'assets/images/wallet.jpg',
        currentStatus: 'Found',
        categoryName: 'Bags & Wallets',
        incidentLocationName: 'University Library Post',
        holdingLocationName: 'University Library Post',
      ),
      ItemRecordModel(
        itemId: 'CMU-F-0042',
        reporterId: 'usr-guard-01',
        categoryId: 'CAT-06',
        itemName: 'Blue Foldable Umbrella',
        reportType: 'Found',
        description:
            'Compact blue umbrella left by the Main Gate waiting shed.',
        incidentLocationId: 'LOC-01',
        incidentDateTime:
            DateTime.now().subtract(const Duration(days: 2, hours: 4)),
        holdingLocationId: 'LOC-01',
        imageUrl: 'assets/images/umbrella.jpg',
        currentStatus: 'Found',
        categoryName: 'Personal Accessories',
        incidentLocationName: 'Main Gate Guard Post',
        holdingLocationName: 'Main Gate Guard Post',
      ),
      ItemRecordModel(
        itemId: 'CMU-L-0035',
        reporterId: 'usr-student-001',
        categoryId: 'CAT-02',
        itemName: 'Scientific Calculator (Casio fx-991EX)',
        reportType: 'Lost',
        description:
            'Black and white casing with handwritten initials "MRA" inside the slide cover.',
        incidentLocationId: 'LOC-04',
        incidentDateTime: DateTime.now().subtract(const Duration(days: 2)),
        holdingLocationId: null,
        imageUrl: 'assets/images/calculator.jpg',
        currentStatus: 'Reported',
        categoryName: 'Electronics & Gadgets',
        incidentLocationName: 'College of Engineering Post',
      ),
      ItemRecordModel(
        itemId: 'CMU-L-0036',
        reporterId: 'usr-student-001',
        categoryId: 'CAT-03',
        itemName: 'Leather Wallet (Dark Brown)',
        reportType: 'Lost',
        description:
            'Lost around the Library 2nd floor reading area. Contains bus pass and spare key.',
        incidentLocationId: 'LOC-02',
        incidentDateTime: DateTime.now().subtract(const Duration(days: 3)),
        holdingLocationId: null,
        imageUrl: 'assets/images/wallet.jpg',
        currentStatus: 'Reported',
        categoryName: 'Bags & Wallets',
        incidentLocationName: 'University Library Post',
      ),
      ItemRecordModel(
        itemId: 'CMU-F-0043',
        reporterId: 'usr-student-03',
        categoryId: 'CAT-02',
        itemName: 'Black Wireless Earbuds',
        reportType: 'Found',
        description:
            'Black wireless earbuds in a small black charging case. Found on a table near the second-floor reading area.',
        incidentLocationId: 'LOC-02',
        incidentDateTime: DateTime.now().subtract(const Duration(hours: 2)),
        holdingLocationId: 'LOC-01',
        imageUrl: 'assets/images/earbuds.jpg',
        currentStatus: 'Pending',
        categoryName: 'Electronics & Gadgets',
        incidentLocationName: 'University Library Post',
        holdingLocationName: 'Main Gate Guard Post',
      ),
      ItemRecordModel(
        itemId: 'CMU-L-0045',
        reporterId: 'usr-student-04',
        categoryId: 'CAT-04',
        itemName: 'Blue Water Bottle',
        reportType: 'Lost',
        description:
            'Insulated 1L blue tumbler last seen near the University Grandstand bleachers.',
        incidentLocationId: 'LOC-05',
        incidentDateTime: DateTime.now().subtract(const Duration(hours: 4)),
        holdingLocationId: null,
        imageUrl: 'assets/images/tumbler.jpg',
        currentStatus: 'Pending',
        categoryName: 'Tumblers & Bottles',
        incidentLocationName: 'University Grandstand / Oval',
      ),
    ]);

    _claims.clear();
    _claims.addAll([
      ClaimModel(
        claimId: 'CLM-2026-0018',
        itemId: 'CMU-F-0038',
        claimantId: 'usr-student-001',
        claimantName: 'Juan Dela Cruz',
        claimantCmuId: '22-0457',
        supportingEvidence:
            'Has a dent on the bottom rim and a "CMU Supreme Student Council" sticker.',
        claimStatus: 'UnderVerification',
        itemName: 'Hydro Flask Water Tumbler (Black, 32oz)',
        holdingLocationName: 'Main Gate Guard Post',
        lastModified: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      ClaimModel(
        claimId: 'CLM-2026-0021',
        itemId: 'CMU-F-0039',
        claimantId: 'usr-student-05',
        claimantName: 'Maria Reyes',
        claimantCmuId: '21-1180',
        supportingEvidence:
            'ID number 21-1180, BSIT-3C, wearing green CMU lanyard with silver clasp.',
        claimStatus: 'Approved',
        pickupInstructions:
            'Present valid CMU ID at Security Office, Admin Building. Mon-Fri, 8:00 AM–5:00 PM.',
        verifiedById: 'usr-admin-01',
        itemName: 'CMU Student ID Card',
        holdingLocationName: 'College of Information Sciences',
        lastModified: DateTime.now().subtract(const Duration(hours: 4)),
      ),
      ClaimModel(
        claimId: 'CLM-2026-0015',
        itemId: 'CMU-F-0042',
        claimantId: 'usr-student-001',
        claimantName: 'Marc Randolph H. Arpon',
        claimantCmuId: '2023-30123',
        supportingEvidence:
            'Handle has a white cord loop and small initials written inside the strap.',
        claimStatus: 'Approved',
        pickupInstructions:
            'Present your valid CMU Student ID at the Main Gate Guard Post (7:00 AM - 5:00 PM) and reference Claim ID CLM-2026-0015.',
        verifiedById: 'guard-01',
        itemName: 'Blue Foldable Umbrella',
        holdingLocationName: 'Main Gate Guard Post',
        lastModified: DateTime.now().subtract(const Duration(hours: 6)),
      ),
      ClaimModel(
        claimId: 'CLM-2026-0011',
        itemId: 'CMU-F-0039',
        claimantId: 'usr-student-001',
        claimantName: 'Marc Randolph H. Arpon',
        claimantCmuId: '2023-30123',
        supportingEvidence:
            'Lost my ID near the CIS corridor yesterday afternoon.',
        claimStatus: 'Rejected',
        rejectionReason:
            'Provided details did not match the cardholder name and ID number on file. Please resubmit with your exact ID number and lanyard description.',
        verifiedById: 'guard-02',
        itemName: 'CMU Student ID Card',
        holdingLocationName: 'College of Information Sciences',
        lastModified: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ]);

    _logs.clear();
    _logs.addAll([
      StatusLogModel(
        logId: 'LOG-101',
        itemId: 'CMU-F-0042',
        updatedById: 'guard-01',
        lifecycleState: 'Found & Logged',
        timestamp: DateTime.now().subtract(const Duration(days: 2, hours: 4)),
      ),
      StatusLogModel(
        logId: 'LOG-102',
        itemId: 'CMU-F-0042',
        updatedById: 'usr-student-001',
        lifecycleState: 'Claim Submitted',
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
      ),
      StatusLogModel(
        logId: 'LOG-103',
        itemId: 'CMU-F-0042',
        updatedById: 'guard-01',
        lifecycleState: 'Approved for Pickup',
        timestamp: DateTime.now().subtract(const Duration(hours: 6)),
      ),
      StatusLogModel(
        logId: 'LOG-104',
        itemId: 'CMU-F-0038',
        updatedById: 'usr-student-001',
        lifecycleState: 'Under Verification',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      StatusLogModel(
        logId: 'LOG-105',
        itemId: 'CMU-F-0039',
        updatedById: 'guard-02',
        lifecycleState: 'Claim Rejected',
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ]);
  }

  // ---------------- AUTHENTICATION ----------------
  Future<UserModel?> login({
    required String email,
    required String password,
  }) async {
    // Clear any profile left by a previous session before authenticating.
    // This prevents a new account from temporarily rendering the old account.
    _currentUser = null;
    if (_useMock) {
      _currentUser = UserModel(
        userId: 'usr-student-001',
        cmuIdNumber: '2023-30123',
        fullName: 'Marc Randolph H. Arpon',
        role: 'Student',
        contactInfo: email.isNotEmpty ? email : 'm.arpon@cmu.edu.ph',
      );
      return _currentUser;
    } else {
      final res = await _client!.auth.signInWithPassword(
        email: email,
        password: password,
      );
      if (res.user != null) {
        final profile = await _client!
            .from('User')
            .select()
            .eq('UserID', res.user!.id)
            .maybeSingle();
        if (profile != null) {
          _currentUser = UserModel.fromMap(profile);
          return _currentUser;
        }

        // Keep the signed-in account usable even when its profile row was not
        // created by an older sign-up attempt. The UUID comes from Auth and
        // is therefore still the correct owner for reports and claims.
        final metadata = res.user!.userMetadata ?? const <String, dynamic>{};
        final fallback = UserModel(
          userId: res.user!.id,
          cmuIdNumber:
              (metadata['cmu_id_number'] ?? metadata['cmuid_number'] ?? '')
                  .toString(),
          fullName:
              (metadata['full_name'] ?? metadata['name'] ?? '').toString(),
          role: (metadata['role'] ?? 'Student').toString(),
          contactInfo: res.user!.email ?? email,
        );
        try {
          await _client!.from('User').insert(fallback.toMap());
        } catch (_) {
          // A restrictive insert policy should not make the authenticated
          // account display another user's profile.
        }
        _currentUser = fallback;
        return _currentUser;
      }
      return null;
    }
  }

  Future<UserModel?> register({
    required String email,
    required String password,
    required String fullName,
    required String cmuIdNumber,
    required String role,
  }) async {
    if (_useMock) {
      _currentUser = UserModel(
        userId: 'usr-${DateTime.now().millisecondsSinceEpoch}',
        cmuIdNumber: cmuIdNumber,
        fullName: fullName,
        role: role,
        contactInfo: email,
      );
      return _currentUser;
    } else {
      final res = await _client!.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': fullName,
          'cmu_id_number': cmuIdNumber,
          'role': role,
        },
      );
      if (res.user != null) {
        final user = UserModel(
          userId: res.user!.id,
          cmuIdNumber: cmuIdNumber,
          fullName: fullName,
          role: role,
          contactInfo: email,
        );
        // Keep the application retry-safe. A repeated registration callback
        // updates the same Auth-owned profile instead of creating duplicates.
        await _client!.from('User').upsert(user.toMap(), onConflict: 'UserID');
        _currentUser = user;
        return _currentUser;
      }
      return null;
    }
  }

  Future<UserModel?> updateProfile({
    required String fullName,
    required String cmuIdNumber,
    required String contactInfo,
  }) async {
    if (_currentUser == null) return null;
    final updated = UserModel(
      userId: _currentUser!.userId,
      cmuIdNumber: cmuIdNumber,
      fullName: fullName,
      role: _currentUser!.role,
      contactInfo: contactInfo,
    );
    if (_useMock) {
      _currentUser = updated;
      return _currentUser;
    } else {
      await _client!
          .from('User')
          .update(updated.toMap())
          .eq('UserID', _currentUser!.userId);
      _currentUser = updated;
      return _currentUser;
    }
  }

  Future<void> logout() async {
    if (!_useMock && _client != null) {
      await _client!.auth.signOut();
    }
    _currentUser = null;
  }

  /// Uploads raw image bytes to Supabase Storage in live mode, or encodes as a
  /// cross-platform data URI in mock/demo mode so uploaded photos render live.
  Future<String> uploadImageBytes(Uint8List bytes, String fileName) async {
    final lower = fileName.toLowerCase();
    final isPng = lower.endsWith('.png');
    final mime = isPng ? 'image/png' : 'image/jpeg';
    if (_useMock || _client == null) {
      return 'data:$mime;base64,${base64Encode(bytes)}';
    }
    final ext = isPng ? 'png' : 'jpg';
    final userId = _client!.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('Sign in before uploading a photo.');
    }
    final safeFileName = fileName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final path =
        '$userId/${DateTime.now().millisecondsSinceEpoch}_$safeFileName';
    await _client!.storage.from('item-images').uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: 'image/$ext'),
        );
    return _client!.storage.from('item-images').getPublicUrl(path);
  }

  // ---------------- METADATA ----------------
  Future<List<LocationModel>> getLocations() async {
    if (_useMock) return _locations;
    final res = await _client!.from('Location').select().order('NodeName');
    return (res as List).map((e) => LocationModel.fromMap(e)).toList();
  }

  Future<List<CategoryModel>> getCategories() async {
    if (_useMock) return _categories;
    final res = await _client!.from('Category').select().order('CategoryName');
    return (res as List).map((e) => CategoryModel.fromMap(e)).toList();
  }

  // ---------------- ITEM REPORTS ----------------
  Future<List<ItemRecordModel>> getItems({
    String? reportType,
    String? categoryId,
    String? locationId,
    String? searchQuery,
    bool includeAllStatuses = false,
  }) async {
    if (_useMock) {
      return _items.where((i) {
        if (!includeAllStatuses &&
            (i.currentStatus == 'Pending' ||
                i.currentStatus == 'UnderVerification' ||
                i.currentStatus == 'Rejected' ||
                i.currentStatus == 'Closed' ||
                i.currentStatus == 'Claimed' ||
                i.currentStatus == 'Released')) {
          return false;
        }
        if (reportType != null &&
            reportType.isNotEmpty &&
            reportType != 'All' &&
            i.reportType != reportType) {
          return false;
        }
        if (categoryId != null &&
            categoryId.isNotEmpty &&
            i.categoryId != categoryId) {
          return false;
        }
        if (locationId != null &&
            locationId.isNotEmpty &&
            i.incidentLocationId != locationId &&
            i.holdingLocationId != locationId) {
          return false;
        }
        if (searchQuery != null && searchQuery.isNotEmpty) {
          final q = searchQuery.toLowerCase();
          final matchName = i.itemName.toLowerCase().contains(q);
          final matchDesc = i.description.toLowerCase().contains(q);
          final matchCat = (i.categoryName ?? '').toLowerCase().contains(q);
          final matchLoc =
              (i.incidentLocationName ?? '').toLowerCase().contains(q);
          if (!matchName && !matchDesc && !matchCat && !matchLoc) return false;
        }
        return true;
      }).toList();
    } else {
      var query = _client!.from('ItemRecord').select(
          '*, Category(CategoryName), IncidentLocation:IncidentLocationID(NodeName), HoldingLocation:HoldingLocationID(NodeName)');

      if (!includeAllStatuses) {
        query = query
            .neq('CurrentStatus', 'Pending')
            .neq('CurrentStatus', 'UnderVerification')
            .neq('CurrentStatus', 'Rejected')
            .neq('CurrentStatus', 'Closed')
            .neq('CurrentStatus', 'Claimed')
            .neq('CurrentStatus', 'Released');
      }

      if (reportType != null && reportType.isNotEmpty && reportType != 'All') {
        query = query.eq('ReportType', reportType);
      }
      if (categoryId != null && categoryId.isNotEmpty) {
        query = query.eq('CategoryID', categoryId);
      }
      if (locationId != null && locationId.isNotEmpty) {
        query = query.eq('IncidentLocationID', locationId);
      }
      if (searchQuery != null && searchQuery.isNotEmpty) {
        query = query.ilike('ItemName', '%$searchQuery%');
      }

      final res = await query.order('IncidentDateTime', ascending: false);
      return (res as List).map((e) => ItemRecordModel.fromMap(e)).toList();
    }
  }

  Future<List<ItemRecordModel>> getFoundItems({
    String? categoryId,
    String? locationId,
    String? searchQuery,
  }) {
    return getItems(
      reportType: 'Found',
      categoryId: categoryId,
      locationId: locationId,
      searchQuery: searchQuery,
    );
  }

  Future<List<ItemRecordModel>> getUserReports(String userId) async {
    if (_useMock) {
      return _items.where((i) => i.reporterId == userId).toList();
    } else {
      final res = await _client!
          .from('ItemRecord')
          .select(
              '*, Category(CategoryName), IncidentLocation:IncidentLocationID(NodeName)')
          .eq('ReporterID', userId)
          .order('IncidentDateTime', ascending: false);
      return (res as List).map((e) => ItemRecordModel.fromMap(e)).toList();
    }
  }

  Future<ItemRecordModel> submitItemReport({
    required String itemName,
    required String categoryId,
    required String reportType,
    required String description,
    required String incidentLocationId,
    required DateTime incidentDateTime,
    String? holdingLocationId,
    String? imageUrl,
    bool isWalkIn = false,
  }) async {
    final prefix = reportType == 'Found' ? 'CMU-F' : 'CMU-L';
    final newItemId = _useMock
        ? '$prefix-${(_sequence++).toString().padLeft(4, '0')}'
        : _newLiveId(prefix);
    final currentUserId = _currentUser?.userId ?? 'usr-student-001';

    final catName = _categories
        .firstWhere(
          (c) => c.categoryId == categoryId,
          orElse: () => CategoryModel(
              categoryId: '', categoryName: 'General', tierLevel: 'Primary'),
        )
        .categoryName;

    final incLocName = _locations
        .firstWhere(
          (l) => l.locationId == incidentLocationId,
          orElse: () =>
              LocationModel(locationId: '', nodeName: 'Campus', nodeType: ''),
        )
        .nodeName;

    final holdLocName = holdingLocationId != null
        ? _locations
            .firstWhere(
              (l) => l.locationId == holdingLocationId,
              orElse: () => LocationModel(
                  locationId: '', nodeName: incLocName, nodeType: ''),
            )
            .nodeName
        : (reportType == 'Found' ? incLocName : null);

    final newItem = ItemRecordModel(
      itemId: newItemId,
      reporterId: currentUserId,
      categoryId: categoryId,
      itemName: itemName,
      reportType: reportType,
      description: description,
      incidentLocationId: incidentLocationId,
      incidentDateTime: incidentDateTime,
      holdingLocationId: holdingLocationId ??
          (reportType == 'Found' ? incidentLocationId : null),
      imageUrl: imageUrl,
      currentStatus: isWalkIn ? 'Posted' : 'Pending',
      categoryName: catName,
      incidentLocationName: incLocName,
      holdingLocationName: holdLocName,
    );

    if (_useMock) {
      _items.insert(0, newItem);
      _logs.add(
        StatusLogModel(
          logId: 'LOG-${DateTime.now().millisecondsSinceEpoch}',
          itemId: newItemId,
          updatedById: currentUserId,
          lifecycleState: newItem.currentStatus,
          timestamp: DateTime.now(),
        ),
      );
      return newItem;
    } else {
      await _client!.from('ItemRecord').insert(newItem.toMap());
      return newItem;
    }
  }

  Future<List<ItemRecordModel>> findPotentialMatches(
      ItemRecordModel lostReport) async {
    if (lostReport.reportType != 'Lost') return [];

    final foundList = await getFoundItems();
    final matches = <ItemRecordModel>[];
    final lostKeywords = lostReport.itemName
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')
        .split(RegExp(r'\s+'));

    for (var found in foundList) {
      final categoryMatch = found.categoryId == lostReport.categoryId;
      final locationMatch =
          found.incidentLocationId == lostReport.incidentLocationId;

      var nameOverlap = false;
      for (var kw in lostKeywords) {
        if (kw.length >= 3 && found.itemName.toLowerCase().contains(kw)) {
          nameOverlap = true;
          break;
        }
      }

      if (categoryMatch && (locationMatch || nameOverlap)) {
        matches.add(found);
      }
    }
    return matches;
  }

  Future<List<MatchLead>> getPotentialMatchesForUser(String userId) async {
    final reports = await getUserReports(userId);
    final lostReports = reports
        .where((r) =>
            r.reportType == 'Lost' &&
            r.currentStatus != 'Pending' &&
            r.currentStatus != 'Rejected')
        .toList();
    final leads = <MatchLead>[];

    for (final lost in lostReports) {
      final candidates = await findPotentialMatches(lost);
      if (candidates.isNotEmpty) {
        leads.add(MatchLead(lostReport: lost, candidates: candidates));
      }
    }
    return leads;
  }

  Future<List<StatusLogModel>> getStatusLogsForItem(String itemId) async {
    if (_useMock) {
      return _logs.where((l) => l.itemId == itemId).toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    } else {
      final res = await _client!
          .from('StatusLog')
          .select()
          .eq('ItemID', itemId)
          .order('Timestamp', ascending: false);
      return (res as List).map((e) => StatusLogModel.fromMap(e)).toList();
    }
  }

  // ---------------- CLAIMS ----------------
  Future<ClaimModel> submitClaim({
    required String itemId,
    required String supportingEvidence,
    String? evidenceImageUrl,
  }) async {
    final claimId = _useMock
        ? 'CLM-2026-${(_sequence++).toString().padLeft(4, '0')}'
        : _newLiveId('CLM-${DateTime.now().year}');
    final currentUserId = _currentUser?.userId ?? 'usr-student-001';

    final targetItem = _items.firstWhere(
      (i) => i.itemId == itemId,
      orElse: () => ItemRecordModel(
        itemId: itemId,
        reporterId: '',
        categoryId: '',
        itemName: 'Campus Found Item',
        reportType: 'Found',
        description: '',
        incidentLocationId: '',
        incidentDateTime: DateTime.now(),
        currentStatus: 'UnderVerification',
      ),
    );

    final newClaim = ClaimModel(
      claimId: claimId,
      itemId: itemId,
      claimantId: currentUserId,
      claimantName: _currentUser?.fullName ?? 'CMU Student',
      claimantCmuId: _currentUser?.cmuIdNumber ?? '2023-30123',
      supportingEvidence: supportingEvidence,
      evidenceImageUrl: evidenceImageUrl,
      claimStatus: 'UnderVerification',
      itemName: targetItem.itemName,
      holdingLocationName:
          targetItem.holdingLocationName ?? 'Main Gate Guard Post',
      lastModified: DateTime.now(),
    );

    if (_useMock) {
      _claims.insert(0, newClaim);
      _logs.add(
        StatusLogModel(
          logId: 'LOG-${DateTime.now().millisecondsSinceEpoch}',
          itemId: itemId,
          updatedById: currentUserId,
          lifecycleState: 'Claim Submitted ($claimId)',
          timestamp: DateTime.now(),
        ),
      );
      final idx = _items.indexWhere((i) => i.itemId == itemId);
      if (idx != -1) {
        final it = _items[idx];
        _items[idx] = ItemRecordModel(
          itemId: it.itemId,
          reporterId: it.reporterId,
          categoryId: it.categoryId,
          itemName: it.itemName,
          reportType: it.reportType,
          description: it.description,
          incidentLocationId: it.incidentLocationId,
          incidentDateTime: it.incidentDateTime,
          holdingLocationId: it.holdingLocationId,
          imageUrl: it.imageUrl,
          currentStatus: 'UnderVerification',
          categoryName: it.categoryName,
          incidentLocationName: it.incidentLocationName,
          holdingLocationName: it.holdingLocationName,
        );
      }
      return newClaim;
    } else {
      await _client!.from('Claim').insert(newClaim.toMap());
      await _client!
          .from('ItemRecord')
          .update({'CurrentStatus': 'UnderVerification'}).eq('ItemID', itemId);
      return newClaim;
    }
  }

  Future<ClaimModel> resubmitClaim({
    required ClaimModel previousClaim,
    required String strongerEvidence,
    String? evidenceImageUrl,
  }) async {
    return submitClaim(
      itemId: previousClaim.itemId,
      supportingEvidence: strongerEvidence,
      evidenceImageUrl: evidenceImageUrl ?? previousClaim.evidenceImageUrl,
    );
  }

  Future<ClaimModel?> getClaimById(String claimId) async {
    if (_useMock) {
      for (final claim in _claims) {
        if (claim.claimId == claimId) return claim;
      }
      return null;
    }

    final row = await _client!
        .from('Claim')
        .select(
            '*, ItemRecord(ItemName, HoldingLocation:HoldingLocationID(NodeName)), User(FullName, CMUIDNumber)')
        .eq('ClaimID', claimId)
        .maybeSingle();
    return row == null ? null : ClaimModel.fromMap(row);
  }

  Future<ClaimModel?> markClaimPickedUp(String claimId) async {
    if (_useMock) {
      final idx = _claims.indexWhere((c) => c.claimId == claimId);
      if (idx == -1) return null;
      final c = _claims[idx];
      final updated = ClaimModel(
        claimId: c.claimId,
        itemId: c.itemId,
        claimantId: c.claimantId,
        supportingEvidence: c.supportingEvidence,
        evidenceImageUrl: c.evidenceImageUrl,
        claimStatus: 'Claimed',
        rejectionReason: c.rejectionReason,
        pickupInstructions:
            'Collected at ${c.holdingLocationName ?? 'Security Office'}.',
        verifiedById: c.verifiedById,
        lastModified: DateTime.now(),
        itemName: c.itemName,
        holdingLocationName: c.holdingLocationName,
      );
      _claims[idx] = updated;
      _logs.add(
        StatusLogModel(
          logId: 'LOG-${DateTime.now().millisecondsSinceEpoch}',
          itemId: c.itemId,
          updatedById: _currentUser?.userId ?? 'usr-student-001',
          lifecycleState: 'Claimed & Collected at Security Office',
          timestamp: DateTime.now(),
        ),
      );
      return updated;
    } else {
      final claim = await _client!
          .from('Claim')
          .update({
            'ClaimStatus': 'Claimed',
            'LastModified': DateTime.now().toIso8601String()
          })
          .eq('ClaimID', claimId)
          .eq('ClaimStatus', 'Approved')
          .select('ItemID')
          .maybeSingle();
      if (claim == null) {
        final current = await getClaimById(claimId);
        if (current?.claimStatus == 'Claimed' ||
            current?.claimStatus == 'Released') {
          return current;
        }
        throw StateError(
            'Release was not recorded. Confirm the claim is approved and you are signed in as Admin.');
      }
      final itemId = claim['ItemID'] as String;
      final updatedItems = await _client!
          .from('ItemRecord')
          .update({
            'CurrentStatus': 'Claimed',
            'LastModified': DateTime.now().toIso8601String()
          })
          .eq('ItemID', itemId)
          .select();
      if (updatedItems.isEmpty) {
        throw StateError(
            'Claim was marked collected, but the item record could not be updated.');
      }
      await _insertStatusLogLive(itemId, 'Claimed & released to owner');
      return getClaimById(claimId);
    }
  }

  Future<List<ClaimModel>> getUserClaims(String userId) async {
    if (_useMock) {
      return _claims.where((c) => c.claimantId == userId).toList();
    } else {
      final res = await _client!
          .from('Claim')
          .select(
              '*, ItemRecord(ItemName, HoldingLocation:HoldingLocationID(NodeName)), User(FullName, CMUIDNumber)')
          .eq('ClaimantID', userId)
          .order('LastModified', ascending: false);
      return (res as List).map((e) => ClaimModel.fromMap(e)).toList();
    }
  }

  Future<void> _insertStatusLogLive(
      String itemId, String lifecycleState) async {
    if (_useMock || _client == null) return;
    await _client!.from('StatusLog').insert({
      'LogID': 'LOG-${DateTime.now().millisecondsSinceEpoch}',
      'ItemID': itemId,
      'UpdatedByID': _currentUser?.userId ?? 'usr-admin-01',
      'LifecycleState': lifecycleState,
      'Timestamp': DateTime.now().toIso8601String(),
    });
  }

  // ---------------- ADMIN / CAMPUS SECURITY ----------------
  Future<UserModel?> loginAdmin({
    required String username,
    required String email,
    required String password,
  }) async {
    if (_useMock) {
      _currentUser = UserModel(
        userId: 'usr-admin-01',
        cmuIdNumber: username.isNotEmpty ? username : '14-0089',
        fullName: 'Officer R. Santos',
        role: 'Main Gate / Security Office',
        contactInfo: email.isNotEmpty ? email : '0918 555 0142',
      );
      return _currentUser;
    } else {
      final user = await login(email: email, password: password);
      if (user != null) {
        final roleLower = user.role.toLowerCase();
        if (!roleLower.contains('admin') &&
            !roleLower.contains('security') &&
            !roleLower.contains('staff')) {
          await logout();
          throw Exception(
              'Access denied: Campus Security / Admin account required.');
        }
      }
      return user;
    }
  }

  Future<List<ItemRecordModel>> getAdminReports({
    String filter = 'Pending', // Pending, Lost, Found, Rejected
    String? searchQuery,
  }) async {
    final all = _useMock
        ? List<ItemRecordModel>.from(_items)
        : await getItems(includeAllStatuses: true);
    return all.where((i) {
      if (filter == 'Pending') {
        if (i.currentStatus != 'Pending' && i.currentStatus != 'Reported') {
          return false;
        }
      } else if (filter == 'Rejected') {
        if (i.currentStatus != 'Rejected') return false;
      } else if (filter == 'Lost') {
        if (i.reportType != 'Lost') return false;
      } else if (filter == 'Found') {
        if (i.reportType != 'Found') return false;
      }
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final q = searchQuery.toLowerCase();
        final matchId = i.itemId.toLowerCase().contains(q);
        final matchName = i.itemName.toLowerCase().contains(q);
        final matchLoc =
            (i.incidentLocationName ?? '').toLowerCase().contains(q) ||
                (i.holdingLocationName ?? '').toLowerCase().contains(q);
        if (!matchId && !matchName && !matchLoc) return false;
      }
      return true;
    }).toList();
  }

  Future<ItemRecordModel?> verifyAndPostReport({
    required String itemId,
    required String holdingLocationId,
  }) async {
    final locName = _locations
        .firstWhere(
          (l) => l.locationId == holdingLocationId,
          orElse: () => LocationModel(
              locationId: '', nodeName: 'Security Office', nodeType: ''),
        )
        .nodeName;

    if (_useMock) {
      final idx = _items.indexWhere((i) => i.itemId == itemId);
      if (idx == -1) return null;
      final it = _items[idx];
      final updated = ItemRecordModel(
        itemId: it.itemId,
        reporterId: it.reporterId,
        categoryId: it.categoryId,
        itemName: it.itemName,
        reportType: it.reportType,
        description: it.description,
        incidentLocationId: it.incidentLocationId,
        incidentDateTime: it.incidentDateTime,
        holdingLocationId: holdingLocationId,
        imageUrl: it.imageUrl,
        currentStatus: it.reportType == 'Found' ? 'Found' : 'Posted',
        categoryName: it.categoryName,
        incidentLocationName: it.incidentLocationName,
        holdingLocationName: locName,
      );
      _items[idx] = updated;
      _logs.add(
        StatusLogModel(
          logId: 'LOG-${DateTime.now().millisecondsSinceEpoch}',
          itemId: itemId,
          updatedById: _currentUser?.userId ?? 'usr-admin-01',
          lifecycleState: 'Verified & Posted to Home Feed ($locName)',
          timestamp: DateTime.now(),
        ),
      );
      return updated;
    } else {
      await _client!.from('ItemRecord').update({
        'CurrentStatus': 'Found',
        'HoldingLocationID': holdingLocationId
      }).eq('ItemID', itemId);
      await _insertStatusLogLive(
          itemId, 'Verified & Posted to Home Feed ($locName)');
      return null;
    }
  }

  Future<void> rejectReport({
    required String itemId,
    required String rejectionReason,
  }) async {
    if (_useMock) {
      final idx = _items.indexWhere((i) => i.itemId == itemId);
      if (idx == -1) return;
      final it = _items[idx];
      _items[idx] = ItemRecordModel(
        itemId: it.itemId,
        reporterId: it.reporterId,
        categoryId: it.categoryId,
        itemName: it.itemName,
        reportType: it.reportType,
        description: it.description,
        incidentLocationId: it.incidentLocationId,
        incidentDateTime: it.incidentDateTime,
        holdingLocationId: it.holdingLocationId,
        imageUrl: it.imageUrl,
        currentStatus: 'Rejected',
        rejectionReason: rejectionReason,
        categoryName: it.categoryName,
        incidentLocationName: it.incidentLocationName,
        holdingLocationName: it.holdingLocationName,
      );
      _logs.add(
        StatusLogModel(
          logId: 'LOG-${DateTime.now().millisecondsSinceEpoch}',
          itemId: itemId,
          updatedById: _currentUser?.userId ?? 'usr-admin-01',
          lifecycleState: 'Report Rejected',
          timestamp: DateTime.now(),
        ),
      );
    } else {
      final rows = await _client!
          .from('ItemRecord')
          .update({
            'CurrentStatus': 'Rejected',
            'RejectionReason': rejectionReason,
            'LastModified': DateTime.now().toIso8601String(),
          })
          .eq('ItemID', itemId)
          .select('ItemID');
      if (rows.isEmpty) {
        throw Exception(
            'Report was not updated. Check admin access and try again.');
      }
      await _insertStatusLogLive(itemId, 'Report Rejected: $rejectionReason');
    }
  }

  Future<List<ClaimModel>> getAllClaims({
    String statusFilter =
        'Under Verif.', // Under Verif., Approved, Claimed, Rejected
    String? searchQuery,
  }) async {
    final list = _useMock
        ? List<ClaimModel>.from(_claims)
        : (await _client!
                .from('Claim')
                .select(
                    '*, ItemRecord(ItemName, HoldingLocation:HoldingLocationID(NodeName)), User(FullName, CMUIDNumber)')
                .order('LastModified', ascending: false) as List)
            .map((e) => ClaimModel.fromMap(e))
            .toList();

    return list.where((c) {
      if (statusFilter == 'Under Verif.') {
        if (c.claimStatus != 'UnderVerification' &&
            c.claimStatus != 'Pending') {
          return false;
        }
      } else if (statusFilter == 'Approved') {
        if (c.claimStatus != 'Approved') return false;
      } else if (statusFilter == 'Claimed') {
        if (c.claimStatus != 'Claimed' && c.claimStatus != 'Released') {
          return false;
        }
      } else if (statusFilter == 'Rejected') {
        if (c.claimStatus != 'Rejected') return false;
      }
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final q = searchQuery.toLowerCase();
        final mClaim = c.claimId.toLowerCase().contains(q);
        final mItem = c.itemId.toLowerCase().contains(q) ||
            (c.itemName ?? '').toLowerCase().contains(q);
        final mUser = (c.claimantName ?? '').toLowerCase().contains(q) ||
            (c.claimantCmuId ?? '').toLowerCase().contains(q);
        if (!mClaim && !mItem && !mUser) return false;
      }
      return true;
    }).toList();
  }

  Future<ClaimModel?> approveClaim({
    required String claimId,
    required String pickupInstructions,
  }) async {
    if (_useMock) {
      final idx = _claims.indexWhere((c) => c.claimId == claimId);
      if (idx == -1) return null;
      final c = _claims[idx];
      final updated = ClaimModel(
        claimId: c.claimId,
        itemId: c.itemId,
        claimantId: c.claimantId,
        claimantName: c.claimantName,
        claimantCmuId: c.claimantCmuId,
        supportingEvidence: c.supportingEvidence,
        evidenceImageUrl: c.evidenceImageUrl,
        claimStatus: 'Approved',
        pickupInstructions: pickupInstructions,
        verifiedById: _currentUser?.userId ?? 'usr-admin-01',
        lastModified: DateTime.now(),
        itemName: c.itemName,
        holdingLocationName: c.holdingLocationName,
      );
      _claims[idx] = updated;
      _logs.add(
        StatusLogModel(
          logId: 'LOG-${DateTime.now().millisecondsSinceEpoch}',
          itemId: c.itemId,
          updatedById: _currentUser?.userId ?? 'usr-admin-01',
          lifecycleState: 'Claim Approved for Release ($claimId)',
          timestamp: DateTime.now(),
        ),
      );
      return updated;
    } else {
      await _client!.from('Claim').update({
        'ClaimStatus': 'Approved',
        'PickupInstructions': pickupInstructions,
        'LastModified': DateTime.now().toIso8601String(),
      }).eq('ClaimID', claimId);
      return null;
    }
  }

  Future<ClaimModel?> rejectClaim({
    required String claimId,
    required String rejectionReason,
  }) async {
    if (_useMock) {
      final idx = _claims.indexWhere((c) => c.claimId == claimId);
      if (idx == -1) return null;
      final c = _claims[idx];
      final updated = ClaimModel(
        claimId: c.claimId,
        itemId: c.itemId,
        claimantId: c.claimantId,
        claimantName: c.claimantName,
        claimantCmuId: c.claimantCmuId,
        supportingEvidence: c.supportingEvidence,
        evidenceImageUrl: c.evidenceImageUrl,
        claimStatus: 'Rejected',
        rejectionReason: rejectionReason,
        verifiedById: _currentUser?.userId ?? 'usr-admin-01',
        lastModified: DateTime.now(),
        itemName: c.itemName,
        holdingLocationName: c.holdingLocationName,
      );
      _claims[idx] = updated;
      _logs.add(
        StatusLogModel(
          logId: 'LOG-${DateTime.now().millisecondsSinceEpoch}',
          itemId: c.itemId,
          updatedById: _currentUser?.userId ?? 'usr-admin-01',
          lifecycleState: 'Claim Rejected ($claimId)',
          timestamp: DateTime.now(),
        ),
      );
      return updated;
    } else {
      await _client!.from('Claim').update({
        'ClaimStatus': 'Rejected',
        'RejectionReason': rejectionReason,
        'LastModified': DateTime.now().toIso8601String(),
      }).eq('ClaimID', claimId);
      return null;
    }
  }

  Future<ClaimModel?> confirmClaimRelease({required String claimId}) async {
    final updated = await markClaimPickedUp(claimId);
    if (_useMock && updated != null) {
      final idx = _items.indexWhere((i) => i.itemId == updated.itemId);
      if (idx != -1) {
        final it = _items[idx];
        _items[idx] = ItemRecordModel(
          itemId: it.itemId,
          reporterId: it.reporterId,
          categoryId: it.categoryId,
          itemName: it.itemName,
          reportType: it.reportType,
          description: it.description,
          incidentLocationId: it.incidentLocationId,
          incidentDateTime: it.incidentDateTime,
          holdingLocationId: it.holdingLocationId,
          imageUrl: it.imageUrl,
          currentStatus: 'Claimed',
          categoryName: it.categoryName,
          incidentLocationName: it.incidentLocationName,
          holdingLocationName: it.holdingLocationName,
        );
      }
    }
    return updated;
  }

  Future<List<ItemRecordModel>> getInventoryItems(
      {String filter = 'All'}) async {
    final all = _useMock
        ? List<ItemRecordModel>.from(_items)
        : await getItems(includeAllStatuses: true);
    return all.where((i) {
      if (filter == 'Posted') {
        return i.currentStatus == 'Found' ||
            i.currentStatus == 'Posted' ||
            i.currentStatus == 'UnderVerification';
      } else if (filter == 'Claimed') {
        return i.currentStatus == 'Claimed' || i.currentStatus == 'Released';
      }
      return true;
    }).toList();
  }

  Future<ItemRecordModel?> updateItemStatusAndLocation({
    required String itemId,
    required String newStatus,
    required String holdingLocationId,
  }) async {
    final locName = _locations
        .firstWhere(
          (l) => l.locationId == holdingLocationId,
          orElse: () => LocationModel(
              locationId: '', nodeName: 'Security Office', nodeType: ''),
        )
        .nodeName;

    if (_useMock) {
      final idx = _items.indexWhere((i) => i.itemId == itemId);
      if (idx == -1) return null;
      final it = _items[idx];
      final updated = ItemRecordModel(
        itemId: it.itemId,
        reporterId: it.reporterId,
        categoryId: it.categoryId,
        itemName: it.itemName,
        reportType: it.reportType,
        description: it.description,
        incidentLocationId: it.incidentLocationId,
        incidentDateTime: it.incidentDateTime,
        holdingLocationId: holdingLocationId,
        imageUrl: it.imageUrl,
        currentStatus: newStatus,
        categoryName: it.categoryName,
        incidentLocationName: it.incidentLocationName,
        holdingLocationName: locName,
      );
      _items[idx] = updated;
      _logs.add(
        StatusLogModel(
          logId: 'LOG-${DateTime.now().millisecondsSinceEpoch}',
          itemId: itemId,
          updatedById: _currentUser?.userId ?? 'usr-admin-01',
          lifecycleState: '$newStatus • $locName',
          timestamp: DateTime.now(),
        ),
      );
      return updated;
    } else {
      final rows = await _client!
          .from('ItemRecord')
          .update({
            'CurrentStatus': newStatus,
            'HoldingLocationID': holdingLocationId,
            'LastModified': DateTime.now().toIso8601String(),
          })
          .eq('ItemID', itemId)
          .select(
              '*, Category(CategoryName), IncidentLocation:IncidentLocationID(NodeName), HoldingLocation:HoldingLocationID(NodeName)');
      if (rows.isEmpty) {
        throw StateError(
            'The item was not updated. Check that you are signed in as Admin.');
      }
      await _insertStatusLogLive(itemId, '$newStatus • $locName');
      return ItemRecordModel.fromMap(rows.first);
    }
  }
}
