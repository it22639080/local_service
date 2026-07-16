# API Testing Guide

Use this guide to smoke test the backend before connecting the Flutter app.

## 1. Start Local Services

```bash
docker compose up -d
npm run prisma:migrate
npm run seed
npm run start:dev
```

Base URL:

```text
http://localhost:3000/api
```

Swagger:

```text
http://localhost:3000/api/docs
```

## 2. Health And Swagger

```http
GET /api/health
```

Expected:

```json
{
  "success": true,
  "message": "Request successful",
  "data": {
    "status": "ok"
  }
}
```

Open `/api/docs` and confirm these groups exist:

- `auth`
- `categories`
- `admin categories`
- `providers`
- `admin providers`
- `bookings`
- `admin bookings`

## 3. Authentication Flow

Register a customer:

```http
POST /api/auth/register
Content-Type: application/json

{
  "fullName": "Jane Customer",
  "email": "jane.customer@fixmate.local",
  "phone": "+94771234567",
  "password": "StrongPass123",
  "role": "CUSTOMER"
}
```

Register a provider:

```http
POST /api/auth/register
Content-Type: application/json

{
  "fullName": "Sam Provider",
  "email": "sam.provider@fixmate.local",
  "phone": "+94777654321",
  "password": "StrongPass123",
  "role": "PROVIDER"
}
```

Login:

```http
POST /api/auth/login
Content-Type: application/json

{
  "email": "jane.customer@fixmate.local",
  "password": "StrongPass123"
}
```

Save `accessToken` and `refreshToken`.

Refresh token:

```http
POST /api/auth/refresh-token
Content-Type: application/json

{
  "refreshToken": "<refreshToken>"
}
```

Get current user:

```http
GET /api/auth/me
Authorization: Bearer <customerAccessToken>
```

Logout:

```http
POST /api/auth/logout
Authorization: Bearer <customerAccessToken>
```

Admin registration should fail from public registration:

```http
POST /api/auth/register
Content-Type: application/json

{
  "fullName": "Bad Admin",
  "email": "bad.admin@fixmate.local",
  "phone": "+94770000999",
  "password": "StrongPass123",
  "role": "ADMIN"
}
```

## 4. Category Flow

List active categories:

```http
GET /api/categories
```

Create category as admin:

```http
POST /api/admin/categories
Authorization: Bearer <adminAccessToken>
Content-Type: application/json

{
  "name": "Appliance Repair",
  "icon": "appliance-repair",
  "description": "Home appliance inspection and repair.",
  "isActive": true
}
```

Update category as admin:

```http
PUT /api/admin/categories/<categoryId>
Authorization: Bearer <adminAccessToken>
Content-Type: application/json

{
  "description": "Updated category description.",
  "isActive": true
}
```

Delete category as admin:

```http
DELETE /api/admin/categories/<categoryId>
Authorization: Bearer <adminAccessToken>
```

## 5. Provider Flow

Apply as provider:

```http
POST /api/providers/apply
Authorization: Bearer <providerAccessToken>
Content-Type: application/json

{
  "businessName": "Sam Repairs",
  "bio": "Fast home repair service.",
  "experienceYears": 5,
  "priceMin": 2500,
  "priceMax": 12000,
  "address": "Colombo 05, Sri Lanka",
  "latitude": 6.9271,
  "longitude": 79.8612,
  "serviceRadius": 15,
  "categoryIds": ["<categoryId>"]
}
```

Provider profile starts as `PENDING`.

Approve as admin:

```http
PATCH /api/admin/providers/<providerProfileId>/approve
Authorization: Bearer <adminAccessToken>
```

Feature as admin:

```http
PATCH /api/admin/providers/<providerProfileId>/feature
Authorization: Bearer <adminAccessToken>
Content-Type: application/json

{
  "isFeatured": true
}
```

Public provider detail:

```http
GET /api/providers/<providerProfileId>
```

Only approved providers should return from public detail and nearby search.

## 6. Nearby Search

Search near Colombo Fort:

```http
GET /api/providers/nearby?latitude=6.9271&longitude=79.8612&radius=10&page=1&limit=10
```

Search with filters:

```http
GET /api/providers/nearby?latitude=6.9271&longitude=79.8612&radius=10&categoryId=<categoryId>&minRating=4&availability=true&priceMin=1000&priceMax=5000&page=1&limit=10
```

Expected response data includes:

- `items`
- `pagination`
- `distanceKm`
- provider user basic details
- provider categories

## 7. Booking Flow

Create booking as customer:

```http
POST /api/bookings
Authorization: Bearer <customerAccessToken>
Content-Type: application/json

{
  "providerId": "<approvedProviderProfileId>",
  "categoryId": "<categoryOfferedByProviderId>",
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

List customer bookings:

```http
GET /api/bookings/my?page=1&limit=10
Authorization: Bearer <customerAccessToken>
```

Accept as provider:

```http
PATCH /api/bookings/<bookingId>/accept
Authorization: Bearer <providerAccessToken>
```

Start as provider:

```http
PATCH /api/bookings/<bookingId>/start
Authorization: Bearer <providerAccessToken>
```

Complete as provider:

```http
PATCH /api/bookings/<bookingId>/complete
Authorization: Bearer <providerAccessToken>
Content-Type: application/json

{
  "finalPrice": 5500
}
```

Cancel a fresh pending or accepted booking as customer:

```http
PATCH /api/bookings/<bookingId>/cancel
Authorization: Bearer <customerAccessToken>
Content-Type: application/json

{
  "reason": "I no longer need this service."
}
```

Admin booking list:

```http
GET /api/admin/bookings?page=1&limit=10&status=pending
Authorization: Bearer <adminAccessToken>
```

## 8. Negative Tests

Confirm these fail with a consistent error envelope:

- Customer tries `POST /api/providers/apply`.
- Provider tries `POST /api/bookings`.
- Customer books a provider that is pending, rejected, or suspended.
- Customer books a category the provider does not offer.
- Provider tries to manage another provider's booking.
- Provider tries `start` before `accept`.
- Provider tries `complete` before `start`.
- Customer tries to cancel a completed booking.
- Public registration tries role `ADMIN`.
