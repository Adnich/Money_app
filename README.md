# Money App

Money App is a Flutter banking simulation developed by Adna Kargić during a software development internship. It records simulated top-ups and payments, displays a running balance and evaluates sample loan requests. The app stores demo activity locally in Hive.

## Application flows

- Browse transaction history by date and open individual transaction details.
- Enter a simulated payment or top-up and see the balance change.
- Evaluate a sample loan request using local demo rules. The only HTTP integration fetches a random input for the rules and falls back to a local generator if unavailable.

The loan form is evaluated on the device. The demo does not use bank accounts, a payment processor or customer authentication.

## Demo

The browser demo shows a fictional £25.50 top-up and the resulting balance.

<p>
  <img src="docs/screenshots/transactions.png" width="210" alt="Money App transaction history and balance with a synthetic top-up">
  <img src="docs/screenshots/top-up.png" width="210" alt="Money App top-up amount entry with a synthetic £25.50">
</p>

## Architecture

`lib/main.dart` opens Hive storage and wires up `TransactionBloc` and `LoanBloc`. State transitions live in `lib/blocs/`, models and Hive adapters in `lib/models/`, and UI in `lib/screens/`. The transaction and loan boxes store records on the device. The HTTP request and fallback live in `lib/services/loan_decision_service.dart`.

## Run and test

Install Flutter with a supported Dart 3.x SDK. The current validation used Flutter 3.41.5 and Dart 3.11.3.

~~~sh
flutter pub get
flutter test
flutter build web
~~~

Serve `build/web/` over local HTTP to open the web build. To run on an Android device or emulator, list targets with `flutter devices` and launch with `flutter run -d <android-device-id>`. Use demonstration names and amounts when testing.

The test suite checks BLoC balance updates, reload of a temporary Hive history and validation on the top-up keypad. The tests make no network requests. `flutter analyze` still reports existing informational style and deprecation findings.
