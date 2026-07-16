# FixMate Backend

NestJS API for the FixMate local service marketplace.

## Phase 2 Stack

- NestJS + TypeScript
- PostgreSQL with PostGIS
- Prisma ORM
- Redis
- Swagger API docs
- Global validation, error handling, response wrapping, Helmet, and CORS

## Local Setup

```bash
npm install
docker compose up -d
npm run prisma:generate
npm run prisma:migrate
npm run start:dev
```

API base URL:

```text
http://localhost:3000/api
```

Swagger:

```text
http://localhost:3000/api/docs
```

Health check:

```text
GET http://localhost:3000/api/health
```

## Environment

Copy `.env.example` to `.env` and update secrets before production use.

Required values:

- `DATABASE_URL`
- `JWT_ACCESS_SECRET`
- `JWT_REFRESH_SECRET`
- `REDIS_URL`
- `PORT`
- `NODE_ENV`

## Useful Commands

```bash
npm run build
npm run lint
npm run test
npm run prisma:generate
npm run prisma:migrate
npm run prisma:studio
npm run seed:categories
npm run seed:admin
npm run seed:sample-providers
npm run seed
```

## API Response Format

Success:

```json
{
  "success": true,
  "message": "Request successful",
  "data": {}
}
```

Error:

```json
{
  "success": false,
  "message": "Error message",
  "error": {}
}
```

## Phase 3 Auth Examples

Register customer:

```http
POST /api/auth/register
Content-Type: application/json

{
  "fullName": "Jane Customer",
  "email": "jane@example.com",
  "phone": "+94771234567",
  "password": "StrongPass123",
  "role": "CUSTOMER"
}
```

Register provider:

```http
POST /api/auth/register
Content-Type: application/json

{
  "fullName": "Sam Provider",
  "email": "sam@example.com",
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
  "email": "jane@example.com",
  "password": "StrongPass123"
}
```

Refresh token:

```http
POST /api/auth/refresh-token
Content-Type: application/json

{
  "refreshToken": "<refreshToken>"
}
```

Get profile:

```http
GET /api/auth/me
Authorization: Bearer <accessToken>
```

Logout:

```http
POST /api/auth/logout
Authorization: Bearer <accessToken>
Content-Type: application/json

{}
```

## Phase 4 Category And Provider Examples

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
  "name": "Plumbing",
  "icon": "plumbing",
  "description": "Leaks, pipes, faucets, and bathroom repairs.",
  "isActive": true
}
```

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

Approve provider as admin:

```http
PATCH /api/admin/providers/<providerId>/approve
Authorization: Bearer <adminAccessToken>
```

Feature provider as admin:

```http
PATCH /api/admin/providers/<providerId>/feature
Authorization: Bearer <adminAccessToken>
Content-Type: application/json

{
  "isFeatured": true
}
```

## Phase 5 Nearby Provider Search

Nearby search requires a PostGIS-enabled PostgreSQL database. The local Docker setup uses:

```text
postgis/postgis:16-3.4
```

Run migrations before testing search:

```bash
docker compose up -d
npm run prisma:migrate
npm run seed
```

Search near Colombo Fort:

```http
GET /api/providers/nearby?latitude=6.9271&longitude=79.8612&radius=10&page=1&limit=10
```

Search by category and price:

```http
GET /api/providers/nearby?latitude=6.9271&longitude=79.8612&radius=10&categoryId=<categoryId>&priceMin=1000&priceMax=5000&minRating=4&page=1&limit=10
```

Query parameters:

- `latitude` and `longitude` are required.
- `radius` defaults to `10` kilometers.
- `page` defaults to `1`.
- `limit` defaults to `10` and maxes at `50`.
- `categoryId`, `minRating`, `availability`, `priceMin`, and `priceMax` are optional filters.

The response includes `distanceKm` and is sorted by nearest distance first, then rating.

Sample provider seed locations:

- `ABC Plumbing`: `6.9271, 79.8612`
- `Spark Home Cleaning`: `6.9020, 79.8618`
- `CoolAir AC Repair`: `6.9344, 79.8428`

## Phase 6 Bookings

Detailed booking workflow and Postman examples live in:

```text
docs/bookings.md
```

Backend completion audit and end-to-end API testing steps live in:

```text
docs/backend-status.md
docs/api-testing.md
```

Quick customer booking example:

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
