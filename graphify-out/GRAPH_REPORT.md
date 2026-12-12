# Graph Report - cmu_findit_app  (2026-12-08)

## Corpus Check
- Corpus is ~26,894 words - fits in a single context window. You may not need a graph.

## Summary
- 769 nodes · 1081 edges · 40 communities (36 shown, 4 thin omitted)
- Extraction: 99% EXTRACTED · 1% INFERRED · 0% AMBIGUOUS · INFERRED: 14 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- Community 0
- Community 1
- Community 2
- Community 3
- Community 4
- Community 5
- Community 6
- Community 7
- Community 8
- Community 9
- Community 10
- Community 11
- Community 12
- Community 13
- Community 14
- Community 15
- Community 16
- Community 17
- Community 18
- Community 19
- Community 20
- Community 21
- Community 22
- Community 23
- Community 24
- Community 25
- Community 26
- Community 27
- Community 28
- Community 29
- Community 30
- Community 31
- Community 32
- Community 33
- Community 34
- Community 35
- Community 36
- Community 37
- Community 38

## God Nodes (most connected - your core abstractions)
1. `Win32Window` - 27 edges
2. `FlutterWindow` - 12 edges
3. `ItemRecordModel` - 10 edges
4. `WindowClassRegistrar` - 8 edges
5. `dependencies` - 7 edges
6. `FlutterWindow::OnCreate()` - 6 edges
7. `ClaimModel` - 5 edges
8. `wWinMain()` - 5 edges
9. `GetCommandLineArguments()` - 5 edges
10. `Point` - 5 edges

## Surprising Connections (you probably didn't know these)
- `wWinMain()` --calls--> `CreateAndAttachConsole()`  [INFERRED]
  windows/runner/main.cpp → windows/runner/utils.cpp
- `FlutterWindow::OnCreate()` --calls--> `RegisterPlugins()`  [INFERRED]
  windows/runner/flutter_window.cpp → windows/flutter/generated_plugin_registrant.cc
- `FlutterWindow` --inherits--> `Win32Window`  [EXTRACTED]
  windows/runner/flutter_window.h → windows/runner/win32_window.h
- `wWinMain()` --calls--> `GetCommandLineArguments()`  [INFERRED]
  windows/runner/main.cpp → windows/runner/utils.cpp
- `FlutterWindow::OnCreate()` --calls--> `Win32Window::OnCreate()`  [EXTRACTED]
  windows/runner/flutter_window.cpp → windows/runner/win32_window.cpp

## Import Cycles
- None detected.

## Communities (40 total, 4 thin omitted)

### Community 0 - "Community 0"
Cohesion: 0.04
Nodes (43): approveClaim, candidates, _categories, _claims, _client, confirmClaimRelease, _currentUser, findPotentialMatches (+35 more)

### Community 1 - "Community 1"
Cohesion: 0.06
Nodes (21): claimantCmuId, claimantId, claimantName, claimId, ClaimModel, claimStatus, evidenceImageUrl, fromMap (+13 more)

### Community 2 - "Community 2"
Cohesion: 0.05
Nodes (37): AdminLogItemScreen, _AdminLogItemScreenState, build, _categories, createState, _descriptionController, dispose, _formKey (+29 more)

### Community 3 - "Community 3"
Cohesion: 0.05
Nodes (35): BrowseFoundScreen, _BrowseFoundScreenState, _categories, createState, _foundItems, initState, _isLoading, _loadAll (+27 more)

### Community 4 - "Community 4"
Cohesion: 0.06
Nodes (31): categoryId, CategoryModel, categoryName, fromMap, lastModified, tierLevel, toMap, fromMap (+23 more)

### Community 5 - "Community 5"
Cohesion: 0.07
Nodes (26): AdminLoginScreen, _AdminLoginScreenState, build, createState, dispose, _emailController, _formKey, _handleAdminLogin (+18 more)

### Community 6 - "Community 6"
Cohesion: 0.06
Nodes (33): _ActivityEntry, _badgeBg, _badgeFg, _buildEntries, claim, ClaimDetailScreen, _ClaimDetailScreenState, _confirmPickup (+25 more)

### Community 7 - "Community 7"
Cohesion: 0.06
Nodes (30): categoryId, categoryName, currentStatus, description, fromMap, holdingLocationId, holdingLocationName, imageUrl (+22 more)

### Community 8 - "Community 8"
Cohesion: 0.07
Nodes (24): build, _categoryIdForChip, createState, _currentIndex, DashboardScreen, _DashboardScreenState, didUpdateWidget, dispose (+16 more)

### Community 9 - "Community 9"
Cohesion: 0.08
Nodes (24): AdminInventoryScreen, _AdminInventoryScreenState, _badgeBg, _badgeFg, build, createState, didUpdateWidget, _displayStatus (+16 more)

### Community 10 - "Community 10"
Cohesion: 0.08
Nodes (24): build, createState, _currentPage, didUpdateWidget, dispose, enabled, _goToPage, icon (+16 more)

### Community 11 - "Community 11"
Cohesion: 0.10
Nodes (19): _allChecked, build, claim, _claimMatched, _confirmApproval, _confirmRejection, createState, dispose (+11 more)

### Community 12 - "Community 12"
Cohesion: 0.10
Nodes (19): AdminDashboardScreen, _AdminDashboardScreenState, _AdminQueueCard, build, createState, didUpdateWidget, dispose, _filter (+11 more)

### Community 13 - "Community 13"
Cohesion: 0.10
Nodes (20): dependencies, flutter, image_picker, intl, provider, supabase_flutter, uuid, description (+12 more)

### Community 14 - "Community 14"
Cohesion: 0.11
Nodes (16): _AdminClaimCard, AdminClaimsScreen, _AdminClaimsScreenState, build, claim, _claims, createState, didUpdateWidget (+8 more)

### Community 15 - "Community 15"
Cohesion: 0.11
Nodes (17): build, _confirmSignOut, _contactController, createState, dispose, _formKey, _idController, _initials (+9 more)

### Community 16 - "Community 16"
Cohesion: 0.11
Nodes (17): AppColors, AppTheme, borderLight, cardSurface, creamBackground, dangerRed, darkGold, darkGreen (+9 more)

### Community 17 - "Community 17"
Cohesion: 0.13
Nodes (9): AdminShellScreen, _AdminShellScreenState, build, createState, _currentIndex, initialIndex, initState, _refreshSeed (+1 more)

### Community 18 - "Community 18"
Cohesion: 0.13
Nodes (9): build, _controller, createState, delay, dispose, _fadeAnimation, initState, SplashScreen (+1 more)

### Community 19 - "Community 19"
Cohesion: 0.14
Nodes (14): build, _confirmController, createState, dispose, _emailController, _firstNameController, _formKey, _handleSignUp (+6 more)

### Community 20 - "Community 20"
Cohesion: 0.15
Nodes (11): AdminProfileScreen, _AdminProfileScreenState, build, _confirmSignOut, createState, _initials, label, _notificationsEnabled (+3 more)

### Community 21 - "Community 21"
Cohesion: 0.16
Nodes (5): Win32Window::Show(), EnableNonClientDpiScaling, WindowClassRegistrar, class_registered_, instance_

### Community 22 - "Community 22"
Cohesion: 0.14
Nodes (8): Scale(), Point, x, y, Size, height, width, Win32Window::Win32Window()

### Community 23 - "Community 23"
Cohesion: 0.17
Nodes (6): Win32Window::Destroy(), Win32Window::GetClientArea(), Win32Window, child_content_, quit_on_close_, window_handle_

### Community 24 - "Community 24"
Cohesion: 0.23
Nodes (10): ApproveClaimScreen, _ApproveClaimScreenState, ConfirmReleaseScreen, _ConfirmReleaseScreenState, RejectClaimScreen, _RejectClaimScreenState, EditProfileScreen, _EditProfileScreenState (+2 more)

### Community 25 - "Community 25"
Cohesion: 0.17
Nodes (11): _ChecklistTile, ReviewClaimScreen, _Field, AdminItemLoggedScreen, _CircleArrowButton, _LabeledValue, _MatchLeadCard, _ActivityRowCard (+3 more)

### Community 27 - "Community 27"
Cohesion: 0.18
Nodes (8): build, CmuFindItLogo, height, markOnly, paint, shouldRepaint, stacked, _VolcanoPinPainter

### Community 28 - "Community 28"
Cohesion: 0.18
Nodes (9): activeIcon, AdminBottomNavBar, _AdminNavItem, build, currentIndex, icon, label, onTap (+1 more)

### Community 29 - "Community 29"
Cohesion: 0.18
Nodes (9): activeIcon, build, CmuBottomNavBar, currentIndex, icon, label, _NavItem, onTap (+1 more)

### Community 30 - "Community 30"
Cohesion: 0.18
Nodes (10): background_color, description, display, icons, name, orientation, prefer_related_applications, short_name (+2 more)

### Community 31 - "Community 31"
Cohesion: 0.22
Nodes (3): RegisterPlugins(), FlutterWindow::OnCreate(), Win32Window::OnCreate()

### Community 32 - "Community 32"
Cohesion: 0.20
Nodes (6): build, item, ItemDetailScreen, label, _MetaField, value

### Community 33 - "Community 33"
Cohesion: 0.20
Nodes (5): FlutterWindow::OnDestroy(), FlutterWindow, flutter_controller_, project_, Win32Window::OnDestroy()

### Community 34 - "Community 34"
Cohesion: 0.20
Nodes (8): build, item, ItemCard, _MetaPill, onTap, _relativeTime, _shortCategory, text

### Community 37 - "Community 37"
Cohesion: 0.29
Nodes (3): build, CMUFindItApp, main

### Community 38 - "Community 38"
Cohesion: 0.33
Nodes (5): analyzer, exclude, include, linter, rules

## Knowledge Gaps
- **444 isolated node(s):** `main`, `build`, `CategoryModel`, `categoryId`, `categoryName` (+439 more)
  These have ≤1 connection - possible missing edges. (Counts symbols only; 549 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **4 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Win32Window` connect `Community 23` to `Community 33`, `Community 1`, `Community 36`, `Community 21`, `Community 22`, `Community 31`?**
  _High betweenness centrality (0.084) - this node is a cross-community bridge._
- **What connects `main`, `build`, `CategoryModel` to the rest of the system?**
  _444 weakly-connected nodes found - possible missing edges._
- **Should `Community 0` be split into smaller, more focused modules?**
  _Cohesion score 0.04 - nodes in this community are weakly interconnected._
- **Why does `ItemRecordModel` connect `Community 7` to `Community 32`, `Community 0`, `Community 2`, `Community 3`, `Community 34`, `Community 9`, `Community 12`?**
  _High betweenness centrality (0.044) - this node is a cross-community bridge._
- **Should `Community 1` be split into smaller, more focused modules?**
  _Cohesion score 0.05758582502768549 - nodes in this community are weakly interconnected._
- **Why does `FlutterWindow` connect `Community 33` to `Community 1`, `Community 26`, `Community 23`, `Community 31`?**
  _High betweenness centrality (0.026) - this node is a cross-community bridge._
- **Should `Community 2` be split into smaller, more focused modules?**
  _Cohesion score 0.05110336817653891 - nodes in this community are weakly interconnected._