# Pockit

**Your money, wherever you go.**

Pockit is a Flutter personal-finance app. It combines multi-currency expense tracking, currency conversion, and monthly budget settings.
Home shows a monthly spending summary, animated budget progress, and category spending breakdowns.

The app opens directly into guest mode. An account is optional; signing in enables
cloud storage and transfers expenses entered during the current guest session.

## Screenshots

These screenshots show Pockit’s localization in English and Simplified Chinese.

| Screen | English | Chinese |
| --- | --- | --- |
| Home | <img src="assets/images/screenshots/en_homescreen.png" alt="Home in English" width="240"> | <img src="assets/images/screenshots/zh_homescreen.png" alt="Home in Simplified Chinese" width="240"> |
| Expenses | <img src="assets/images/screenshots/en_expense_tab.png" alt="Expenses in English" width="240"> | <img src="assets/images/screenshots/zh_expense_tab.png" alt="Expenses in Simplified Chinese" width="240"> |
| Convert | <img src="assets/images/screenshots/en_convert_tab.png" alt="Convert in English" width="240"> | <img src="assets/images/screenshots/zh_convert_tab.png" alt="Convert in Simplified Chinese" width="240"> |
| Settings | <img src="assets/images/screenshots/en_settings_tab.png" alt="Settings in English" width="240"> | <img src="assets/images/screenshots/zh_settings_tab.png" alt="Settings in Simplified Chinese" width="240"> |
| Add Expense | <img src="assets/images/screenshots/en_add_expense.png" alt="Add Expense in English" width="240"> | <img src="assets/images/screenshots/zh_add_expense.png" alt="Add Expense in Simplified Chinese" width="240"> |
| Account | <img src="assets/images/screenshots/en_profile.png" alt="Account in English" width="240"> | <img src="assets/images/screenshots/zh_profile.png" alt="Account in Simplified Chinese" width="240"> |

## Features

### App foundation

- Dark green and warm off-white Material theme with rounded controls and cards.
- Branded Pockit launcher icon and native launch screen on iOS and Android.
- Home, Expenses, Convert, and Settings tabs.
- English and Simplified Chinese interfaces with a saved language selector.
- Bottom navigation on smaller screens and a navigation rail on wider screens.
- Guest-first entry with a **Sign in** button in the top-right corner.
- Firebase startup loading and retry screens.
- Feature-separated models, services, repositories, ViewModels, views, and widgets.

### Expense tracking

- Add, edit, delete, and review expenses.
- Amount, currency, category, purchase date, and optional description fields.
- Fixed categories: Housing, Groceries, Dining, Transportation, Bills,
  Subscriptions, Shopping, Entertainment, Travel, Health, Education, and Other.
- Category filtering, newest-first ordering, and loading/error/empty states.
- Swipe-to-delete with confirmation and undo; tap a purchase to edit it.
- Expense rows grouped by date and weekday, with category icons, original amounts,
  and USD conversions for foreign purchases.
- Integer minor-unit storage with currency-aware precision and half-up USD rounding.
- Saved original amount, converted USD amount, exchange rate, and effective rate date.
- Description/category-only edits preserve the saved conversion; amount, currency,
  or purchase-date changes recalculate it.
- Per-user Firestore documents and live `snapshots()` updates.
- Signed-in users can add up to 10 custom categories in Settings.
- Removing a custom category keeps its existing expenses unchanged.

### Currency converter

- USD, EUR, GBP, JPY, KRW, CAD, AUD, and CNY.
- Source/destination selection, currency swapping, amount validation, and rate refresh.
- Converted amount and effective rate date.
- Add a successful conversion as an expense with the source amount and currency prefilled.
- Loading indicators, error messages, and retry actions.
- Local calculation when the amount changes, without a request for every keystroke.
- Protection against older network responses replacing the latest selected pair.

### Accounts and guest mode

- Email/password registration and sign-in.
- Google sign-in on the account screen, using native mobile authentication or a Web popup.
- Password reset, session restoration, sign-out, and readable authentication errors.
- Account changes clear the previous account's screens, forms, and expense subscriptions.
- Guest expenses stay in memory without disk or cloud writes before authentication.
- Signing in or registering transfers guest expenses while preserving their conversions.
- Failed transfers retain pending purchases for retry while the app remains open.
- Transfer retries reuse document IDs to avoid duplicate purchases and stay tied to
  the account that started the transfer.

### Monthly budget and dashboard

- Set a monthly USD budget and see spending, remaining balance, and any overage.
- Browse past months and tap a chart segment or category row to see matching expenses.
- Guest budgets can transfer at sign-in. An existing account budget takes priority.
- Choose the default currency for new expenses in Settings.

### Advanced features

- **Gestures:** Swipe an expense to delete it, with confirmation and undo.
- **Localization:** Switch between English and Simplified Chinese in Settings. Pockit
  syncs the selection through Firestore for signed-in users, saves guest selections
  on the device, and uses `intl` to format dates and amounts.

## Run the app

Use Flutter compatible with the Dart SDK constraint in `pubspec.yaml` (`^3.13.4`).
Firebase client configuration targets iOS, Android, and Web using project `pockit-90b0e`.

```sh
flutter pub get
flutter run -d chrome
```

For mobile, start an iOS simulator or Android emulator and select it with `flutter run`.
Fully stop and rebuild after adding native plugins; ordinary Dart UI changes can use
hot reload. macOS, Linux, and Windows are not configured Firebase targets.

### Dependencies

| Package | Purpose |
| --- | --- |
| `provider` | ViewModel ownership and reactive state binding |
| `http` | Frankfurter exchange-rate requests |
| `firebase_core` | Firebase initialization |
| `firebase_auth` | Account authentication and sessions |
| `cloud_firestore` | Per-account expense storage and live updates |
| `google_sign_in` | Native Google account authentication |
| `cupertino_icons` | iOS-style icon library |
| `material_ui`, `cupertino_ui` | Flutter 3.50 Material and Cupertino interface libraries |
| `shared_preferences` | Saves the guest interface language on the device |
| `flutter_localizations` | Supplies localized Flutter controls and date-picker text |
| `intl` | Formats dates, month names, and displayed amounts in English and Simplified Chinese |
| `flutter_launcher_icons`, `flutter_native_splash` | Native app icon and launch screen generation |
| `flutter_test`, `flutter_lints` | Automated testing and static analysis |

## Firebase setup and checks

1. Enable Email/Password and Google in Firebase Authentication.
2. Create the default Cloud Firestore database.
3. Publish the contents of [firestore.rules](firestore.rules) in the Firestore Console's
   Rules tab, or review the rules and deploy them with:

   ```sh
   firebase deploy --only firestore:rules --project pockit-90b0e
   ```

4. Start the app, create an account, and add a USD expense. Check
   `users/{your Firebase UID}/expenses/{expenseId}` in Firestore.
5. Sign out and back in to verify persistence. Use another account to verify isolation,
   and another app window with the same account to verify live updates.
6. Add expenses as a guest, then sign in to verify they transfer successfully.

Rules allow the owning account to read/delete its expenses. Creates/updates also
validate field names, amount bounds, supported currencies, categories, description
length, dates, and the server-generated update timestamp. Other paths remain denied;
budget and preferred-currency validation rules are included. Local rule files do not change
the live database until published.

Firebase client configuration files contain app identifiers, not administrative
credentials. Never commit service-account credentials. Run `flutterfire configure`
to regenerate client options when changing projects or adding platforms.

### Google sign-in setup

The native client files have been refreshed and the iOS OAuth client ID and callback
URL scheme are configured in `ios/Runner/Info.plist`.

- **iOS:** Fully rebuild the app and verify the actual Google account chooser and callback.
- **Android:** Register the signing certificate SHA-1 for each build type in Firebase
  Project settings → Your apps → Android app → Add fingerprint, and refresh
  `android/app/google-services.json` if needed.
- **Web:** Verify the hostname, including localhost for local testing, is in Firebase
  Authentication's authorized domains and that the browser permits sign-in popups.

References: [Firebase federated authentication](https://firebase.google.com/docs/auth/flutter/federated-auth),
[Google sign-in iOS setup](https://pub.dev/packages/google_sign_in_ios),
[Google sign-in Android setup](https://pub.dev/packages/google_sign_in_android).

## Architecture

```mermaid
flowchart LR
  Home[HomeScreen] --> Dashboard[DashboardViewModel]
  Dashboard --> EVM
  Dashboard --> Budget[BudgetViewModel]
  Dashboard -->|monthly totals| Home
  AuthUI[AuthScreen / AccountScreen] --> AuthVM[AuthViewModel]
  AuthVM -->|immutable AuthState| AuthUI
  AuthVM --> AuthService[AuthService / FirebaseAuthService]
  AuthService --> Auth[Firebase Authentication]
  AuthVM --> Transfer[GuestTransferViewModel]
  Transfer --> Guest[GuestExpenseRepository]
  Transfer --> CloudRepo[FirestoreExpenseRepository]
  Converter[ConverterScreen] --> CVM[ConverterViewModel]
  CVM -->|immutable ConverterState| Converter
  CVM --> Currency[CurrencyService / FrankfurterCurrencyService]
  Currency --> API[Frankfurter API]
  Expenses[ExpensesScreen / ExpenseForm] --> EVM[ExpensesViewModel]
  EVM -->|immutable ExpensesState| Expenses
  EVM --> Currency
  EVM --> Repository[ExpenseRepository interface]
  Repository --> Guest
  Repository --> CloudRepo
  CloudRepo --> Cloud[users/userId/expenses]

  subgraph Models[Models]
    Expense[Expense]
    ExchangeRate[ExchangeRate]
    Account[Account]
  end
  EVM -->|manages| Expense
  CVM -->|uses| ExchangeRate
  AuthVM -->|tracks| Account
```

Models represent data. ViewModels own validation, state, and async orchestration.
Services handle authentication and HTTP calls; repositories handle expense storage.
Views bind to state through Provider. Each account has a separate workspace and
Navigator. Firestore subscriptions update expense state automatically.

Individual document writes avoid overwriting the entire expense list. Concurrent
edits to the same expense currently use last-write-wins behavior.

## Current behavior and limitations

- Rates come from the [Frankfurter API](https://frankfurter.dev/) at
  `https://api.frankfurter.dev/v2/rate/{base}/{quote}`, with a 15-second request timeout.
- Foreign purchases use the latest available daily reference rate, even for past
  purchase dates. The form discloses this and saves the effective rate date.
- Reference rates may differ from bank/card rates and fees.
- Firestore can show local changes before the server confirms a write. Saving may
  remain pending offline; reconnect and keep the app open to complete it.
- Guest expenses and failed transfer queues are held in memory. Closing/restarting
  the app before a successful upload loses those unsaved entries.
- Legacy expenses from the earlier device-storage prototype are not imported from
  shared preferences. This is separate from the implemented current-session guest transfer.
- Converter results can prefill a new expense with the entered amount and source currency.

## Testing and validation

The focused Flutter suite has **42 passing tests** and includes both widget tests
and ViewModel unit tests. Firestore rules have a separate local emulator smoke test.

```sh
flutter analyze
flutter test
```

The suite uses fake services to cover expense editing and swipe-to-delete with undo,
budget and dashboard states, currency conversion, account isolation, guest transfers,
language persistence, and landscape navigation.

For security-rule testing, install the Firebase CLI and use Python 3 and a Java
version supported by the Firebase emulators:

```sh
firebase emulators:exec --only auth,firestore --project demo-pockit 'python3 test/firestore_rules_smoke.py'
```

This uses a local demo project and temporary emulator accounts, checks owner CRUD,
rejects unauthenticated/cross-account access and invalid fields, and does not deploy
rules to the live project.
