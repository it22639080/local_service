# Booking System

Phase 6 adds the core booking workflow for FixMate customers and providers.

## Workflow

1. Customer creates a booking request for an approved provider and active category.
2. Provider accepts or rejects the pending request.
3. Accepted bookings can be started by the provider.
4. In-progress bookings can be completed by the provider.
5. Customers can cancel pending or accepted bookings.
6. Admins can view all bookings.

## Status Transitions

```text
pending -> accepted -> in_progress -> completed
pending -> rejected
pending -> cancelled
accepted -> cancelled
```

Rejected, cancelled, and completed bookings cannot be updated again.

## Endpoints

Customer:

- `POST /api/bookings`
- `GET /api/bookings/my`
- `GET /api/bookings/:id`
- `PATCH /api/bookings/:id/cancel`

Provider:

- `GET /api/bookings/provider/requests`
- `GET /api/bookings/provider/jobs`
- `PATCH /api/bookings/:id/accept`
- `PATCH /api/bookings/:id/reject`
- `PATCH /api/bookings/:id/start`
- `PATCH /api/bookings/:id/complete`

Admin:

- `GET /api/admin/bookings`
- `GET /api/admin/bookings/:id`

## Create Booking Example

```http
POST /api/bookings
Authorization: Bearer <customerAccessToken>
Content-Type: application/json

{
  "providerId": "<providerProfileId>",
  "categoryId": "<categoryId>",
  "title": "Fix leaking kitchen sink",
  "description": "The sink has been leaking under the cabinet since yesterday.",
  "address": "Colombo 05, Sri Lanka",
  "latitude": 6.9271,
  "longitude": 79.8612,
  "scheduledDate": "2026-07-01",
  "scheduledTime": "14:30",
  "estimatedPrice": 5000,
  "paymentMethod": "cash"
}
```

## List With Filters

```http
GET /api/bookings/my?status=pending&page=1&limit=10&fromDate=2026-07-01&toDate=2026-07-31
Authorization: Bearer <customerAccessToken>
```

## Response Example

```json
{
  "success": true,
  "message": "Booking created successfully",
  "data": {
    "id": "booking_id",
    "customer": {
      "id": "user_id",
      "fullName": "Jane Customer",
      "email": "jane@example.com",
      "phone": "+94771234567",
      "profileImage": null
    },
    "provider": {
      "id": "provider_id",
      "businessName": "ABC Plumbing",
      "user": {
        "id": "provider_user_id",
        "fullName": "Nimal Perera",
        "email": "nimal.plumbing@fixmate.local",
        "phone": "+94770000001",
        "profileImage": null
      }
    },
    "category": {
      "id": "category_id",
      "name": "Plumbing",
      "slug": "plumbing",
      "icon": "plumbing",
      "description": "Leaks, pipes, faucets, and bathroom repairs."
    },
    "title": "Fix leaking kitchen sink",
    "description": "The sink has been leaking under the cabinet since yesterday.",
    "address": "Colombo 05, Sri Lanka",
    "scheduledDate": "2026-07-01T00:00:00.000Z",
    "scheduledTime": "14:30",
    "status": "pending",
    "paymentStatus": "cash",
    "estimatedPrice": "5000",
    "finalPrice": null,
    "createdAt": "2026-06-20T00:00:00.000Z",
    "updatedAt": "2026-06-20T00:00:00.000Z"
  }
}
```

## Error Example

```json
{
  "success": false,
  "message": "Provider is not approved for bookings.",
  "error": {
    "statusCode": 400,
    "path": "/api/bookings",
    "timestamp": "2026-06-20T00:00:00.000Z",
    "details": {
      "message": "Provider is not approved for bookings.",
      "error": "Bad Request",
      "statusCode": 400
    }
  }
}
```

## Postman Testing Steps

1. Run `docker compose up -d`.
2. Run `npm run prisma:migrate`.
3. Run `npm run seed`.
4. Register or login as a customer.
5. Login as one of the seeded providers, or create a provider and approve it as admin.
6. Fetch categories with `GET /api/categories`.
7. Create a booking with a customer token.
8. Use the provider token to accept, start, and complete the booking.
9. Use the customer token to test cancellation on a fresh pending booking.
10. Use the admin token to view all bookings.

## Future Phase Hooks

- Chat can attach to `bookingId`.
- Reviews can attach to completed bookings.
- Payments can attach to `bookingId`.
- Complaints can attach to disputed bookings.
- Notification placeholder methods can connect to Firebase Cloud Messaging.
