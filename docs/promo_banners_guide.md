# Promo Banners Configuration Guide

## Overview
The home screen promo carousel now supports dynamic banners loaded from Firebase Remote Config with configurable actions (internal navigation or external links).

## Model Structure

### PromoResource
```dart
class PromoResource {
  final String path;              // Image path or URL
  final PromoActionType actionType; // none, internal, or external
  final String? actionValue;      // Route path or URL
  final String? title;            // Optional accessibility title

  // Optional constraints (all are optional; missing values mean "no constraint")
  final String? minAppVersion;    // String semver (e.g. "2.1.0")
  final String? maxAppVersion;    // String semver (e.g. "3.0.0")
  final DateTime? endsAt;        // UTC expiry timestamp (ISO-8601)

  // Target audience restrictions
  final List<String>? userRoles;        // Use UserRole.value: 'specialist', 'admin', 'super-admin'
  final List<String>? salonStatuses;    // Use SalonStatus.value: 'active', 'demo', etc.
  final bool? subscriptionRequired;      // If true, show only when salon has an active subscription

  // Permission guards
  final List<String>? showPermissions;     // List of permission keys; banner shown only if any are granted
  final List<String>? interactPermissions; // List of permission keys; action allowed only if any are granted
}
```

### PromoActionType
- `none`: Banner displays without any tap action
- `internal`: Navigate to internal route within the app
- `external`: Open external URL in browser

## Firebase Remote Config Setup

### Configuration Key
Add a parameter in Firebase Remote Config with the key: **`promo_banners`**

### JSON Format
The value should be a JSON array with the following structure:

```json
[
  {
    "path": "assets/images/promo1.png",
    "actionType": "internal",
    "actionValue": "/services",
    "title": "View Services",
    "minAppVersion": "2.1.0",
    "maxAppVersion": "3.0.0",
    "endsAt": "2026-12-31T23:59:59Z",
    "userRoles": ["specialist", "admin"],
    "salonStatuses": ["active"],
    "subscriptionRequired": true,
    "showPermissions": ["promo_view"],
    "interactPermissions": ["promo_tap"]
  },
  {
    "path": "https://example.com/banner2.jpg",
    "actionType": "external",
    "actionValue": "https://example.com/special-offers",
    "title": "Special Offers",
    "minAppVersion": "2.5.0"
  },
  {
    "path": "assets/images/promo3.png",
    "actionType": "none"
  }
]
```

## Field Descriptions

| Field                  | Type          | Required    | Description                                                                                                            |
| ---------------------- | ------------- | ----------- | ---------------------------------------------------------------------------------------------------------------------- |
| `path`                 | String        | Yes         | Local asset path (e.g., `assets/images/banner.png`) or remote URL                                                      |
| `actionType`           | String        | No          | Action type: `"none"`, `"internal"`, or `"external"`. Default: `"none"`                                                |
| `actionValue`          | String        | Conditional | Required if `actionType` is `"internal"` or `"external"`. Route path for internal navigation or URL for external links |
| `title`                | String        | No          | Accessibility title for screen readers                                                                                 |
| `minAppVersion`        | String        | No          | Minimum app version (semver) required to display this banner                                                           |
| `maxAppVersion`        | String        | No          | Maximum app version (semver) allowed for this banner to display                                                        |
| `endsAt`               | String        | No          | UTC expiry timestamp (ISO-8601) after which the banner is hidden                                                       |
| `userRoles`            | Array[String] | No          | List of `UserRole.value` strings allowed to see the banner (e.g. `"specialist"`, `"admin"`)                            |
| `salonStatuses`        | Array[String] | No          | List of `SalonStatus.value` strings allowed to see the banner (e.g. `"active"`, `"demo"`)                              |
| `subscriptionRequired` | Boolean       | No          | When true, banner is shown only if the salon has an active subscription.                                               |
| `showPermissions`      | Array[String] | No          | A list of permission keys; banner is shown only if the user has at least one of these permissions.                     |
| `interactPermissions`  | Array[String] | No          | A list of permission keys; banner tap/action is enabled only if the user has at least one of these permissions.        |
## Action Types

### None
No action when tapped. Used for informational banners.
```json
{
  "path": "assets/images/info_banner.png",
  "actionType": "none"
}
```

### Internal Navigation
Navigates to a route within the app using AutoRoute paths.
```json
{
  "path": "assets/images/services_promo.png",
  "actionType": "internal",
  "actionValue": "/services",
  "title": "View Services"
}
```

**Common internal routes:**
- `/services` - Services list
- `/reservations` - Appointments view
- `/specialists` - Staff management
- `/settings` - Settings page

### External URL
Opens URL in external browser.
```json
{
  "path": "assets/images/website_promo.png",
  "actionType": "external",
  "actionValue": "https://example.com/promotions",
  "title": "View Promotions"
}
```

## Default Banners
If Firebase Remote Config is not set or fails to load, the app falls back to default banners:
- `assets/images/Shareek_Light.png`
- `assets/images/Shareek_Light1.png`
- `assets/images/Shareek_Dark.png`

## Testing

### 1. Local Testing with Default Banners
The default banners will display automatically on first load.

### 2. Testing Firebase Remote Config
1. Add the `promo_banners` parameter in Firebase Console
2. Set the JSON configuration
3. Publish changes
4. Pull to refresh the home screen in the app

### 3. Testing Actions
- **Internal routes**: Ensure the route paths match your AutoRoute configuration
- **External URLs**: Test with valid URLs and verify they open in external browser
- **No action**: Verify banner displays but doesn't respond to taps

## Code Integration

### State Management
```dart
// HomeState holds the promo banners
final List<PromoResource> promoBanners;

// HomeCubit loads them on home screen initialization
Future<void> loadHome() async {
  final List<PromoResource> promoBanners = await _loadPromoBanners();
  emit(state.copyWith(promoBanners: promoBanners));
}
```

### UI Component
```dart
// HomePromoCarousel handles display and action execution
HomePromoCarousel(banners: state.promoBanners)
```

## Error Handling
- **Invalid JSON**: Logs warning and returns empty list
- **Parse errors**: Logs individual item errors and continues parsing remaining items
- **Network errors**: Falls back to default banners
- **Invalid routes**: AutoRoute will handle navigation errors
- **Invalid URLs**: URL validation prevents invalid external links from launching

## Best Practices

1. **Image Optimization**: Use optimized images (WebP or compressed PNG/JPG)
2. **Aspect Ratio**: Keep banners at 16:9 or similar aspect for consistency
3. **File Size**: Keep images under 500KB for fast loading
4. **Testing**: Test all routes and URLs before publishing to production
5. **Fallback**: Always ensure default banners exist in assets
6. **Accessibility**: Provide meaningful titles for screen reader support
7. **Cache Duration**: Set appropriate cache duration in Firebase Remote Config (e.g., 12 hours)

## Troubleshooting

### Banners Not Showing
- Check Firebase Remote Config is properly initialized
- Verify `promo_banners` key is correct
- Check JSON format is valid
- Review app logs for parsing errors

### Action Not Working
- **Internal**: Verify route path exists in AutoRoute configuration
- **External**: Ensure URL is well-formed and accessible
- Check console logs for navigation errors

### Images Not Loading
- Verify asset paths are correct in `pubspec.yaml`
- For remote images, check URL accessibility
- Review error logs for image loading failures

## Future Enhancements
Potential additions:
- Analytics tracking for banner taps
- A/B testing different banner configurations
- Scheduling banners for specific time periods
- User segmentation for targeted banners
- Deep linking support for complex navigation flows
