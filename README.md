# CMU FindIt: Mobile Application Reference Implementation

This directory contains the **reference Flutter + Dart mobile application** for:
> **CMU FindIt: A Mobile-Based Campus Lost and Found Management System with Categorized Item Tracking and Verification**  
> **Course:** Mobile Application Development (BSIT-3C)  
> **Proponents:** Arpon, Garcia, Pasquil, Sadicon  

---

## 🎯 Architecture & Constraints

As established in your Mobile Application Development final proposal:
1. **Platform:** Mobile Android (built with Flutter & Dart).
2. **Scope Constraint:** **Client / User-Side Only** (Students, Faculty, and Staff). Guard/admin desktop dashboards are excluded from the mobile prototype.
3. **Backend & Database:** **Supabase (PostgreSQL Cloud)**.
4. **Privacy Design:** Strictly separates public browsing descriptors from private claim evidence (compliant with RA 10173).

---

## 📂 Project Structure

```
cmu_findit_app/
├── pubspec.yaml                  # Project dependencies (supabase_flutter, provider, etc.)
└── lib/
    ├── main.dart                 # Application entry point with CMU Green/Gold branding
    ├── models/
    │   ├── user_model.dart       # Matches Table 1: User (UUID PK, CMUIDNumber, Role)
    │   ├── location_model.dart   # Matches Table 2: Location (Guard Stations, Colleges)
    │   ├── category_model.dart   # Matches Table 3: Category (IDs, Gadgets, Bottles, etc.)
    │   ├── item_record_model.dart# Matches Table 4: ItemRecord (with ItemName, IncidentLocation, HoldingStation)
    │   ├── claim_model.dart      # Matches Table 5: Claim (Private evidence, RejectionReason, PickupInstructions)
    │   └── status_log_model.dart # Matches Table 6: StatusLog (Lifecycle audit trail)
    ├── services/
    │   └── supabase_service.dart # Cloud Supabase client + In-Memory Fallback Demo mode
    └── screens/
        ├── login_screen.dart     # User registration & login with CMU credentials
        ├── dashboard_screen.dart # Home hub with greeting, quick actions, and recent feed
        ├── report_lost_screen.dart # Flow 1: Submitting lost report with text-based match check
        ├── browse_found_screen.dart# Flow 2: Categorized browsing with keyword and chip filters
        ├── item_detail_screen.dart # Sanitized public info + Private ownership claim modal
        ├── my_activity_screen.dart # Flow 3: Real-time status tracking (My Reports & My Claims)
        └── profile_screen.dart   # CMU profile details & RA 10173 privacy dialog
```

---

## 🚀 How to Run the App in Visual Studio Code

1. Make sure Flutter and Dart extensions are installed in **VS Code**.
2. Open this folder: `C:\Users\marca\Desktop\RM\MAD\cmu_findit_app` in VS Code.
3. Open a terminal in that directory and run:
   ```bash
   flutter pub get
   flutter run
   ```
4. **Dual Mode Support:**
   - **Offline / Local Mock Mode:** If you do not enter real Supabase credentials, the app **automatically runs in seamless mock mode with pre-seeded CMU locations, categories, and sample items**, allowing you to demonstrate the complete UI and user flow immediately without needing backend setup!
   - **Live Supabase Mode:** In `lib/main.dart`, plug in your real `supabaseUrl` and `supabaseAnonKey`. The service will instantly switch to live cloud database calls.

---

## 🧪 Traceability to Proposal Flows

| Flow in Proposal | Implemented Screen / Component |
|---|---|
| **Flow 1: Submitting a Lost Item Report** | `report_lost_screen.dart` (Category, description, campus location, date/time, text matching alert) |
| **Flow 2: Browsing & Submitting an Ownership Claim** | `browse_found_screen.dart` & `item_detail_screen.dart` (Chip filters, sanitized item card, private proof modal) |
| **Flow 3: Monitoring Status & Retrieval Instruction** | `my_activity_screen.dart` (UnderVerification badge, Rejection note, Claim voucher with guard pickup instructions) |
