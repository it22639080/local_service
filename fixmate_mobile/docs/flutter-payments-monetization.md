# Flutter Payments and Monetization

Phase 11 adds customer checkout, payment history, provider earnings, provider boost/subscription screens, and minimal AdMob placement.

## Payment Screens

- `/payment-method/:bookingId`
- `/payment-confirmation/:paymentId`
- `/payment-history`
- `/payment-details/:paymentId`

Booking details shows `Pay Now` when the booking is `accepted`, `in_progress`, or `completed` and payment status is `pending`.

Cash payment calls:

```text
POST /api/payments/cash
```

Online demo payment calls:

```text
POST /api/payments/create-intent
POST /api/payments/confirm
```

If real gateway keys are not configured, the app labels online payment as demo mode and still completes against backend mock mode.

## Provider Monetization Screens

- `/provider-boost`
- `/provider-subscription`

Provider dashboard includes quick actions for boost and subscriptions.

## AdMob

The app uses Google test ad unit IDs only:

- Android banner: `ca-app-pub-3940256099942544/6300978111`
- Android rewarded: `ca-app-pub-3940256099942544/5224354917`

Ads are only placed on safe screens:

- Customer home
- Categories
- Nearby providers
- Provider dashboard
- Provider jobs

Ads are not placed on login, register, payment screens, booking form, chat, or critical booking action screens.

## Test Flow

1. Login as customer.
2. Open an accepted booking.
3. Tap `Pay Now`.
4. Select Cash or Online Demo.
5. Confirm payment.
6. Open payment history.
7. Login as provider.
8. Open earnings.
9. Open Boost Profile and activate a mock boost.
