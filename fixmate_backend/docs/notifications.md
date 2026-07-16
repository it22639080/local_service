# FixMate Notifications

Phase 10 adds database notifications and safe Firebase push delivery.

## APIs

- `POST /api/notifications/push-token`
- `GET /api/notifications`
- `PATCH /api/notifications/:id/read`
- `PATCH /api/notifications/read-all`
- `DELETE /api/notifications/:id`

Push token request:

```json
{
  "token": "firebase_token_here",
  "platform": "android"
}
```

## Booking Notifications

- New booking request notifies provider.
- Accepted/rejected/started/completed booking notifies customer.
- Cancelled booking notifies provider.
- Accepted booking also creates the chat.

## Firebase Setup

Set these environment variables when Firebase Admin credentials are ready:

```text
FIREBASE_PROJECT_ID=
FIREBASE_CLIENT_EMAIL=
FIREBASE_PRIVATE_KEY=
```

If these are missing, the backend still saves database notifications and logs a safe warning instead of crashing.

## Known Placeholders

- Push notification tap routing is mobile-side placeholder.
- Token cleanup marks failed tokens inactive after send failures.
