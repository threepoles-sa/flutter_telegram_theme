# Salon application template

## Environment Variables

To run this application, you'll need to set the following environment variables:

- `API_URL`: The base URL for API endpoints.
- `SENTRY_URL`: The sentry URL for error reporting.
- `ONE_SIGNAL_KEY`: The OneSignal key for push notifications
- `GOOGLE_MAPS_API_KEY_ANDROID`: The Google Maps API key for Android
- `GEOCODING_KEY`: The Google Geocoding API key
- `PLACE_DETAILS_KEY`: The Google Place Details API key

### Setting Environment Variables

You can set these environment variables by creating a `.env` file at the root of the project. Add the following content
to the `.env` file:

```plaintext
API_URL=https://api.example.com
SENTRY_URL=https://sentry.example.com
ONE_SIGNAL_KEY=KEY
GOOGLE_MAPS_API_KEY_ANDROID=KEY
GEOCODING_KEY=KEY
PLACE_DETAILS_KEY=KEY
```

Then run the following command to generate the environment variables:

```bash
dart run build_runner build
```

---

## App localization

The localization is done using the [easy_localization](https://pub.dev/packages/easy_localization) package.

The localization files are available in the `assets/translations` directory.

To generate the localization file after updating localization content or adding a new locale, run the following command:

```bash
  dart run easy_localization:generate -f keys -S .\assets\translations\ -O .\lib\data\translations\ -o locale_keys.g.dart
```