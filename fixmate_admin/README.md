# FixMate Admin

FixMate Admin is the web dashboard for managing users, providers, bookings,
payments, complaints, and monetization.

## Local Setup

Create a local environment file:

```powershell
Copy-Item .env.example .env.local
```

Expected local ports:

```text
Backend API: http://localhost:3001/api
Admin app:   http://localhost:3000
```

Start the backend first from `fixmate_backend`, then start the admin app:

```powershell
npm run dev
```

Open:

```text
http://localhost:3000
```

Default seeded admin:

```text
Email: admin@fixmate.local
Password: AdminPass123!
```
