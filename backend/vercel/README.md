# Salebook Payment Backend

This Vercel project provides the server-side payment activation API used by the Salebook Flutter app.

## Required endpoints

The Flutter app expects this domain to expose:

| Endpoint | Purpose |
|----------|---------|
| `GET /?MID=...&ORDERID=...` | Check payment transaction status (already provided by Paytm/Vercel integration). |
| `GET /activate?MID=...&ORDERID=...&UID=...&PLAN_NAME=...&PLAN_DAYS=...` | Activate the user's subscription in Firestore after a successful payment. |

## Setup

1. Install Vercel CLI (optional):

   ```bash
   npm i -g vercel
   ```

2. Install dependencies:

   ```bash
   cd backend/vercel
   npm install
   ```

3. Create a Firebase service account:

   - Go to **Firebase Console > Project settings > Service accounts**.
   - Click **Generate new private key**.
   - Save the JSON file securely.

4. Set environment variables in Vercel:

   ```env
   FIREBASE_PROJECT_ID=your-project-id
   FIREBASE_CLIENT_EMAIL=firebase-adminsdk-xxxxx@your-project-id.iam.gserviceaccount.com
   FIREBASE_PRIVATE_KEY="-----BEGIN PRIVATE KEY-----\n...\n-----END PRIVATE KEY-----\n"
   VERIFY_PAYMENT_BEFORE_ACTIVATE=true
   ```

   > Add these in the Vercel dashboard under **Project Settings > Environment Variables**, or run `vercel env add`.

5. Deploy:

   ```bash
   vercel --prod
   ```

6. Update the Flutter app (`lib/core/constants/payment_config.dart`) to point `_baseUrl` to your deployed domain if it is different from `https://payment-info-api.vercel.app`.

## Testing the `/activate` endpoint

```bash
curl -i "https://payment-info-api.vercel.app/activate?MID=BoHVia46187432193624&ORDERID=TESTORDER123&UID=testuid123&PLAN_NAME=premium&PLAN_DAYS=30"
```

Expected response for a valid request:

```json
{
  "success": true,
  "uid": "testuid123",
  "plan": "premium",
  "billingCycle": "monthly",
  "startDate": "...",
  "expiryDate": "...",
  "walletRef": "TESTORDER123"
}
```

## Security notes

- Keep the Firebase service account private key secret. Never commit it.
- The `/activate` endpoint verifies the payment status before writing to Firestore unless `VERIFY_PAYMENT_BEFORE_ACTIVATE` is set to `false`.
- All activation writes happen server-side so users cannot grant themselves paid plans from the client.
