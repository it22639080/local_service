# Payments

Phase 11 adds cash payments and online gateway-ready payment records.

## API

- `POST /api/payments/create-intent`
- `POST /api/payments/confirm`
- `POST /api/payments/cash`
- `GET /api/payments/history?page=1&limit=10&status=paid`
- `GET /api/payments/:id`
- `POST /api/payments/webhook`

## Flow

1. Customer opens an accepted, in-progress, or completed booking.
2. Backend verifies the booking belongs to the logged-in customer.
3. Backend calculates amount from `finalPrice` first, then `estimatedPrice`.
4. Platform commission defaults to `10%`.
5. Provider amount is `amount - platformCommission`.
6. Cash payments mark the booking payment status as `cash`.
7. Online confirmation marks the booking payment status as `paid`.

## Mock Gateway Mode

If Stripe or PayHere keys are missing, the backend stays in safe mock mode. It creates database payment records and returns a mock client secret instead of crashing.

Required optional variables:

```text
PAYMENT_PROVIDER=stripe
STRIPE_SECRET_KEY=
STRIPE_WEBHOOK_SECRET=
PAYHERE_MERCHANT_ID=
PAYHERE_SECRET=
PAYHERE_NOTIFY_URL=
PLATFORM_COMMISSION_PERCENTAGE=10
```

Do not expose gateway secret keys to Flutter.

## Testing

1. Login as a customer.
2. Create a booking.
3. Login as provider and accept the booking.
4. Customer calls `POST /api/payments/cash` with the booking id.
5. Confirm `Payment` row is created and booking `paymentStatus` updates.
6. Check `GET /api/payments/history`.
7. Check provider notification and earnings summary.
