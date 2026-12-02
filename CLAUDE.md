# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

Orchids is a Flutter (Dart SDK >=3.0) e-commerce clothing app, backed by Firebase (Auth, Firestore, Cloud Functions, Cloud Messaging), with Razorpay for payments (INR). Only Android and iOS have Firebase config (`google-services.json`, `GoogleService-Info.plist`). The other platform folders are Flutter scaffolding. Orientation is locked to portrait.

## Commands

Flutter app (repo root):
- `flutter pub get`: install dependencies
- `flutter run`: run on a connected device or emulator (needs Android/iOS, because Firebase is initialized at startup)
- `flutter analyze`: lint
- `flutter test`: run all tests. To run one file: `flutter test test/widget_test.dart`. To run one test by name: `flutter test --plain-name "<name>"`
- `dart run flutter_launcher_icons`: regenerate app icons from `assets/images/logo.png`

Cloud Functions (`functions/`, Node 16, Firebase project `imageupload-d5819`):
- `npm run serve`: run the functions emulator
- `npm run deploy`: deploy the functions (`firebase deploy --only functions`)
- `npm run logs`: show function logs

Known issues in the tooling:
- `test/widget_test.dart` is the default counter template and fails against this app. `MyApp` needs Firebase and the providers set up in `main()`.
- In `pubspec.yaml`, `flutter_lints` is indented under `flutter_icons:` instead of `dev_dependencies:`. So it is never installed, and `analysis_options.yaml` (`include: package:flutter_lints/flutter.yaml`) cannot resolve it until this is fixed.

## Architecture

**Startup and navigation.** `main.dart` initializes Firebase and wraps the app in a `MultiProvider` with `AuthProvider` and `CartProvider`. It also sets up FCM foreground handling through `utils/notification_services.dart`. `SplashScreen` waits 3 seconds and then goes to `LoginScreen`. Named routes live in `route.dart` (`MyRoutes.generateRoute`), where each screen exposes a `static const routeName`. Only a few screens are registered there. Most screens (category, product detail, cart, orders) are opened with `Navigator.push(MaterialPageRoute(...))`. A new named route has to be added to the `switch` in `route.dart`.

**Auth.** Phone OTP via Firebase Auth (`auth/login_view.dart` → `auth/otp_screen.dart` → `auth/registration_screen.dart`). Profile data is stored in `users/{uid}`. FCM device tokens are stored in `users/{uid}/tokens/{token}` (the token is the doc id; written in `homescreen.dart`).

**State.** `provider` with `ChangeNotifier`. There is no repository layer. Screens often query Firestore directly with `StreamBuilder`/`FutureBuilder`. `services/` holds thin Firestore helpers (`CartServices`, `OrderServices`, `FirebaseService`). These read `FirebaseAuth.instance.currentUser` when they are constructed, so they must be created after login.

**Firestore data model (implied by the code):**
- `categories/{id}/subcategories/{id}/items/{id}`: the product catalog
- `cart/{uid}/items/{id}`: cart lines (`itemId, productName, productImage, price, qty, total, size`). `CartProvider.getCartTotal()` adds up `total`.
- `orders/{id}`: orders, with `userId` and `orderStatus` (`Ordered` → `Packed` → `Shipped` → `Delivered`). `OrderServices` maps each status to a color and icon.
- Logging and error collections: `log`, `otpError`, `RazorPaylog`
- `customers/{uid}/userAddress` is still used for addresses in `FirebaseService`

**Payments.** `screens/cart/bill_confirmation.dart` calls the callable Cloud Function `myRazorPayFunction` with `amount`. The function creates a Razorpay order through the REST API and returns it. The app then opens the `razorpay_flutter` checkout and saves the order through `OrderServices.saveOrder`. COD or online payment is chosen with `CartProvider.cod`.

**Notifications.** The `notifystatusToCustomer` Firestore trigger (`functions/index.js`) runs when an `orders/{orderId}` doc is updated. It sends an FCM push message with the new `orderStatus` to every token in `users/{order.userId}/tokens`. In the app, foreground messages are shown with `flutter_local_notifications`.

**Static content.** The home screen sections, trending items, and "style with" / "others also bought" lists are hardcoded in `constants.dart` and `modal/` (`Item`, `Product`, and the catalog/trending models), using remote image URLs. They do not come from Firestore. `kPrimaryColor` (`0xff967bb6`) and the `OpenSans` font are the theme base.

## Secrets

Razorpay credentials are hardcoded in `functions/index.js` and `lib/utils/razorpay_credentials.dart`, and both files are committed. Do not copy them anywhere else or print them in output. Code that needs Razorpay keys should read them from the existing locations or from config (for example Firebase functions config or secrets), not add new copies.
