# FixMate Admin Dashboard

Phase 12 adds a professional web admin dashboard built with Next.js, TypeScript, Tailwind CSS, Axios, TanStack Table, Recharts, and Lucide icons.

## Login Flow

1. Admin visits `/login`.
2. The dashboard calls `POST /api/auth/login`.
3. The returned access token is stored in local storage for admin dashboard requests.
4. `GET /api/auth/me` verifies the logged-in user.
5. Only users with `ADMIN` role can access protected dashboard pages.

## Routes

- `/login`
- `/dashboard`
- `/users`
- `/providers`
- `/providers/:id`
- `/bookings`
- `/bookings/:id`
- `/categories`
- `/reviews`
- `/payments`
- `/complaints`
- `/featured-providers`
- `/subscriptions`
- `/settings-placeholder`

## Workflows

Provider approval:

1. Open Providers.
2. Review business, owner, categories, price range, and location.
3. Approve, reject, suspend, or feature provider.

User suspension:

1. Open Users.
2. Search or filter by role/status.
3. Suspend or activate a user.

Booking management:

1. Open Bookings.
2. Filter by booking status.
3. Open booking details to review customer, provider, category, schedule, payment, and admin note placeholder.

Revenue dashboard:

1. Open Payments.
2. Review revenue summary, commission, provider payouts, and payment table.

Complaint resolution:

1. Open Complaints.
2. Add admin response.
3. Resolve complaint.

## Testing

1. Start backend.
2. Start admin dashboard with `npm run dev`.
3. Login as seeded admin.
4. Visit each route.
5. Check tables, filters, details pages, charts, and logout.
