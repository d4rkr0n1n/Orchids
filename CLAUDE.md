# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

Orchids is a Flutter (Dart SDK >=3.0) e-commerce clothing app, backed by Firebase (Auth, Firestore, Cloud Functions, Cloud Messaging), with Razorpay for payments (INR). Only Android and iOS have Firebase config (`google-services.json`, `GoogleService-Info.plist`). The other platform folders are Flutter scaffolding. Orientation is locked to portrait.

## Commands

Flutter app (repo root):
- `flutter pub get`: install dependencies
- `flutter run`: run on a connected device or emulator (needs Android/iOS, because Firebase is initialized at startup)
- `flutter analyze`: lint
- `flutter test`: run all tests. To run one file: `flutter test test/data/models/user_test.dart`. To run one test by name: `flutter test --plain-name "<name>"`
- `dart run flutter_launcher_icons`: regenerate app icons from `assets/images/logo.png`

Cloud Functions (`functions/`, Node 16, Firebase project `imageupload-d5819`):
- `npm run serve`: run the functions emulator
- `npm run deploy`: deploy the functions (`firebase deploy --only functions`)
- `npm run logs`: show function logs

Testing and tooling notes:
- Tests in `test/` mirror the `lib/` layout and cover only code that runs without Firebase: models, the static catalog data, and simple widgets. Almost every screen imports a chain that reaches Firebase, or code that no longer compiles (see the next item), so screens have no tests yet.
- `pubspec.lock` was resolved with an older Flutter SDK. On newer Flutter, `ElevatedButton.styleFrom(primary:)` (`features/auth/registration_screen.dart`, `features/cart/order_done.dart`) and `TextTheme.headline6` (`features/search/search_screen.dart`) no longer exist, so `flutter analyze` reports 4 errors and any test that imports those files fails to compile.
- In `pubspec.yaml`, `flutter_lints` is indented under `flutter_icons:` instead of `dev_dependencies:`. So it is never installed, and `analysis_options.yaml` (`include: package:flutter_lints/flutter.yaml`) cannot resolve it until this is fixed.
- Running `flutter pub get` on a newer Flutter SDK rewrites `pubspec.lock` (SDK-pinned packages), adds an `analyzer: exclude:` block to `analysis_options.yaml`, and regenerates the desktop plugin registrants under `linux/`, `macos/` and `windows/`. Restore those files (`git checkout -- pubspec.lock analysis_options.yaml linux macos windows`) unless upgrading the SDK is the task.

## Architecture

**Layout.** `lib/main.dart` is the entry point. `app/` holds the route table and the splash screen. `core/` holds constants, config, utilities and shared widgets (app bar, drawer). `data/` holds `models/` and the Firestore `services/`. `providers/` holds the `ChangeNotifier`s. `features/<name>/` holds the screens for one area: auth, profile, home, category, catalog, section, product, cart (including checkout), orders, search. Internal imports use `package:orchids/...`.

**Startup and navigation.** `main.dart` initializes Firebase and wraps the app in a `MultiProvider` with `AuthProvider` and `CartProvider`. It also sets up FCM foreground handling through `core/utils/notification_services.dart`. `SplashScreen` waits 3 seconds and then goes to `LoginScreen`. Named routes live in `app/route.dart` (`MyRoutes.generateRoute`), where each screen exposes a `static const routeName`. Only a few screens are registered there. Most screens (category, product detail, cart, orders) are opened with `Navigator.push(MaterialPageRoute(...))`. A new named route has to be added to the `switch` in `app/route.dart`. There are two `ProductScreen` classes: `app/route.dart` uses the one in `features/product/`. `features/category/product_screen.dart` is an unused copy with the same class name, so check which one you import.

**Auth.** Phone OTP via Firebase Auth (`features/auth/`: `login_view.dart` → `otp_screen.dart` → `landing_screen.dart` → `registration_screen.dart`). Profile data is stored in `users/{uid}`. FCM device tokens are stored in `users/{uid}/tokens/{token}` (the token is the doc id; written in `features/home/homescreen.dart`).

**State.** `provider` with `ChangeNotifier`. There is no repository layer. Screens often query Firestore directly with `StreamBuilder`/`FutureBuilder`. `data/services/` holds thin Firestore helpers (`CartServices`, `OrderServices`, `FirebaseService`). These read `FirebaseAuth.instance.currentUser` when they are constructed, so they must be created after login.

**Firestore data model (implied by the code):**
- `categories/{id}/subcategories/{id}/items/{id}`: the product catalog
- `cart/{uid}/items/{id}`: cart lines (`itemId, productName, productImage, price, qty, total, size`). `CartProvider.getCartTotal()` adds up `total`.
- `orders/{id}`: orders, with `userId` and `orderStatus` (`Ordered` → `Packed` → `Shipped` → `Delivered`). `OrderServices` maps each status to a color and icon.
- Logging and error collections: `log`, `otpError`, `RazorPaylog`
- `customers/{uid}/userAddress` is still used for addresses in `FirebaseService`

**Payments.** `features/cart/bill_confirmation.dart` calls the callable Cloud Function `myRazorPayFunction` with `amount`. The function creates a Razorpay order through the REST API and returns it. The app then opens the `razorpay_flutter` checkout and saves the order through `OrderServices.saveOrder`. COD or online payment is chosen with `CartProvider.cod`.

**Notifications.** The `notifystatusToCustomer` Firestore trigger (`functions/index.js`) runs when an `orders/{orderId}` doc is updated. It sends an FCM push message with the new `orderStatus` to every token in `users/{order.userId}/tokens`. In the app, foreground messages are shown with `flutter_local_notifications`.

**Static content.** The home screen sections, trending items, and "style with" / "others also bought" lists are hardcoded in `core/constants.dart` and `data/models/` (`Item`, `Product`, and the catalog/trending models), using remote image URLs. They do not come from Firestore. `kPrimaryColor` (`0xff967bb6`) and the `OpenSans` font are the theme base.

## Secrets

Razorpay credentials are hardcoded in `functions/index.js` and `lib/core/config/razorpay_credentials.dart`, and both files are committed. Do not copy them anywhere else or print them in output. Code that needs Razorpay keys should read them from the existing locations or from config (for example Firebase functions config or secrets), not add new copies.
