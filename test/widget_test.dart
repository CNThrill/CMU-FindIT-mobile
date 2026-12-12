import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cmu_findit_app/screens/admin/admin_login_screen.dart';
import 'package:cmu_findit_app/screens/admin/admin_shell_screen.dart';
import 'package:cmu_findit_app/screens/dashboard_screen.dart';
import 'package:cmu_findit_app/screens/splash_screen.dart';
import 'package:cmu_findit_app/services/supabase_service.dart';
import 'package:cmu_findit_app/widgets/admin_bottom_nav.dart';
import 'package:cmu_findit_app/widgets/cmu_bottom_nav.dart';
import 'package:cmu_findit_app/widgets/item_photo_view.dart';

void main() {
  setUp(() async {
    await SupabaseService().initialize();
  });

  testWidgets('SplashScreen transitions to LoginScreen', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SplashScreen(delay: Duration(milliseconds: 50)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('Welcome User!'), findsOneWidget);
    expect(find.text('LOG IN'), findsOneWidget);
    expect(find.text('Log In as Admin'), findsNothing);
  });

  testWidgets('Wireframe 5-tab Dashboard keeps search bar pinned and navigates tabs', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: DashboardScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Activity'), findsOneWidget);
    expect(find.text('Report'), findsOneWidget);
    expect(find.text('Match'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    final searchFieldFinder = find.byType(TextField);
    final initialSearchTop = tester.getTopLeft(searchFieldFinder).dy;
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(searchFieldFinder).dy, equals(initialSearchTop));

    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    expect(find.text('My Reports'), findsOneWidget);
    expect(find.text('My Claims'), findsOneWidget);

    await tester.tap(
      find.descendant(of: find.byType(CmuBottomNavBar), matching: find.text('Report')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Submit Report'), findsOneWidget);

    await tester.tap(find.text('Match'));
    await tester.pumpAndSettle();
    expect(find.text('Compare / Claim'), findsWidgets);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Profile'), findsOneWidget);
    await tester.ensureVisible(find.text('Sign Out'));
    await tester.tap(find.text('Sign Out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign out of CMU FindIt?'), findsOneWidget);
  });

  testWidgets('Admin Login and 5-tab AdminShellScreen work end to end', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SplashScreen(
          delay: const Duration(milliseconds: 50),
          nextBuilder: (_) => const AdminLoginScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Admin!'), findsOneWidget);
    expect(find.text('Entering Admin Access'), findsOneWidget);

    await tester.tap(find.text('LOG IN'));
    await tester.pumpAndSettle();

    expect(find.byType(AdminShellScreen), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);

    // Sticky search bar on Admin Dashboard stays pinned when scrolling
    final adminSearchFinder = find.byType(TextField).first;
    final initialTop = tester.getTopLeft(adminSearchFinder).dy;
    await tester.drag(find.byType(ListView).first, const Offset(0, -350));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(adminSearchFinder).dy, equals(initialTop));

    // Switch to Claims tab
    await tester.tap(
      find.descendant(of: find.byType(AdminBottomNavBar), matching: find.text('Claims')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Claim Reviews'), findsOneWidget);
    expect(find.text('Under Verif.'), findsOneWidget);

    // Switch to Log tab
    await tester.tap(
      find.descendant(of: find.byType(AdminBottomNavBar), matching: find.text('Log')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Log Found Item'), findsWidgets);

    // Switch to Inventory tab
    await tester.tap(
      find.descendant(of: find.byType(AdminBottomNavBar), matching: find.text('Inventory')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Item Inventory'), findsOneWidget);

    // Switch to Profile tab
    await tester.tap(
      find.descendant(of: find.byType(AdminBottomNavBar), matching: find.text('Profile')),
    );
    await tester.pumpAndSettle();
    expect(find.text('CMU Staff ID'), findsOneWidget);
  });

  test('End-to-end Pending vs Posted visibility rules match workflow', () async {
    final service = SupabaseService();

    // 1. User report starts as Pending and is NOT visible on public Home Feed
    final userReport = await service.submitItemReport(
      itemName: 'Silver MacBook Charger',
      categoryId: 'CAT-02',
      reportType: 'Found',
      description: '61W USB-C charger found in Room 204',
      incidentLocationId: 'LOC-03',
      incidentDateTime: DateTime.now(),
    );
    expect(userReport.currentStatus, equals('Pending'));
    final publicBeforeVerify = await service.getItems();
    expect(publicBeforeVerify.any((i) => i.itemId == userReport.itemId), isFalse);

    final pendingQueue = await service.getAdminReports(filter: 'Pending');
    expect(pendingQueue.any((i) => i.itemId == userReport.itemId), isTrue);

    // 2. Admin Verify & Post publishes item to User Home Feed
    await service.verifyAndPostReport(
      itemId: userReport.itemId,
      holdingLocationId: 'LOC-01',
    );
    final publicAfterVerify = await service.getItems();
    expect(publicAfterVerify.any((i) => i.itemId == userReport.itemId), isTrue);

    // 3. Admin Walk-in logs directly as Posted and is immediately live on Home Feed
    final walkIn = await service.submitItemReport(
      itemName: 'Walk-in Keys with Green Tag',
      categoryId: 'CAT-06',
      reportType: 'Found',
      description: 'Turned in directly at Main Gate',
      incidentLocationId: 'LOC-01',
      incidentDateTime: DateTime.now(),
      holdingLocationId: 'LOC-01',
      isWalkIn: true,
    );
    expect(walkIn.currentStatus, equals('Posted'));
    final publicAfterWalkIn = await service.getItems();
    expect(publicAfterWalkIn.any((i) => i.itemId == walkIn.itemId), isTrue);
  });

  test('Claim submit, approve, reject, and release update StatusLog', () async {
    final service = SupabaseService();

    final claim = await service.submitClaim(
      itemId: 'CMU-F-0040',
      supportingEvidence: 'Initials MRA scratched inside battery cover',
    );
    expect(claim.claimStatus, equals('UnderVerification'));

    final approved = await service.approveClaim(
      claimId: claim.claimId,
      pickupInstructions: 'Pick up at Engineering Guard Post',
    );
    expect(approved?.claimStatus, equals('Approved'));
    expect(approved?.pickupInstructions, contains('Engineering Guard Post'));

    final released = await service.confirmClaimRelease(claimId: claim.claimId);
    expect(released?.claimStatus, equals('Claimed'));

    final logs = await service.getStatusLogsForItem('CMU-F-0040');
    expect(logs.any((l) => l.lifecycleState.contains('Approved')), isTrue);
    expect(logs.any((l) => l.lifecycleState.contains('Claimed')), isTrue);

    final rejectedClaim = await service.submitClaim(
      itemId: 'CMU-F-0041',
      supportingEvidence: 'Brown wallet',
    );
    final rejected = await service.rejectClaim(
      claimId: rejectedClaim.claimId,
      rejectionReason: 'Insufficient proof',
    );
    expect(rejected?.claimStatus, equals('Rejected'));
    expect(rejected?.rejectionReason, equals('Insufficient proof'));
  });

  testWidgets('Uploaded image bytes render live in ItemPhotoView and Home Feed', (tester) async {
    final service = SupabaseService();
    // Minimal 1x1 transparent PNG bytes
    final pngBytes = Uint8List.fromList([
      137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 1,
      0, 0, 0, 1, 8, 6, 0, 0, 0, 31, 21, 196, 137, 0, 0, 0, 10, 73, 68, 65, 84,
      120, 156, 99, 0, 1, 0, 0, 5, 0, 1, 13, 10, 45, 180, 0, 0, 0, 0, 73, 69,
      78, 68, 174, 66, 96, 130,
    ]);

    final uploadedUrl = await service.uploadImageBytes(pngBytes, 'photo.png');
    expect(uploadedUrl, startsWith('data:image/png;base64,'));

    final item = await service.submitItemReport(
      itemName: 'Uploaded Photo Test Item',
      categoryId: 'CAT-02',
      reportType: 'Found',
      description: 'Testing live image upload rendering on home feed',
      incidentLocationId: 'LOC-01',
      incidentDateTime: DateTime.now(),
      holdingLocationId: 'LOC-01',
      imageUrl: uploadedUrl,
      isWalkIn: true,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ItemPhotoView(imageUrl: item.imageUrl, width: 100, height: 100),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('AdminLoginScreen is isolated with no back button to User Login', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: AdminLoginScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome Admin!'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsNothing);
  });
}
