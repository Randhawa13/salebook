# How to Check Which User Has Which Subscription — Salebook

This guide explains how to determine which subscription plan a user has, using **Firebase Auth** + **Cloud Firestore** in the **Salebook** Flutter app.

---

## 1. How Subscriptions Are Stored

Each user's subscription is stored directly inside the `users` collection document.

### Firestore Document Path

```
/users/{uid}
```

`uid` is the Firebase Auth user ID (`FirebaseAuth.instance.currentUser!.uid`).

### Example User Document (Active Subscription)

When a user has an active paid plan, the `users/{uid}` document contains these fields directly:

```json
{
  "plan": "standard",
  "billingCycle": "yearly",
  "startDate": "Timestamp(...)",
  "expiryDate": "Timestamp(2026-08-10T00:00:00Z)",
  "paymentStatus": "active",
  "walletRef": "PTSTA1A2B3C4D5E6F7G8H9I0J"
}
```

### Free / Basic User Document

A user without an active subscription will have an empty `users/{uid}` document (or one with only subcollections). The app falls back to `SubscriptionTier.basic`.

In the Firebase Console, this looks like the document has no fields, but you see subcollections:

```
users/{uid}
  ├── metadata/
  │   └── lastBackup
  ├── payments/
  │   └── {orderId}
  └── settings/
      └── app
```

If you do **not** see `plan`, `expiryDate`, `walletRef`, etc. on the parent `users/{uid}` document, that user is currently on the **Basic (free)** plan.

### Cached Subscription Backup

The app also keeps a cached copy of the subscription in `SharedPreferences`, which is backed up to Firestore via `CloudBackupService`:

```
/users/{uid}/settings/app
```

This document may contain these cached subscription fields:

| Field | Type | Meaning |
|-------|------|---------|
| `subscription_tier` | `int` | Cached tier index (`0 = basic`, `1 = standard`, `2 = premium`). |
| `subscription_duration` | `int` | Cached duration index (`0 = monthly`, `1 = halfYearly`, `2 = yearly`). |
| `subscription_start` | `int` | Cached start date (milliseconds since epoch). |
| `subscription_expiry` | `int` | Cached expiry date (milliseconds since epoch). |

> ⚠️ These cached values are **not** the source of truth. They are only used as a fallback when Firestore is unreachable. The canonical subscription is always on the parent `users/{uid}` document.

---

## 2. Current Implementation in This Project

### Relevant Files

| File | Purpose |
|------|---------|
| `lib/domain/providers/subscription_provider.dart` | Reactive subscription state, tier/feature definitions, caching. |
| `lib/data/models/user_subscription_model.dart` | Firestore subscription document model. |
| `lib/data/repositories/subscription_repository_impl.dart` | Fetch and activate subscriptions in Firestore. |
| `lib/domain/repositories/subscription_repository.dart` | Repository contract. |
| `lib/core/utils/subscription_feature_map.dart` | Maps dashboard options to required subscription tiers. |
| `lib/presentation/widgets/feature_guard.dart` | UI widgets that lock/unlock features by tier. |
| `lib/domain/services/auth_service.dart` | Firebase Auth + Google Sign-In helpers. |
| `lib/core/constants/payment_config.dart` | UPI QR / Paytm / Vercel backend configuration. |
| `lib/data/repositories/payment_repository_impl.dart` | Payment verification + plan activation API calls. |

### Data Model — `UserSubscriptionModel`

```dart
class UserSubscriptionModel {
  final String plan;            // e.g. "basic", "standard", "premium"
  final String billingCycle;    // e.g. "monthly", "halfYearly", "yearly"
  final DateTime startDate;
  final DateTime expiryDate;
  final String paymentStatus;   // default "active"
  final String walletRef;       // orderId / transaction reference
}
```

### Subscription Tiers and Durations

```dart
enum SubscriptionTier { basic, standard, premium }

enum SubscriptionDuration { monthly, halfYearly, yearly }
```

### Pricing Table

| Tier | Monthly | Half-Yearly | Yearly |
|------|---------|-------------|--------|
| Basic | ₹120 | ₹600 | ₹1,100 |
| Standard | ₹180 | ₹900 | ₹1,600 |
| Premium | ₹240 | ₹1,200 | ₹2,100 |

---

## 3. How the App Determines the Current Plan

The app reads the user's subscription from Firestore and compares `expiryDate` against the current time. It also caches the subscription in `SharedPreferences` (keyed by UID) so the app works offline.

### Using `subscriptionProvider` (Recommended — Reactive with Riverpod)

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salebook/domain/providers/subscription_provider.dart';

class PlanBadge extends ConsumerWidget {
  const PlanBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscription = ref.watch(subscriptionProvider);

    if (subscription.isActive) {
      return Text(
        '${subscription.tier.name} · expires ${_formatDate(subscription.expiryDate)}',
      );
    }
    return const Text('Basic Plan');
  }
}
```

### Refresh Active Status

```dart
await ref.read(subscriptionProvider.notifier).refreshStatus();

final subscription = ref.read(subscriptionProvider);

if (subscription.isActive) {
  print('Active plan: ${subscription.tier.name}');
} else {
  print('User is on Basic plan');
}
```

### Load Subscription for a Specific User

```dart
await ref.read(subscriptionProvider.notifier).loadForUser(uid);
```

The provider automatically loads the subscription when `authProvider` changes (sign-in / sign-out).

---

## 4. Check Subscription for the Current User

### Method 1: Using `SubscriptionRepository.getSubscription()`

```dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:salebook/data/repositories/subscription_repository_impl.dart';

Future<void> checkMyPlan() async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) {
    print('User not signed in');
    return;
  }

  final repo = SubscriptionRepositoryImpl();
  final subscription = await repo.getSubscription(uid);

  if (subscription == null) {
    print('Basic user (no subscription document)');
    return;
  }

  final now = DateTime.now();
  if (subscription.expiryDate.isBefore(now)) {
    print('Basic user (subscription expired)');
  } else {
    print('Paid user: ${subscription.plan}');
    print('Billing cycle: ${subscription.billingCycle}');
    print('Expires: ${subscription.expiryDate}');
    print('Order ID: ${subscription.walletRef}');
  }
}
```

### Method 2: Direct Firestore Read

```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

Future<String> getCurrentUserPlanName() async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return 'Guest';

  final doc = await FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .get();

  if (!doc.exists || doc.data() == null) return 'Basic';

  final data = doc.data()!;
  final expiry = data['expiryDate'] as Timestamp?;

  if (expiry == null) return 'Basic';
  if (expiry.toDate().isBefore(DateTime.now())) return 'Basic (Expired)';

  return data['plan']?.toString() ?? 'Basic';
}
```

---

## 5. Check Subscription for Any User (Admin Use)

If you need to look up another user's plan from an admin dashboard or support tool:

```dart
Future<UserSubscriptionModel?> getUserPlan(String uid) async {
  final repo = SubscriptionRepositoryImpl();
  return repo.getSubscription(uid);
}
```

> ⚠️ Never let a normal user read another user's `users/{uid}` document unless your Firestore security rules explicitly allow it.

---

## 6. Check Subscription from Firebase Console

You can manually inspect any user's subscription directly in the Firebase console.

### Steps

1. Go to [Firebase Console](https://console.firebase.google.com/).
2. Select your project.
3. Open **Firestore Database** from the left menu.
4. Navigate to the `users` collection.
5. Click the user's document (document ID = Firebase Auth UID).
6. Look at the subscription fields (`plan`, `expiryDate`, etc.).

### What Each Field Means

| Field | Meaning |
|-------|---------|
| `plan` | Plan name shown in the app (`basic`, `standard`, `premium`). |
| `billingCycle` | Subscription duration (`monthly`, `halfYearly`, `yearly`). |
| `startDate` | Timestamp when the plan started. |
| `expiryDate` | Timestamp when the plan expires. |
| `paymentStatus` | Payment status (`active`, `pending`, `failed`, etc.). |
| `walletRef` | Order / transaction reference for the payment. |

---

## 7. Check Subscription Server-Side (Cloud Function)

For admin dashboards or server-side logic, use a Cloud Function to read the plan.

### Example — Node.js Cloud Function

```js
const { onCall } = require('firebase-functions/v2/https');
const { getFirestore, Timestamp } = require('firebase-admin/firestore');

exports.getUserPlan = onCall(async (request) => {
  const uid = request.data.uid;

  // Only allow admins to query other users
  const caller = request.auth?.uid;
  if (!caller) throw new Error('Unauthorized');

  const callerDoc = await getFirestore().collection('users').doc(caller).get();
  if (!callerDoc.data()?.roles?.admin) {
    throw new Error('Forbidden');
  }

  const userDoc = await getFirestore().collection('users').doc(uid).get();
  if (!userDoc.exists) {
    return { plan: { name: 'basic', isActive: false } };
  }

  const data = userDoc.data();
  const expiry = data?.expiryDate;

  if (!data?.plan || !expiry || expiry.toMillis() < Date.now()) {
    return { plan: { name: 'basic', isActive: false } };
  }

  return {
    plan: {
      name: data.plan,
      billingCycle: data.billingCycle,
      isActive: true,
      expiryDate: expiry.toDate().toISOString(),
      walletRef: data.walletRef,
    },
  };
});
```

### Why Server-Side?

- Prevents users from tampering with their own subscription data.
- Allows admin-level queries safely.
- Can enforce business rules centrally.

---

## 8. Important Edge Cases

| Case | How the App Handles It |
|------|------------------------|
| No subscription document | Treats user as **Basic**. |
| `expiryDate` missing | Treats user as **Basic**. |
| `expiryDate` in the past | Treats user as **Basic (expired)**. |
| `paymentStatus` is not `active` | UI may still show tier but `isActive` is false. |
| Device date changed backwards | `subscriptionProvider` uses device time; `SubscriptionRepositoryImpl.getSubscription()` reads raw Firestore data for server-side verification. |
| Plan expires today | `expiryDate.isBefore(now)` may be true → treated as expired. |
| Firestore unreachable | Falls back to cached `SharedPreferences` values keyed by UID. |
| User signs out | Provider resets to `SubscriptionTier.basic`. |

---

## 9. Firestore Security Rules

Make sure users can only read/write their own subscription data.

```firestore
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    match /users/{uid} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
    }

    // Optional: allow admins to read any user
    match /users/{uid} {
      allow read: if request.auth != null
                   && get(/databases/$(database)/documents/users/$(request.auth.uid)).data.roles.admin == true;
    }

    // Payment history under each user
    match /users/{uid}/payments/{orderId} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
    }
  }
}
```

> ⚠️ Plan activation should happen from a trusted server (Cloud Function / Vercel API), not from the client, to prevent users from granting themselves paid plans.

---

## 10. Quick Summary

| Question | Answer |
|----------|--------|
| Where is the subscription stored? | Firestore `users/{uid}` document. A cached copy may also exist in `users/{uid}/settings/app`. |
| How to check current user's plan? | Use `ref.watch(subscriptionProvider)` or `SubscriptionRepositoryImpl().getSubscription(uid)`. |
| How to listen for changes? | `subscriptionProvider` automatically reloads when auth state changes; call `loadForUser(uid)` to refresh manually. |
| How to check from console? | Open Firestore → `users` → select document by UID. If you see `plan`/`expiryDate` fields, the user has an active plan. If you only see `metadata`/`payments`/`settings` subcollections, the user is on Basic. You can also check `users/{uid}/settings/app` for cached subscription values. |
| How to check server-side? | Use a Cloud Function or the existing Vercel activation API. |
| What if the plan expired? | App falls back to **Basic** plan. |
| What if Firestore is offline? | Falls back to cached `SharedPreferences` values keyed by UID. |

---

## 11. Example: Gate Features Based on Plan

Use `FeatureGuard` or `FeatureGuardListTile` to lock premium features.

```dart
FeatureGuardListTile(
  feature: SubscriptionFeature.purchases,
  leading: const Icon(Icons.shopping_cart),
  title: const Text('Purchases'),
  onTap: () => Navigator.pushNamed(context, '/purchases'),
)
```

Or build your own widget with `subscriptionProvider`:

```dart
class FeatureGate extends ConsumerWidget {
  final SubscriptionFeature feature;
  final Widget child;
  final Widget fallback;

  const FeatureGate({
    super.key,
    required this.feature,
    required this.child,
    required this.fallback,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscription = ref.watch(subscriptionProvider);
    final isAvailable = subscription.isFeatureAvailable(feature);
    return isAvailable ? child : fallback;
  }
}
```

Usage:

```dart
FeatureGate(
  feature: SubscriptionFeature.backupRestore,
  child: const BackupButton(),
  fallback: const UpgradePrompt(),
)
```

---

> **Tip:** For production, consider moving all subscription status logic to a Cloud Function and caching the result in the app to prevent device-time tampering and reduce client-side Firestore reads.
