# Changelog

## 1.6.5 (2025-10-18)

- Fix: CI and deployment
    - fix: log old error message before OTP verification in NearpayHelperImpl
	- Add `extract_version` job in CI to expose build version to notification jobs.
	- Update CI to use AAB for production builds and to adjust deployment artifact paths.
	- Fix CI cloning logic for `flutter-terminal-sdk` and related packages; add Nearpay token variable handling.
	- Update notification messages and switch to Telegram templates for success/failure notifications.

- Fix: App & build configuration
	- Bump app version to `1.6.5+127` in `pubspec.yaml`.
	- Update build flavors and artifact paths for production.

- Chore:
	- Add global import and flavor name to EventSender initialization in app services.

## 1.4.0

- Feat: Add common services and enhance services management functionality for new salons.
- Feat: Add app version display in `ListsView`.
- Feat: New setup experience for new salons.
- Feat: Send login request by pressing confirm button on keyboard.
- Fix: Ensure correct user identification by adding type check in user retrieval logic.
- Enhancement: Improved services tags in `ReservationCard` with new user interface design.
- Feat: Enhance welcome experience with setup guidance.



## 1.3.0

- Feat: Import specialist & supplier data from contacts.
- Fix: Updated payment logic to strictly prevent users from entering cash and credit values whose sum exceeds the actual price in the purchase form. Both fields now automatically cap input to ensure the total never exceeds the allowed amount.
- Fix: Cash & Credit fields in the purchase form now correctly handle values, ensuring accurate calculations and preventing overflow errors.


## 1.2.1

- Chore: Upgrade Android compile SDK version to 36.

## 1.2.0

- Feat: Replace fingerprint image with SVG and add face ID support for iOS.
- Feat: Add logout request to clear user session and cached data.
- Feat: New onboarding sheet for new salons. If a salon has no specialists and no services, owners are guided through a two-page setup (specialist and service creation) using a modern modal sheet.
- Fix: Update completion percentage calculation after reservation 


## 1.1.0 (2025-07-02)

- Feat: New button to share app with others.
- Enhancement: Update default dial code based on the current SIM card's country code or user's dial code. 
- Enhancement: Change contract commission length to 7 digits for better precision.
- Fix: Showing exit sheet after switching account.
- Fix: Scoped navigation issue when switching accounts to ensure proper route handling.


## 1.0.6 (2025-06-26)

- Feat: First iOS release.
- Refactor: `getCurrentUser()` now returns `Tuple2<Salon, User>` for improved type safety and clarity in `intro_view.dart`.
- Chore: Update usages and logic to use `Tuple2<Salon, User>` instead of `Map<String, dynamic>`.
- Refactor: OTP handling to adapt code length based on environment and improve platform checks.
- Enhancement: Add Gotify notification template to CI configuration.
- Enhancement: Add navigation notification handler to fix predictive back.
- Enhancement: Update auto_route and auto_route_generator dependencies; add equality operators for route arguments.
- Enhancement: Deep link handling improved with path prefix support and refactored navigation logic.
- Fix: Contract percentage calculations to use decimal extension.
- Fix: Reservation success sheet heights and wrap confirm buttons in SafeArea for better layout.
- Chore: Update compileSdkVersion to 35.
- Chore: Refactor CI configuration to streamline Android build process and improve notification handling.
- Chore: Update CI configuration and Gradle build settings for improved merge request handling and SDK version consistency.



## 1.0.5 (2025-06-16)

- Feat: Deep link support.
- Feat: Show contract deactivation date.


## 1.0.4 (2025-06-06)

- Fix: App name typo from "Sharik" to "Shareek" in Android string resources.
- Enhancement: Update WhatsApp contact URL to use Firebase Remote Config for dynamic support number management.


## 1.0.3 (2025-06-04)

- Fix: Add/Remove services in packages.
- Feat: Add `showDate` parameter to `PurchaseCard` widget for conditional date display in grouped views.
- Feat: Add `ableToDateGroup` getter to `SortBy` enum for date-based grouping logic.
- Enhancement: Refactor environment configuration system with consistent naming (`EnvDev`, `EnvStaging`, `EnvProd`) and generated files.
- Enhancement: Add centralized `_get<T>` helper method to `Env` class to reduce code duplication.
- Enhancement: Add `SafeArea` wrappers to all action buttons in filter sections for better device compatibility.
- Chore: Remove error throwing for unknown flavors in environment configurations for better resilience.


## 1.0.2+6 (2025-06-03)

- Fix: Showing reservation confirmation button only when the reservation is active.
- Fix: Flutter workflow now removes broken Flutter cache before setup to prevent missing shared.sh errors in CI/CD.
- Chore: Prepare env.dart for multi-flavor support using runtime flavor selection and generated env files.
- Minor code and UI improvements.


## 1.0.0 (2025-06-01)

- Release version 1.0.0 with all features and improvements.


## 0.0.65 (2025-06-1)

- Feat: Deactivate specialist's contract.
- Tiny Fixes.


## 0.0.64 (2025-05-31)

- Tiny Fixes.


## 0.0.63 (2025-05-29)

- Fix: exchange date of bonus/deduction.



## 0.0.62 (2025-05-29)

- Restrict specialists management to the salon owner only.
- Disable deleting purchases from specialist and supervisor accounts.



## 0.0.61 (2025-05-28)

- Fix: User cards in financial report page.



## 0.0.60 (2025-05-28)

- Lock editing while submitting bonus form.


## 0.0.59 (2025-05-28)

- Update terms and conditions.
- Unfocus AutoCompleteTextField when clicking outside of it.
- Fix: Hijri date format in the reservation & purchases module.
- Fix: Adding a created client to the reservation.


## 0.0.58 (2025-05-27)

- Remove bonus/deduction card after deleting a bonus/deduction.
- Fix: Show only active users in the new bonus/deduction module.
- Fix: current month filter in the financial report page.
- Fix: Disable actions on deactivated users. 


## 0.0.57 (2025-05-27)

- Fix: Show only active users in the new bonus/deduction module.
- Fix: current month filter in the financial report page.
- Fix: Disable actions on deactivated users. 


## 0.0.56 (2025-05-27)

- Fix: Show only active users in the new purchases module.


## 0.0.55 (2025-05-26)

- Fix: package name.


## 0.0.54 (2025-05-26)

- Fix: package name.


## 0.0.53 (2025-05-26)

- Fix: creating an account without verification.



## 0.0.52 (2025-05-26)

- Purchases beneficiary.
- Show bonus note.
- Fix: form validation issues in the purchase form.


## 0.0.51 (2025-05-25)

- Update contracts and incentives endpoints, to fix filtering issues.
- Loading indicators while updating specialist availability status.


## 0.0.50 (2025-05-25)

- Refactor: Split financial history contracts and incentives pages into separate part files for better modularity.
- Integrate Firebase Remote Config and initialize it in all main entry points (dev, staging, production).
- Update supervisor permission hints in translations for improved clarity.



## 0.0.49 (2025-05-24)

- Update name validation in the account information page.


## 0.0.48 (2025-05-22)

- Enable the supervisor to manage services.
- Enhance charts in the financial report page.
- Hide inactive users in the switch account page.
- Fix updating working hours during loading.


## 0.0.47 (2025-05-22)

- Upgrade to Flutter 3.32.0.
- Remove user role from login page.
- Improve validation messages for new reservation module.
- Terms and Conditions button in the list page.


## 0.0.46 (2025-05-21)

- Fixed: Saving authentication token issue.
- Fixed: Opening hours validation issue.


## 0.0.45 (2025-05-21)

- Fixed: Opening hours validation issue.
- UI Fixes.


## 0.0.44 (2025-05-20)

- Ability to deactivate the salon account.
- UI Fixes.



## 0.0.43 (2025-05-20)

- Fixed: Lock fields while loading in the service editing form & package editing form.


## 0.0.42 (2025-05-20)

- Cashier module is now available for all users.
- New layout for the new reservation page on tablets.
- Update text field label color.
- Fixed: Last contract card title.
- Fixed: Service box height in the services package editing page.


## 0.0.41 (2025-05-19)

- Bugs fixes and improvements.
- Fix: Lock fields while loading.


## 0.0.40 (2025-05-18)

- Bugs fixes and improvements.


## 0.0.39 (2025-05-15)

### Improvements

- Prevent submitting an updating request without any changes.
- Enhancements on report module.


## 0.0.38 (2025-05-14)

### Improvements

- Ability to set 0 as a paid amount in the reservation form & purchase form.
- Change "percentage" to "commission" and "incentive" to "bonus".- Change "percentage" to "commission" and "incentive" to "bonus".



## 0.0.37 (2025-05-14)

### Improvements

- Tooltip to demonstrate supervision permissions.
- Fixed: Update package image.


## 0.0.36 (2025-05-14)

### Improvements

- Enhancements on commission & salary fields in the contract editing module.
- Fixed: Adding incentive to specialist is not deserved.


## 0.0.35 (2025-05-13)

### Improvements

- Hint message for the salon owner in the contract editing module.
- Fixed: Text overflow issue of the tab bar in the financial report page.
- Fixed: Manage NavigationCubit & ReservationManagementCubit controller with GetIt.


## 0.0.34 (2025-05-13)

### Improvements

- Enable financial history module for specialists and supervisors.


## 0.0.33 (2025-05-12)

### Improvements

- Financial report connected to the API.
- Auto select supplier in the purchase form.
- Fixed: Purchases management module bugs.

## 0.0.31 (2025-05-12)

### Improvements

- Fixed: Purchases management module bugs.

## 0.0.30 (2025-05-11)

### Improvements

- Fixed: Account page bugs.
  

## 0.0.29 (2025-05-11)

### Improvements

- New UI updates for the financial report page.


## 0.0.28 (2025-05-08)

### Improvements

- Improvements on the invoice generating. 


## 0.0.27 (2025-05-07)

### Improvements

- Reset password fields after successful password update. 


## 0.0.26 (2025-05-07)

### Improvements

- Disable time validation for the reservation form for creating a new confirmed reservation in the future.
- Show 'Uncompleted' status in the reservations filter list instead of 'New'.
- Fixed: Update user data in the profile page.


## 0.0.25 (2025-05-07)

### Improvements

- Update phone number after verification.
- Enhance hero animation of the commercial registration field.
- Fix the user's card width in the switch account page. 


## 0.0.24 (2025-05-06)

### Improvements

- Enhancements on account page.
- Enhance reservation flow with invoice printing functionality.
- Prevent the user from confirming future reservations.
- Fix switching between accounts in the app.
- Fix default language for new logged-in user.


## 0.0.23 (2025-05-04)

### Improvements

- Support UTC time zone.
- UI Enhancements on the working hours page.
- New button to remove registration document from registration form & update account form.


## 0.0.22 (2025-05-04)

### Improvements

- Show tax in the reservation details page.

## 0.0.21 (2025-05-04)

### Improvements

- Reservations and purchases filters are fixed.

## 0.0.20 (2025-05-01)

### Improvements

- Fix client mapping data.
- Fix suggestion field for client form and supplier form.


## 0.0.18 (2025-04-30)

### Improvements

- Fix quick login.
- Fix pagination for reservations.


## 0.0.17 (2025-04-30)

### Improvements

- Separate salon settings from app settings module.


## 0.0.16 (2025-04-30)

### Improvements

- Sort reservations and purchases via API.


## 0.0.15 (2025-04-29)

### Improvements

- Support dynamic currency.


## 0.0.14 (2025-04-29)

### Improvements

- Support dial code.