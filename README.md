# 💸 SplitterBud

> **Simple Shared Expense Splitting for Partners, Roommates & Friends.**

[![Flutter](https://img.shields.io/badge/Flutter-3.44+-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.12+-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore%20%7C%20Hosting-FFCA28?logo=firebase&logoColor=black)](https://firebase.google.com)
[![Web Live](https://img.shields.io/badge/Live-splitterbuddy2.web.app-success)](https://splitterbuddy2.web.app)

SplitterBud is a cross-platform financial tracking application built with Flutter and Firebase. It eliminates the hassle of tracking shared bills, rent, groceries, and travel expenses with automated split calculations, real-time sync, and smart debt settlements.

---

## 🚀 Live Demo & Installation

* **🌐 Web App / PWA:** [https://splitterbuddy2.web.app](https://splitterbuddy2.web.app)  
  *(Works seamlessly on iOS & Android via Chrome or Safari - tap **"Install"** or **"Add to Home Screen"**)*
* **📱 Android APK:** Download and install `splitterBuddy.apk` directly on Android devices without requiring the Play Store.

---

## ✨ Features

### 👥 Workspace & Partner Management
- **Shared Workspaces:** Create dedicated workspaces for roommates, couples, trips, or projects.
- **6-Digit Invite Codes:** Share easy-to-use invite codes to add partners in seconds.
- **Multi-Member Support:** Supports 2-person shared balances with scalability for multi-member groups.

### 💰 Expense Splitting & Settlements
- **Flexible Split Types:**
  - **Equal (50/50):** Splits costs right down the middle.
  - **Custom Amounts:** Specify exact amounts for each member.
  - **Percentages:** Allocate percentages that automatically balance to 100%.
  - **Single Payer:** Log an expense paid entirely on behalf of someone else.
- **Automated Debt Minimization:** Computes net balances automatically so members know who owes whom without redundant transactions.
- **Settlement Records:** Record and archive full or partial balance settlements.

### 🔒 Authentication & Account Security
- **Email & Password Authentication:** Secure login powered by Firebase Auth.
- **Password Reset:** Built-in self-service reset flow delivering secure recovery emails.
- **Guest Access:** Jump right into testing the application without immediate registration.

### 📊 Budgets & Spending Insights
- **Monthly Budget Targets:** Set category-specific or overall expense budgets.
- **Visual Progress Tracking:** Real-time health indicators (On Track, Approaching Limit, Exceeded).
- **Spending Analytics:** Categorized breakdowns for Food, Housing, Utilities, Entertainment, and more.

### 🔔 Activity Logs & Pending Changes
- **Change Transparency:** View audit logs of who created, edited, or deleted expenses.
- **Diff Calculation:** Review before-and-after change summaries before approving modifications.
- **In-App Notifications:** Real-time notification banners for expense updates and settlements.

### 🧾 Additional Tools
- **Receipt Attachments:** Upload and view receipts backed by Firebase Storage.
- **CSV Data Export:** Export full expense histories for accounting and spreadsheet analysis.
- **Offline Persistence:** Cloud Firestore offline caching ensures access even with spotty connectivity.

---

## 🛠️ Architecture & Tech Stack

```
splitterBuddy/
├── android/               # Android native configuration & Gradle scripts
├── ios/                   # iOS native Runner & configuration
├── web/                   # Web index, PWA manifest.json, icons
├── lib/
│   ├── core/              # Constants, themes, errors, and formatting utilities
│   │   ├── constants/     # App colors, collection names, business constants
│   │   ├── errors/        # Custom exception classes
│   │   ├── theme/         # Material 3 dark-mode first design system
│   │   └── utils/         # Currency, date, and code generator utilities
│   ├── features/          # Feature-first modular architecture
│   │   ├── analytics/     # Spending analytics & trend engines
│   │   ├── authentication/# Sign-in, sign-up, password reset, user profile
│   │   ├── balance/       # Balance calculations & split engines
│   │   ├── budgets/       # Budget creation, tracking & progress rules
│   │   ├── dashboard/     # Main dashboard & summary cards
│   │   ├── expenses/      # Expense CRUD, change diffs, receipt services
│   │   ├── history/       # Activity timeline & audit logs
│   │   ├── notifications/ # Notification listeners & action handlers
│   │   ├── recurring/     # Recurring expense schedules
│   │   ├── settlement/    # Debt minimization & settlement records
│   │   └── workspace/     # Workspace switching, invite codes, members
│   ├── shared/            # Reusable UI widgets (buttons, fields, dialogs, badges)
│   ├── firebase_options.dart
│   └── main.dart          # App entrypoint & MultiProvider setup
└── test/                  # Unit and widget test suite
```

---

## 💻 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.24+ recommended)
- [Dart SDK](https://dart.dev/get-dart) (3.5+)
- Android Studio / VS Code with Flutter extension
- Firebase CLI (`npm install -g firebase-tools`)

### Setup Instructions

1. **Clone the repository:**
   ```bash
   git clone https://github.com/FikirteGT/splitterBuddy.git
   cd splitterBuddy
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase:**
   Ensure `lib/firebase_options.dart` and `android/app/google-services.json` are present for your Firebase project.

4. **Run locally:**
   ```bash
   # Run in Chrome (Web)
   flutter run -d chrome

   # Run on connected Android device/emulator
   flutter run -d android
   ```

---

## 📦 Building & Deployment

### Android Release APK
To compile the release APK:
```powershell
flutter build apk --release
```
The resulting package will be output to:
```
build/app/outputs/flutter-apk/splitterBuddy.apk
```

### Web Release & Firebase Hosting
To compile and deploy updates to Firebase Hosting:
```powershell
flutter build web --release
firebase deploy --only hosting
```

---

## 🧪 Running Tests

Execute the complete test suite:
```bash
flutter test
```

Run static analysis:
```bash
flutter analyze
```

---

## 📄 License
This project is licensed under the MIT License - see the LICENSE file for details.
