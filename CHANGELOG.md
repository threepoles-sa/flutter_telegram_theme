## [unreleased]

### Bug Fixes

- Refactor reservation ID handling to ensure correct updates for existing reservations
- *(translations)* Update Arabic translation for 'duplicate' to 'تكرار'
- Update beneficiary image handling to improve null safety and default image usage
- *(translations)* Correct translation for general reports
- *(ci)* Improve changelog generation with git fallback
- *(salon-settings)* Increase max value limit to 90
- *(setup-salon)* Ensure async navigation on button presses
- *(nearpay)* Rename transactionUuid to intentUUID
- *(datetime-helper)* Ensure initial time is used in picker
- *(new-reservation)* Use safeEmit for device activation state
- *(navigation)* Ensure proper pop behavior in active tab stack
- *(premium-helper)* Close sheet before opening subscription page
- *(nav-bar)* Handle blank user image with placeholder
- *(navigation)* Suppress exit confirmation on nav item select
- *(reservation-management)* Show create reservation button
- *(ci)* Remove old tp_flutter_modules before cloning
- *(switch-account)* Conditionally show back button in app bar
- *(base-view)* Update back navigation logic to exclude SwitchAccountRoute

### Features

- Implement client search functionality with debouncing in NewReservationCubit
- Wrap reset button text in FittedBox for better scaling and alignment
- Enhance payment method selection with value preservation and state management
- Add reset button to Service/package filter sheet
- Implement Quick Actions service with home screen shortcuts for new reservations and purchases
- Add new assets for purchase and reservation actions
- Add Quick Actions drawable and style for new reservation and purchase actions
- Add AnimatedHoursIndicator and SpecialistWorkingHoursCard widgets
- Refactor working hours management to support user-specific hours and update method names
- Enhance opening hours management for specialists
- Update working hours management to handle user-specific hours and improve data processing
- Enhance salon setup process with working hours configuration
- Add salon path management feature
- Implement cancellation policy and auto-ban settings in salon settings
- Add user cancellation settings and auto-ban configuration in salon repository
- Enhance SalonPath management with improved path change logic and error handling
- Add informational UI elements and improve input field description in SalonPathBody
- *(reservation)* Add reservation calendar view and legend
- *(reservation)* Add three days and week view components; enhance calendar legend with dismiss callback
- *(calendar)* Enhance calendar view with new page index persistence and legend visibility; add view mode tab bar component
- Add reservation timeline view and widget for better reservation management
- Implement smooth hero transitions and enhance reservation management views
- Update availableUsers in NewReservationMainLayout to use state data
- Enhance platform detection for Android and web compatibility across various modules
- Add Firebase configuration and hosting setup for staging environment
- Refactor invoice handling to use byte data instead of file objects for improved performance and memory management
- Implement separate OTP input handling for web and mobile platforms
- Enhance file handling for web compatibility by skipping image compression and improving state management
- Enhance services page index handling with search reset option and improve search functionality
- Add flag to manage supplier selection state and prevent text change overrides
- Improve validation logic for reservation form by utilizing current state from cubit
- Hide import from contacts button on web platform for purchases and specialists editing views
- Update navigation handling in OTP view and enhance back button behavior in Base view
- Add pulse animation to splash screen for enhanced visual effect
- Enhance back navigation handling in intro view for improved user experience
- Implement adaptive navigation scaffold for improved layout on different screen sizes
- Implement custom scrollbar behavior for cleaner web UX
- Add webMax extension for responsive layout and integrate in login, register, and account information views
- Add isServiceFirst parameter to salon setup and update navigation logic
- Add validation message for minimum value requirement across multiple forms
- Enhance scrolling functionality by refining section index calculations and updating widget keys in the new reservation layout
- Implement form validation for salon settings and enhance user input handling
- Enhance reservation management views with expandable timeline feature
- Add 4K device detection and update navigation rail behavior based on device type
- Refactor service selection validation logic and improve reservation handling
- Centralize time verification for reservations in NewReservationHelpers
- Update role-based UI and navigation logic for improved user experience
- Implement permission-based access control across various modules
- Enhance specialist role management with loading states and error handling
- Refactor role management and implement role selection UI with permission checks
- Enhance navigation bar and role management
- Update TabsRouter registration logic in navigation bar view
- Enhance role management with remote configuration support
- Refactor financial report calculations and improve UI spacing in report tabs
- Use maybePop for navigation in SetupRequiredInfoSheet and WelcomeSheet
- Update user role handling and permissions across various views and cubits
- Add --no-tree-shake-icons option to Flutter build commands for app bundles and APKs
- Enhance reservation management with date range handling and debounce logic
- Update date handling to use local time in reservation management
- Add legend dismissal functionality and improve date filter visibility in reservation management
- Update reservation duration to 30 minutes and enhance reservation display with grouped overlapping reservations
- Implement timeline expansion toggle and enhance time slot merging for collapsed view
- Enhance time slot merging logic for completely empty days in reservation view
- *(reservation)* Enhance new reservation flow with initial date/time and quick mode options
- *(reservation)* Implement load all reservations option for calendar views
- *(developer_mode)* Implement developer mode checks and UI indications across the app
- *(date_formatting)* Add support for Western digits in date formatting for Arabic locale
- *(purchase_details_view)* Add duplicate functionality and reorganize button layout for improved user experience
- Add financial summary feature with dedicated tab and data fetching
- *(financial_summary)* Enhance financial summary data fetching and UI with improved loading and error handling
- Refactor role management to support multiple roles for specialists
- Integrate RoleChips widget across multiple views for improved role display
- Update role icons and colors for improved UI consistency; enhance RoleChips widget with maxVisible feature
- Enhance deep link navigation by correctly utilizing TabsRouter and managing route stack with overlay popping.
- Update endpoints and refactor working hours handling to use shifts; enhance UI components for better layout and spacing
- Add methods to manage specialist working hours, including reset, delete, exclude, and replace functionalities
- *(path_input_field)* Enhance URL path extraction logic
- *(translations)* Update pending payments text for clarity
- *(path_input_field)* Enhance URL display and copy functionality
- Introduce `NavigationHelper` for standardized navigation and integrate it across multiple views.
- *(path_input_field)* Improve text styling and prefix display
- *(path_input_field)* Adjust layout spacing and hint text
- *(specialist_editing)* Improve role handling and user updates
- Enhance deep linking by updating associated domains and adding short path mappings
- Add deep linking support for `shareek.app/my` paths and update deep link processing logic.
- *(specialist_details)* Add role chips display in details view
- *(opening-hours)* Add support for excluded salon shifts
- *(opening-hours)* Refactor and centralize FieldContainer
- *(opening-hours)* Add force update handling for specialist shifts
- *(opening-hours)* Normalize salon periods and update shifts
- *(reservation-three-days-view)* Enhance day tap handling and UI elements
- *(reservation)* Normalize reservation times and improve UI handling
- *(reservation-three-days-view)* Integrate user time format in display
- *(reservation-view)* Enhance month and three-days view handling
- *(salon-settings)* Add max number input formatter for editing
- *(opening-hours)* Add functionality to exclude salon shifts
- *(ci)* Add changelog generation and configuration
- *(opening-hours)* Enhance handling of salon and specialist shifts
- *(opening-hours)* Enhance handling of salon force updates
- *(specialist-editing)* Enhance role selection with direct management option
- *(opening-hours)* Add support for toggling custom shift status
- *(specialist-working-hours)* Add loading state and error handling
- *(payment)* Add user cancellation message and improve payment flow
- *(payment)* Enhance payment retry flow and UI handling
- *(salon)* Improve UTC handling for shift times
- *(opening-hours)* Improve handling of custom shift updates
- *(salon-settings)* Update permission checks for quick access tiles
- Integrate ShareekWhats module for WhatsApp functionality
- Add in-app WhatsApp integration with localization support
- Update ShareekWhats module with improved chat view and plugin integrations
- Refactor ShareekWhats module to use Cubit instead of Bloc for state management
- Enhance in-app WhatsApp integration with new features and translations
- Add copy code functionality and update translations for multiple languages
- Update ShareekWhats module to initialize bot with session status and improve loading state handling
- Enhance ShareekWhats module with network security config, emoji font support, and improved chat handling
- Enhance ShareekWhats module with audio recording capabilities and media picker support
- Update tab bar theme colors and simplify decoration
- *(lists-view)* Update WhatsApp icon and version bump
- *(localization)* Add PackageJsonAssetLoader for translations
- *(bottom-sheet)* Enhance bottom sheet functionality and config
- *(translations)* Add missing newline at end of files
- *(shareek-whats)* Update routing and localization for Shareek Whats
- *(ci)* Add cloning of tp_flutter_modules in prepare stage
- Introduce web reservation flag to reservation cards and details, with corresponding localization updates.
- Improve web responsiveness by adding `WebMaxSize` and `webMax` wrapper, and enhance `CustomBottomSheet` for larger screens.
- *(base-view)* Add suppress exit confirmation logic
- *(logging)* Enhance logging for user sign out and token management
- *(animated-switch)* Add customizable animated switch widget
- *(services-management)* Add loading state for service/package updates
- *(podfile)* Update dependencies and add new pods
- *(register-cubit)* Validate phone number on initialization
- *(opening_hours)* Add support for specialist-only shifts
- *(timezone)* Integrate timezone handling and services
- *(timezone)* Implement salon timezone handling across modules
- *(intro_view)* Integrate Sentry for error reporting
- *(reservation)* Add dynamic NearPay support with notifier
- *(timezone)* Implement timezone configuration and service
- *(manifest)* Add permissions and custom tabs support

### Other Changes

- Update version to 1.8.0+134 and adjust SDK constraints
- Bump version to 1.8.0+136
- Bump version to 1.8.0+137
- *(specialist_details)* Fix alignment in subtitle column
- *(financial_stat_card)* Add spacing to row elements
- Update changelog generator image
- Update changelog generator image reference
- *(deploy)* Streamline Firebase deployment process
- *(changelog)* Improve changelog generation logic
- *(dependencies)* Update audio_waveforms and video_player packages
- *(dependencies)* Update auto_route to version 11.1.0
- *(reservation_card)* Adjust RoleChips height for better layout
- *(dependencies)* Update dependencies and plugins
- Update NDK version in build.gradle and comment out production build steps
- Update NDK version and improve SDK component installation
- *(dependencies)* Update NDK version and refactor event tracking
- Enhance NDK version detection in CI pipeline
- Enable production app bundle deployment to Firebase
- Enhance NDK installation process in CI pipeline
- Add NDK and cmdline-tools to cache
- *(pubspec)* Bump version to 1.8.0+139

### Refactoring

- Simplify period normalization by improving code readability
- Remove week view functionality and update related components
- *(purchase_details_view)* Streamline button layout and conditional rendering for duplicate and cancel actions
- *(new_purchase_view)* Remove unnecessary condition for setting default payment method during duplication
- *(custom_animated_bottom_bar)* Remove unnecessary mainAxisAlignment property from ItemWidget
- *(path_input_field)* Improve layout and text direction handling
- Introduce `NavigationFallbackHelper` for smart navigation, deprecate `NavigationHelper`, and integrate fallback handling into `BaseView`.
- *(opening-hours)* Update period type for salon shifts
- *(new-reservation)* Replace permissions with roles in user filtering
- *(reservation-three-days-view)* Clean up imports and improve layout structure
- *(specialist-details-view)* Update permission check logic
- *(base-view)* Simplify salon working hours check
- *(reservation_management)* Use copyWith for specialist and createdBy
- *(intro_view)* Reorder imports and enhance user token check
## [1.7.0] - 2025-11-11

### Bug Fixes

- Update card border color for improved UI consistency
- Update import path for app_transition to correct package location
- Replace padding with margin in CustomListTile across multiple views for consistency
- Update default country code to 'SA' and comment out SIM country code retrieval
- Correct customers endpoint path and improve client creation error handling
- Update version handling in IntroView and enhance caching in RemoteWhatsNewDataSource

### Features

- Filter specialists to exclude admin roles in the filter section
- Implement payment retry logic in reservation details view
- Add warning for past appointments in reservation scheduling
- Add global app router path logging and update analytics property keys for consistency
- Add current path getter to AppServicesImplementation for improved routing
- Add PhonePasteFormatter to phone input fields for improved user experience
- Enhance deep link handling by extracting target paths and improving navigation logic
- Implement Whats New feature with caching and state management
- Add Whats New feature with endpoint integration and UI updates
- Add 'What's New' translations and integrate remote fetching in the intro view
- Update 'What's New' endpoint to correct path
- Add date-related translations for multiple languages
- Add Toastification configuration to limit maximum toasts displayed

### Other Changes

- Update Mixpanel and PostHog dependencies to latest versions

### Refactoring

- Update import paths for country_preferences_service and increment version to 1.6.8+131
- Reorganize imports and streamline core service initialization
## [1.6.7] - 2025-10-28

### Bug Fixes

- Downgrade sentry_flutter dependency to version 8.14.2
- Update error message in login view snackbar
- Ensure safe navigation pop in CustomBottomSheet context

### Features

- Add new registration flow with initial phone number and dial code support
- Update translation keys and modify button text for appointment completion
- Add 'start now' translation key and update welcome sheet button logic
- Add new slogan translation key and implement animations in intro view
- Update sentry_flutter dependency to version 9.6.0
- Add staging APK build and deployment to Firebase App Distribution
- Enhance payment handling by adding retry logic and updating data structures
- Add future appointment warning and confirmation for payment

### Other Changes

- Update version number to 1.6.7+130 in pubspec.yaml

### Refactoring

- Remove unnecessary fade animations and adjust intro view layout
- Remove unused animation wait logic in intro view
## [1.6.6] - 2025-10-24

### Bug Fixes

- Update iOS content mode to scaleAspectFit and increment version number
- Update welcome sheet styling for close button
- Remove maxDate restriction from date picker in new reservation layout
- Refactor image selection logic in specialist editing view

### Features

- Implement account deletion confirmation dialog and add event tracking
- Add schedule appointment functionality and update reservation state management

### Other Changes

- Increment version number to 1.6.6

### Refactoring

- Comment out location picker and password widgets in registration view
- Remove unused variables and improve context handling in specialist editing view
- Uncomment password handling widgets in registration view for improved functionality
## [1.6.5] - 2025-10-20

### Bug Fixes

- Update branch for cloning tp_flutter_packages and add flutter_terminal_sdk repository
- Correct directory name for cloning flutter-terminal-sdk in CI pipeline
- Add NearpayPosGitlabReadToken variable and clean up flutter-terminal-sdk directory in CI pipeline
- Update notification templates from Gotify to Telegram in CI pipeline
- Update notification messages in CI pipeline for deployment success and failure
- Add extract_version job to CI pipeline for version extraction and notification dependencies
- Change build artifact from APK to AAB and update deployment script accordingly
- Log old error message before OTP verification in NearpayHelperImpl
- Remove build filter from build_runner command in CI configuration
- Remove unused event_tags import in pos_management_view
- Remove unused event logging in ReservationDetailsCubit
- Update PostHog dependency version and adjust TARGETED_DEVICE_FAMILY settings

### Features

- Add global import and flavor name to EventSender initialization in app_services and intro_view
- Update build flavor from staging to production and adjust artifact paths accordingly
- Update build_runner command to filter environment files and add existingServices parameter to ServiceEditingRoute
- Add support for dark mode splash screens and update launch backgrounds for Android and iOS
- Add shareek payment enable URL and update related components
- Add user name to userProperties in AppServices and IntroView

### Other Changes

- Update version to 1.6.5+127 in pubspec.yaml
- *(changelog)* Add 1.6.5 (2025-10-18) notes from git history

### Refactoring

- Replace context.read with local cubit reference in ClientForm
## [1.6.4] - 2025-10-16

### Bug Fixes

- Update appliedFiltersCount logic and enable state in feedback view; refactor admin check in new reservation view
- Simplify button state reset logic in feedback view; update dependencies in pubspec.lock
- Remove duplicate 'Most Wanted' option in feedback view and streamline order options
- Remove unused imports in register view for cleaner code

### Features

- Implement commercial register field widget with file handling capabilities
- Update google_maps_apis dependency to version 4.0.0; refactor DateTimeX extension and cloneMultipartFiles method in SalonRepository
## [1.6.3] - 2025-10-15

### Features

- Set default view option to most wanted in feedback cubit and update filter logic in feedback view
- Enhance registration flow by cloning MultipartFile instances and adding country code to request body
- Update geocoding and place_picker_google dependencies to latest versions; increment version to 1.6.3+125
## [1.6.2] - 2025-10-13

### Bug Fixes

- Improve flow completion handling in reservation confirmation process

### Features

- Update localization for activation prompts and add click here to activate message

### Other Changes

- Bump version to 1.6.2+122
## [1.6.1] - 2025-10-13

### Features

- Enhance responsiveness of app layout with ResponsiveScaledBox for better screen handling
## [1.6.0] - 2025-10-12

### Features

- Update AndroidManifest.xml for screen support and add telephony feature; bump version to 1.6.0+120
## [1.5.1] - 2025-10-12

### Bug Fixes

- Implement debounce for search input to improve performance and prevent unnecessary updates
- Remove unused 'minimal' parameter in feedback view and update version to 1.5.1+108
- Update app domain references from shariktech.com to shareek.app in Android and iOS configurations
- Update subscription management URL to the new domain

### Features

- Update reservation handling to manage service/package detachment and attachment process
- Add referral code functionality to registration and account completion
- Enhance invitation module with app URL and share message functionality
- Add URL copied message to invitation module and localization files
- Update version to 1.5.1+105 and refactor invitation content widget
- Update app icons and assets, refactor launcher configuration
- Implement feedback module with features and issues tabs
- Add suggestions and complaints translation and update feedback tile reference
- Update FeedbackView and FeedbackCard for improved UI and functionality
- Implement Create Post and Post Details functionality
- Enhance post creation with tag selection and update UI components
- Enhance feedback module with view options and localization updates
- Add new translation keys for feedback and time-related phrases in Arabic and English
- Add 'all_posts' translation key and implement tag selection functionality in feedback module
- Update translation keys for posts and requests, add tag selection validation in create post
- Update Arabic translation for post creation and adjust feedback view options
- Add auto send invoice feature with localization and settings management
- Integrate Firebase remote config for dynamic feedback repository initialization
- Enhance password validation and form autovalidation in registration flow
- Enhance opening hours management with improved period validation and error handling
- Add feature flag checks for auto send invoice and help center in lists view
- Implement enhanced tag-style selector for incentive options
- Add Shareek Pay images and update translations for Smart Pay references
- Replace loading indicator with Shareek Pay image in PosReadinessCard
- Update app icons and configure flutter_launcher_icons to remove alpha on iOS

### Other Changes

- Bump version to 1.5.1+101 in pubspec.yaml
- Bump version to 1.5.1+102 in pubspec.yaml
- Update country_picker dependency reference and bump version to 1.5.1+104
- Update version to 1.5.1+118 in pubspec.yaml

### Refactoring

- Simplify PurchaseCard layout and improve widget structure
- Update color constants in PurchaseCard for improved consistency
- Replace TransactionResponse with PurchaseResponse in payment handling across multiple files
- Remove customerReferenceNumber from createPurchase method and replace it with transactionUuid
- Simplify form validation logic in post creation
## [1.2.0] - 2025-07-28

### Bug Fixes

- Ensure navigator context is available before showing installed sheet and checking pending updates
- Update Firebase plugin registrations and versions in GeneratedPluginRegistrant.swift and pubspec.lock
- Correct validation logic for OTP error handling in CustomBottomSheet
- Update translation values for consistency and improve code formatting in reservation details view
- Remove 'beard_shaving' from translations and update services management to use AppStrings
- Reset request status when payment reader is finished to improve transaction handling
- Defualt payment value in payment sheet
- Update NFC title in PosReadinessCard and improve ServiceListTile widget
- Add await to context calls in reservation update and creation logic
- Update platform check in isCurrentDevicePos method and increment version to 1.5.0+85
- Initialize cash and credit controllers in CustomBottomSheet
- Capture previous payment method values and update cash/credit fields on method change
- Update cash/credit field behavior to fill actual price when both are empty
- Correct logic in isPremiumUser getter to accurately reflect subscription status
- Adjust margin and height in filter section for improved layout consistency
- Reorder and add PatternGridTile entries for salon settings, terms and conditions, and contact us
- Update endpoint for complete account and adjust salon status checks
- Adjust spacing in animated toggle switch for improved layout
- Update NearPay device support check to use async method

### Features

- Implement app update service and integrate with app lifecycle
- Enhance update animation and bump version numbers
- Enhance AppUpdateService integration and update version to 1.4.7
- Implement retry logic for showing installed update sheet and improve timer management
- Add subscription management feature with localization support
- Add subscriptions section to ListsView and refactor subscription-related components
- Refactor subscription pricing display and consolidate price text components
- Add localization support for subscription history and update month labels
- Enhance AppUpdateService with robust context handling and retry mechanisms; update version to 1.4.18
- Refactor AppUpdateService to use CustomBottomSheet for update dialogs and improve context handling
- Update Arabic and English translations for app update prompts; bump version to 1.4.20
- Implement user deferral for update prompts to enhance user experience; bump version to 1.4.23
- Update AppUpdateService to handle user deferral for update prompts and remove unused context retry timer
- Enhance error handling for download subscription and timer cancellation
- Update iOS options for in-app update dialog with specific bundle ID
- Update Firebase and OneSignal dependencies to latest versions
- Implement SubscriptionRepository and update import paths in related files
- Implement RSA encryption for subscription process and integrate Tap Payment service
- Update subscription process to use hardcoded payment configuration and remove unused code
- Enhance subscription process with camera permission handling and improved UI feedback
- Refactor subscription management UI and remove unused payment service
- Add premium benefits feature with localization and UI updates
- Update premium benefits localization with structured fallback for multiple languages
- Update Lottie animation size and disable repeat for premium feature display
- Integrate NearPay SDK initialization in main application entry
- Update launch configuration for production mode and add NFC payment functionality
- Add POS Management module with state management and UI components
- Enhance new reservation flow with POS integration and payment handling
- Add NFC support with method channel for checking NFC availability
- Integrate NFC functionality and improve permission checks in NearPay helper
- Enhance OTP authentication flow with error handling and UI improvements
- Improve NearPay payment handling with error messaging and loading indicators
- Add POS device management features with connection handling and translations
- Implement POS readiness check and display status in new reservation flow
- Add nearpayUuid handling in AppServicesImplementation for logout scenarios
- Update POS management to Smart Pay terminology and functionality
- Enhance device registration logic in ReservationManagementCubit
- Update device model handling and improve current device fetching logic
- Add PaymentService for handling NearPay payments and retry logic
- Update Nearpay environment configuration for production and development
- Rename method _isCurrentDevicePos to isCurrentPosActivated for clarity and consistency
- Integrate scrollable_positioned_list for enhanced navigation in new reservation view
- Add production CI/CD stages for prepare, build, deploy, and merge requests
- Update translations for Smart Pay and enhance UI interactions in POS management
- Enhance error handling in Nearpay SDK integration with Sentry logging
- Add module status handling to device connection logic in POS management
- Update launch configuration for development and production flavors
- Enhance POS management with device usage tracking and improved UI
- Refactor reservation handling and improve Nearpay integration with enhanced error handling and logging
- Add device usage error messages and integrate countdown timer in device management
- Add support for Smart Pay in specific countries and update related translations
- Add setReservation method to update reservation state and fix payment status check logic
- Add initUseNearpay parameter to CustomBottomSheet and update payment method in reservation helpers
- Add auto-fill functionality for cash and credit fields, update translations, and bind device ID in payment service
- Implement in-app update handling with flexible and immediate options
- Update PriceText widget to use MoneyText for better currency handling and formatting
- Add support for custom force update page with Lottie animation
- Add ForceUpdateView and integrate with app routing
- Refactor IndicatorButton to use AnimatedContainer and custom loading indicator
- Replace ElevatedButton with IndicatorButton for improved loading state handling
- Add reservation extension for badge color and string handling
- Add quick and advanced time picker options in reservation module
- Add invitation module with sharing functionality
- Add subscription management URL to app strings and update launch URL in available plans page
- Implement complete account functionality for salon setup
- Enhance complete account setup with password validation and submission logic
- Update time selection options in reservation module with new localization keys
- Enhance _SetupSegmentsRow with fully rounded segments option and add action button to _CompactSetupCard
- Update subscription management UI and localization strings; remove unused components
- Implement country preferences service and integrate it into registration and phone number update flows
- Add loading state management to AppSettingsCubit and update UI components for quick login
- Integrate subscription management with auth
- Add cancellation note to reservation and update related logic
- Add invoice download and sharing functionality, update translations
- Enhance PatternGridTile title display with AutoSizeText for better text handling
- Update reservation management to handle service and package updates in all reservations
- Enhance reservation management with price update notifications

### Other Changes

- Update version number in pubspec.yaml for release
- Update Firebase and related dependencies to version 11.15.0 and improve other package versions
- Update version to 1.5.0+90 and adjust dependency types in pubspec.lock
- Update version in pubspec.yaml to 1.5.0+97
- Update version in pubspec.yaml and add animated_toggle_switch dependency in pubspec.lock

### Refactoring

- Improve code readability and maintainability in NewReservationMainLayout by restructuring widget build methods and enhancing state management
- Simplify constructor syntax and improve code formatting in PosRepository and PosManagementCubit; update retrieveDevices call in PosManagementView
- Streamline reservation confirmation process and improve code readability
- Improve code formatting and enhance UI elements in PurchaseCard and ReservationCard
- Simplify TextEditingController initialization and improve cash/credit selection logic in CustomBottomSheet
- Simplify widget data extraction in RemoteTermsDataSource
- Simplify IndicatorButton layout and tap handling logic
- Improve focus listener attachment and success sheet display logic
- Remove unused ProGuard rules and RSA helper class; clean up translation files
- Remove device encryption key asset reference from project files
- Update OTP length to a fixed value and increment version to 1.5.0+91
- Replace loading animation widget with CircularProgressIndicator for better consistency
## [1.4.0] - 2025-08-24

### Bug Fixes

- Update plugin registration and bump package versions in pubspec.lock
- Update currentIndex handling in CustomSalonNavBarWidget for improved state management
- Replace Navigator.pop with context.pop for improved navigation handling
- Replace Navigator.of(context).pop() with context.pop() for improved navigation handling
- Update navigation handling in OtpView to use pushAndPopUntil for improved route management
- Refactor logout confirmation dialog to use CustomBottomSheet for improved UI consistency
- Remove subscription creation button from ListsView for production flavor
- Update user preferences handling and improve payment method management in reservation flow
- Update OTP timer logic
- Enhance city extraction logic in PlacePickerView
- Update OTP timer duration and correct timer logic in OtpCubit
- Refactor service selection logic for improved readability and performance
- Import contacts from different countries
- Clear old snackbars when showing contact permission warnings
- Update translation keys for purchase actions in Arabic and English
- Refactor cash and credit value calculations in Payments widget
- Optimize Gradle performance by conditionally appending properties in gradle.properties
- Add dispose method to unregister TabsRouter in NavigationBarView
- Adjust app version layout alignment and spacing in ListsView
- Correct duplicate entry for app version display in CHANGELOG
- Ensure correct user identification by adding type check in user retrieval logic
- Improve password field behavior by refining loading state checks
- Enhance service selection logic by incorporating request status and read-only state
- Prevent actions during loading state in service selection
- Prevent service selection during loading state in services picker
- *(terms_conditions)* Update header title to a fixed date for consistency
- Update version of a package in pubspec.lock for compatibility

### Features

- Replace fingerprint image with SVG and add face ID support
- Integrate event tracking for user actions and update dependencies
- Enhance event tracking for reservation management and details
- Integrate event tracking for analytics across various modules
- Integrate PostHog for event tracking and analytics
- Add logout endpoint and implement user logout functionality
- Update build script to use Infisical for environment variable management
- Update dependencies and improve OTP view functionality
- Add contact import functionality in specialist editing view
- Enhance salon setup flow with contact import and state management
- Add Flutter contacts and permission handling imports to new purchase view
- Implement salon setup flow with new components and UI enhancements
- Add privacy description for contacts access in InfoPlist
- Enhance salon setup process with working hours and improved navigation
- Update salon setup navigation and enhance context handling
- Refactor button styles to use ElevatedButton.styleFrom for consistency
- Refactor salon setup process to improve step tracking and state management
- Add app version display in ListsView and fetch version in ListsCubit
- Enhance login process by allowing submission via confirm button on keyboard
- Add common services and enhance services management functionality
- Implement welcome sheet for new users and enhance localization strings
- Add new translation keys and update UI components for salon setup process
- Add isSetupFlow parameter to ServiceEditing and SpecialistEditing routes
- Enhance welcome experience with setup guidance
- Add filtering functionality for users based on status and role
- Refactor user retrieval to use filtered users by status and role across multiple modules
- Update user retrieval to filter by roles for specialists and supervisors
- Simplify welcome sheet dismissal by removing redundant navigation calls
- Refactor welcome sheet and setup handling to improve user onboarding experience
- *(help_center)* Implement Help Center feature with local and remote data sources
- *(terms_conditions)* Add endpoints for terms and help center pages and implement data sources with API integration
- Integrate LanguageResolverInitializer in main entry points for improved localization handling
- Add dynamic_page package and update hive_ce version
- Add password specifications and update authentication flow
- Update services management UI with custom bottom sheet adjustments
- Enhance password update flow with confirmation and OTP handling
- Update layout for available users with grid margin adjustments and max items per row
- Update password validator options to require characters
- Refactor OTP endpoint declarations to use dynamic strings based on environment
- Add PasswordRequirementsWidget to display password strength and requirements
- Update BottomAppBarTheme to BottomAppBarThemeData for improved theming
- Update CI configuration to cache .pub-cache and preserve artifacts for faster builds

### Other Changes

- *(changelog)* Add onboarding sheet for new salons in 1.2.0
- Upgrade Android compile SDK version to 36
- Update changelog for version 1.2.1
- Update changelog for version 1.3.0 with new features and fixes
- Improve GitLab CI configuration for better build performance and SDK management
- Correct header level for version 1.3.0 in changelog
- Update version to 1.3.0+38 in pubspec.yaml
- Upgrade get_it dependency to version 8.1.0
- Update Podfile and Info.plist for permissions
- Update changelog for version 1.4.0 and reorder sections
- Remove unused imports and clean up code structure
- Update Gradle and package versions for improved compatibility
- Remove .pub-cache from cache and artifacts in CI configuration

### Refactoring

- Simplify layout structure by removing unnecessary Flexible widgets in InfoCard titles
- Update service card title layout for improved readability
- Update navigation button labels for improved clarity in salon setup flow
- Improve password input handling and adjust bottom sheet height
- Simplify layout and improve user feedback in reservation main layout
- *(help_center)* Update data source methods to handle WidgetData and improve caching logic
- *(terms_conditions)* Simplify getTermsAndConditionsWidgets method by removing unnecessary conditional logic and unused data source method
- Update minItemWidth in ResponsiveGridList for better layout consistency
## [0.0.46] - 2025-05-21

### Features

- Add Terms and Conditions view and routing
- Add validation for equal opening and closing times
## [0.0.45] - 2025-05-21

### Refactoring

- Improve opening hours validation and streamline place picker logic
- Replace ToggleButtons with horizontally scrollable version for better UI
## [0.0.41] - 2025-05-19

### Refactoring

- Improve OTP handling for web compatibility
- Update default selected country to Egypt (EG) across multiple cubits
- Fix OTP late initialization in OtpView
- Update service time keys for clarity in translations
- Update register validations
- Update deactivateSalon endpoint usage in SalonRepository
- Update OTP validation to return error message instead of boolean
- Update validateOtp method to return error messages instead of boolean
## [0.0.24] - 2025-05-05

### Features

- Enhance reservation flow with invoice printing functionality
## [0.0.3-beta] - 2024-05-02
