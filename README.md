# Orchids

Orchids is a clothing shopping app built with Flutter and Firebase. Users sign in with their phone number, browse products by category, add items to a cart, and pay online with Razorpay or choose cash on delivery. They get push notifications as their order moves from ordered to delivered.

## Features

- Phone number login with OTP (Firebase Auth), then a registration step for profile details and an address filled in from the device location
- Home screen with banners, sections, trending categories and new arrivals
- Browsing by category and subcategory, product detail pages with size selection, and search
- A cart stored in Firestore, with quantity changes and a running total
- Checkout with Razorpay (INR) or cash on delivery
- Order history, order details, order cancellation, and status tracking (Ordered → Packed → Shipped → Delivered)
- Push notifications when an order's status changes (Firebase Cloud Messaging)

## Tech stack

| Area | Used |
| --- | --- |
| App | Flutter (Dart SDK >=3.0), `provider` for state |
| Backend | Firebase Auth, Cloud Firestore, Cloud Functions (Node 16), Cloud Messaging |
| Payments | Razorpay (`razorpay_flutter`, and the Razorpay Orders API called from a Cloud Function) |
| Platforms | Android and iOS |

## Getting started

### Prerequisites

- The Flutter SDK (with Dart 3)
- Android Studio or Xcode, and a device or emulator
- Node.js 16 and the Firebase CLI (`npm install -g firebase-tools`), if you work on the Cloud Functions

### Run the app

```bash
flutter pub get
flutter run
```

The app initializes Firebase when it starts, so run it on Android or iOS. Firebase config is already in `android/app/google-services.json` and `ios/Runner/GoogleService-Info.plist`. To use your own Firebase project, replace both files, or run `flutterfire configure`.

### Lint and test

```bash
flutter analyze
flutter test
```

### Cloud Functions

```bash
cd functions
npm install
npm run serve    # run the local emulator
npm run deploy   # deploy to the Firebase project in .firebaserc
```

| Function | Trigger | What it does |
| --- | --- | --- |
| `myRazorPayFunction` | HTTPS callable | Creates a Razorpay order for the amount the app sends |
| `notifystatusToCustomer` | Update to a doc in `orders/{orderId}` | Sends a push notification with the new order status to the customer's devices |

## Project structure

```
lib/
  main.dart            App entry: Firebase setup, providers, notifications
  app/                 Route table and splash screen
  core/                Constants, config, utilities, shared widgets (app bar, drawer)
  data/
    models/            Data models and static catalog content
    services/          Firestore helpers for cart, orders, users
  providers/           AuthProvider, CartProvider (ChangeNotifier)
  features/            One folder per area: auth, profile, home, category,
                       catalog, section, product, cart, orders, search
test/                  Unit and widget tests, mirroring lib/
functions/             Firebase Cloud Functions (Node.js)
assets/, fonts/        Images and the OpenSans font
```

## Firestore collections

| Collection | Contents |
| --- | --- |
| `users/{uid}` | User profile, plus FCM device tokens in `tokens/{token}` |
| `categories/{id}/subcategories/{id}/items/{id}` | Product catalog |
| `cart/{uid}/items/{id}` | The user's cart |
| `orders/{id}` | Orders, with `userId` and `orderStatus` |

## Resources

- [Flutter documentation](https://docs.flutter.dev/)
- [FlutterFire (Firebase for Flutter)](https://firebase.flutter.dev/)
- [Razorpay Flutter integration](https://razorpay.com/docs/payments/payment-gateway/flutter-integration/)
