# Admin API

All admin routes require JWT authentication and `ADMIN` role.

## Dashboard

- `GET /api/admin/dashboard`

Returns platform stats, chart data, recent bookings, pending providers, recent complaints, and recent payments.

## Users

- `GET /api/admin/users`
- `GET /api/admin/users/:id`
- `PATCH /api/admin/users/:id/activate`
- `PATCH /api/admin/users/:id/suspend`

Supports search, role filter, status filter, and pagination.

## Providers

- `GET /api/admin/providers`
- `GET /api/admin/providers/pending`
- `GET /api/admin/providers/:id`
- `PATCH /api/admin/providers/:id/approve`
- `PATCH /api/admin/providers/:id/reject`
- `PATCH /api/admin/providers/:id/suspend`
- `PATCH /api/admin/providers/:id/feature`

## Bookings

- `GET /api/admin/bookings`
- `GET /api/admin/bookings/:id`

Supports booking status and date filters through the existing booking query DTO.

## Payments And Revenue

- `GET /api/admin/payments`
- `GET /api/admin/revenue`

Payments support status, method, date, and pagination filters.

## Reviews

- `GET /api/admin/reviews`
- `PATCH /api/admin/reviews/:id/hide`
- `DELETE /api/admin/reviews/:id`

Review hiding uses `Review.isHidden`.

## Complaints

- `GET /api/admin/complaints`
- `GET /api/admin/complaints/:id`
- `PATCH /api/admin/complaints/:id/resolve`

Complaints use the basic `Complaint` model added in Phase 12.

## Monetization

- `GET /api/admin/featured-providers`
- `GET /api/admin/subscriptions`

These expose featured provider and provider subscription data for admin monitoring.

## Testing

1. Login as admin.
2. Call `GET /api/admin/dashboard`.
3. List users and suspend/activate one test user.
4. List pending providers and approve/reject one test provider.
5. View bookings, payments, reviews, complaints, featured providers, and subscriptions.
