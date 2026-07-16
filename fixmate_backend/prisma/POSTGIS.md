# PostGIS Setup

FixMate uses PostGIS for nearby provider search.

## Local Setup

The included Docker Compose file uses the PostGIS image:

```bash
docker compose up -d
npm run prisma:migrate
```

The migrations enable the extension:

```sql
CREATE EXTENSION IF NOT EXISTS postgis;
```

Phase 5 adds a generated geography column:

```sql
"location" geography(Point, 4326)
```

It is generated from `longitude` and `latitude`, then indexed with GiST:

```sql
CREATE INDEX "ProviderProfile_location_gist_idx"
ON "ProviderProfile" USING GIST ("location");
```

## Fallback Notes

Prisma validation does not depend on PostGIS because the `location` column is managed only in SQL migrations. If PostGIS is not available locally, `npx prisma validate` and `npm run build` still work, but `/api/providers/nearby` requires migrations to run against a PostGIS-enabled PostgreSQL database.

Use the provided image:

```text
postgis/postgis:16-3.4
```

## Sample Coordinates

Colombo Fort:

```text
latitude=6.9271
longitude=79.8612
```

Example API:

```http
GET /api/providers/nearby?latitude=6.9271&longitude=79.8612&radius=10&page=1&limit=10
```
