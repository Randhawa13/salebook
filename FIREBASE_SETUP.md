# Firebase Setup for SaleBook

This project now uses **Firebase Authentication** with Google Sign-In. Follow the steps below to connect your own Firebase project.

## 1. Create a Firebase project

1. Go to the [Firebase Console](https://console.firebase.google.com/).
2. Click **Add project** and follow the prompts.
3. Enable **Google** as a sign-in provider:
   - Build > Authentication > Sign-in method > Google > Enable.
   - Set a support email.

## 2. Register your apps

Register each platform you want to support (Android, iOS, Web, macOS, Windows, Linux) under **Project settings > Your apps**.

- **Android**: use package name `com.salebook.app.salebook`.
- **iOS / macOS**: use bundle ID `com.salebook.app.salebook`.
- **Web / Windows / Linux**: provide a nickname; Firebase will generate an app ID.

## 3. Copy configuration values

Open `lib/firebase_options.dart` and replace every `YOUR_*` placeholder with the real value from your Firebase project.

You can find the values in **Project settings > Your apps** by selecting each app.

### Web / Windows / Linux

These platforms can share the Web API key and auth domain:

- `apiKey` → Web API key
- `authDomain` → `<project-id>.firebaseapp.com`
- `projectId` → your project ID
- `storageBucket` → `<project-id>.appspot.com`
- `messagingSenderId` → sender ID
- `appId` → the platform-specific app ID

### Android

- `apiKey` → Android API key
- `appId` → Android app ID
- `projectId`, `messagingSenderId`, `storageBucket` → project-wide values

### iOS / macOS

- `apiKey` → iOS API key
- `appId` → iOS / macOS app ID
- `iosClientId` → iOS / macOS client ID from `GoogleService-Info.plist`
- `iosBundleId` → `com.salebook.app.salebook`
- project-wide values as above

## 4. Configure Google Sign-In client IDs

### Android

1. In the Firebase Console, download `google-services.json` for your Android app (optional if you use `firebase_options.dart`).
2. Copy the **Web client ID** from `google-services.json`:
   - Look for the `oauth_client` entry with `"client_type": 3`.
3. Paste it into `android/app/src/main/res/values/strings.xml` as `default_web_client_id`.

### iOS

1. In the Firebase Console, download `GoogleService-Info.plist` for your iOS app.
2. Copy the `CLIENT_ID` value and paste it into `ios/Runner/Info.plist` as `GIDClientID`.
3. Copy the `REVERSED_CLIENT_ID` value and paste it into the `CFBundleURLSchemes` array.

## 5. Install dependencies

Run:

```bash
flutter pub get
```

## 6. Run the app

```bash
flutter run
```

After signing in with Google, the app will authenticate with Firebase and the user's **Firebase UID** will be used as their account ID. The user stays signed in automatically until they log out.

## 7. Enable Cloud Firestore

1. In the Firebase Console, go to **Build > Firestore Database** and click **Create database**.
2. Choose **Start in production mode** (you will update the rules below).
3. Select a region close to your users.

### Security rules

Open **Firestore Database > Rules** and replace the default rules with:

```rules
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can only read/write their own data.
    match /users/{userId}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

Click **Publish**.

## 8. Cloud backup & restore

The app now backs up the following data to Firestore:

- Business profile (`companies`)
- Customers & suppliers (`customers`)
- Products (`products`)
- Invoices, purchase invoices, credit notes, debit notes
- Expenses & categories
- Stock adjustments & delivery challans
- Audit logs
- App settings (theme, language, PIN, subscription, dashboard options, paper width, reminders)

E-way bill fields are part of the invoice documents. Reports and rate cards are regenerated from the restored data. OCR bill scans are not persisted locally, so they cannot be backed up.

### Backup behavior

- **Manual**: Settings > Backup & Restore > **Save all data to Firebase**.
- **Automatic**: The app watches Hive boxes for changes and uploads dirty data every 15 minutes while running, plus one upload when the app goes to the background.
- **Restore**: Settings > Backup & Restore > **Download data from Firebase**. This replaces all local data with the cloud copy.

## 9. Subscription plans per user

Each user's subscription is stored in Firestore under their Firebase UID. The app reads this document on sign-in and writes it after a successful payment.

### Firestore path

```
users/{firebaseUid}
```

### Subscription document fields

| Field | Type | Example | Description |
|-------|------|---------|-------------|
| `plan` | string | `premium` | Tier: `basic`, `standard`, or `premium`. |
| `billingCycle` | string | `yearly` | Duration: `monthly`, `halfYearly`, or `yearly`. |
| `startDate` | timestamp | `10 July 2026` | When the plan became active. |
| `expiryDate` | timestamp | `10 July 2027` | When the plan expires. |
| `paymentStatus` | string | `active` | Payment status (currently always `active` on success). |
| `walletRef` | string | `PTPREA1B2C3D4E5F6` | Order/reference ID from the payment. |

### How the app uses it

- On sign-in, the app fetches `users/{firebaseUid}` and restores the user's plan locally.
- On sign-out, the local plan is reset to **Basic / No active plan**.
- If a different user signs in on the same device, their own subscription is loaded from Firestore.

### Manually set a user's plan (for testing or support)

1. Open **Firebase Console > Firestore Database**.
2. Create or edit the document at `users/{firebaseUid}`.
3. Add the fields above with a future `expiryDate`.
4. The next time the user opens the app while signed in, they will see that plan active.

> To find a user's Firebase UID, go to **Authentication > Users** in the Firebase Console.

## 10. Deploy the payment activation backend

The app verifies payments through a Vercel backend. After verification, it calls an `/activate` endpoint that writes the subscription to Firestore from a trusted server.

### If you see "Activation returned status 404"

The `/activate` endpoint is missing from your deployed backend. The backend code is included in this repository at `backend/vercel/`.

### Deploy steps

1. Go to `backend/vercel/`:

   ```bash
   cd backend/vercel
   ```

2. Install dependencies:

   ```bash
   npm install
   ```

3. Create a Firebase service account:

   - Firebase Console > **Project settings > Service accounts**.
   - Click **Generate new private key**.
   - Save the JSON file securely.

4. Set Vercel environment variables:

   ```env
   FIREBASE_PROJECT_ID=your-project-id
   FIREBASE_CLIENT_EMAIL=firebase-adminsdk-xxxxx@your-project-id.iam.gserviceaccount.com
   FIREBASE_PRIVATE_KEY="-----BEGIN PRIVATE KEY-----\n...\n-----END PRIVATE KEY-----\n"
   VERIFY_PAYMENT_BEFORE_ACTIVATE=true
   ```

5. Deploy:

   ```bash
   npx vercel --prod
   ```

6. Make sure `lib/core/constants/payment_config.dart` points `_baseUrl` to your deployed domain.

See `backend/vercel/README.md` for full details.

## Troubleshooting

- **PlatformException(sign_in_failed)**: double-check the Web client ID on Android or the `GIDClientID` / reversed URL scheme on iOS.
- **FirebaseException (no app)**: make sure `lib/firebase_options.dart` contains valid values for the platform you are running.
- **Permission denied**: verify the Firestore rules above and that the signed-in user's UID matches the `users/{uid}` path.
- **Account picker not shown on second sign-in**: the app calls both `FirebaseAuth.instance.signOut()` and `GoogleSignIn.signOut()`. If you want to fully disconnect the account, replace `signOut()` with `disconnect()` in `AuthService`.
