# Monetization

Phase 11 adds provider boosts, subscription placeholders, featured provider ranking, and provider earnings summaries.

## APIs

- `POST /api/monetization/provider-boost`
- `GET /api/monetization/provider-boost/my`
- `POST /api/monetization/subscription`
- `GET /api/monetization/subscription/my`
- `GET /api/providers/featured`
- `GET /api/providers/earnings`
- `GET /api/providers/earnings/summary`

## Provider Boosts

Only approved providers can activate a boost. Current boost activation uses cash/mock mode and immediately creates an active boost with `startsAt` and `endsAt`.

Boost types:

- `featured`
- `priority`
- `top_search`

Active boosts update `ProviderProfile.isFeatured`. Nearby provider search prioritizes active featured providers first, then distance, then rating.

## Subscriptions

Subscriptions are placeholders for future recurring billing:

- `basic`
- `pro`
- `business`

They are stored in the database with active dates and can later be connected to Stripe or PayHere billing.

## Expiration

The service marks expired boosts when provider boost data is read. A scheduled expiration job should be added before production.
